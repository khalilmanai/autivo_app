import 'package:uuid/uuid.dart';

import '../../core/network/api_client.dart';
import '../../core/storage/secure_storage_service.dart';
import '../../core/sync/connectivity_service.dart';
import '../../core/sync/sync_error.dart';
import '../../core/sync/sync_service.dart';
import '../../domain/repositories/maintenance_repository.dart';
import '../datasources/remote/maintenance_api.dart';
import '../local/local_database.dart';
import '../local/outbox_dao.dart';
import '../models/maintenance.dart';

class MaintenanceRepository implements IMaintenanceRepository {
  final MaintenanceApi _api;
  final LocalDatabase _db;
  final SecureStorageService _storage;
  final ConnectivityService _connectivity;
  final SyncService _sync;
  final Uuid _uuid = const Uuid();

  static const _entity = 'maintenance';

  MaintenanceRepository(this._api, this._db, this._storage, this._connectivity, this._sync) {
    _sync.registerHandler(_entity, _handleOutbox);
  }

  Future<String> get _uid async => (await _storage.getUserId()) ?? 'anon';
  String _key(String carId, String id) => '$carId::$id';
  bool _isNetwork(ApiException e) => e.code == 'NETWORK_ERROR' || e.code == 'TIMEOUT';
  bool _isNotFound(ApiException e) => e.statusCode == 404 || e.code == 'NOT_FOUND' || e.code == 'MAINTENANCE_NOT_FOUND';

  Future<void> _handleOutbox(OutboxItem item) async {
    final p = item.payload;
    final carId = (p['carId'] ?? '').toString();
    switch (item.op) {
      case OutboxOp.create:
        final req = CreateMaintenanceRequest.fromJson(Map<String, dynamic>.from(p['request'] as Map));
        final res = await _api.createMaintenance(carId, req);
        if (res.isFailure) throw res.error!;
        final rec = res.data!;
        _db.deleteEntity(item.userId, _entity, _key(carId, item.entityId));
        _db.upsertEntity(item.userId, _entity, _key(rec.carId, rec.id), rec.toJson());
        return;
      case OutboxOp.update:
        final req = UpdateMaintenanceRequest.fromJson(Map<String, dynamic>.from(p['request'] as Map));
        final res = await _api.updateMaintenance(carId, item.entityId, req);
        if (res.isFailure) throw res.error!;
        final rec = res.data!;
        _db.upsertEntity(item.userId, _entity, _key(rec.carId, rec.id), rec.toJson());
        return;
      case OutboxOp.delete:
        final res = await _api.deleteMaintenance(carId, item.entityId);
        if (res.isFailure && !_isNotFound(res.error!)) throw res.error!;
        _db.deleteEntity(item.userId, _entity, _key(carId, item.entityId));
        return;
      default:
        throw SyncPermanentException('Unknown maintenance op: ${item.op}');
    }
  }

  @override
  Future<Result<List<Maintenance>>> listMaintenance(String carId) async {
    final uid = await _uid;
    final cached = _db.getEntityList(uid, _entity)
        .where((m) => (m['carId'] ?? '') == carId)
        .map(Maintenance.fromJson)
        .toList();
    if (_connectivity.isOnline && !carId.startsWith('local_')) {
      final remote = await _api.listMaintenance(carId);
      if (remote.isSuccess) {
        for (final rec in remote.data!) {
          _db.upsertEntity(uid, _entity, _key(carId, rec.id), rec.toJson());
        }
        final remoteIds = remote.data!.map((e) => e.id).toSet();
        for (final m in cached) {
          if (m.id.startsWith('local_')) continue;
          if (!remoteIds.contains(m.id)) {
            final pending = _db.db.select("SELECT id FROM outbox WHERE user_id=? AND entity=? AND entity_id=? AND status IN ('pending','failed')", [uid, _entity, m.id]);
            if (pending.isEmpty) {
              _db.deleteEntity(uid, _entity, _key(carId, m.id));
            }
          }
        }
        final merged = _db.getEntityList(uid, _entity)
            .where((m) => (m['carId'] ?? '') == carId)
            .map(Maintenance.fromJson)
            .toList()
          ..sort((a, b) => b.date.compareTo(a.date));
        return Result.success(merged);
      }
      if (cached.isNotEmpty) {
        cached.sort((a, b) => b.date.compareTo(a.date));
        return Result.success(cached);
      }
      return remote;
    }
    cached.sort((a, b) => b.date.compareTo(a.date));
    return Result.success(cached);
  }

  @override
  Future<Result<Maintenance>> getMaintenance(String carId, String id) async {
    final uid = await _uid;
    final cached = _db.getEntity(uid, _entity, _key(carId, id));
    if (_connectivity.isOnline && !carId.startsWith('local_') && !id.startsWith('local_')) {
      final remote = await _api.getMaintenance(carId, id);
      if (remote.isSuccess) {
        _db.upsertEntity(uid, _entity, _key(carId, remote.data!.id), remote.data!.toJson());
        return remote;
      }
      if (cached != null) return Result.success(Maintenance.fromJson(cached));
      return remote;
    }
    if (cached != null) return Result.success(Maintenance.fromJson(cached));
    return Result.failure(ApiException(code: 'NETWORK_ERROR', message: 'No connection and no cached maintenance record'));
  }

  @override
  Future<Result<Maintenance>> createMaintenance(String carId, CreateMaintenanceRequest request) async {
    final uid = await _uid;
    if (_connectivity.isOnline && !carId.startsWith('local_')) {
      final remote = await _api.createMaintenance(carId, request);
      if (remote.isSuccess) {
        _db.upsertEntity(uid, _entity, _key(carId, remote.data!.id), remote.data!.toJson());
        return remote;
      }
      if (!_isNetwork(remote.error!)) return remote;
    }
    final localId = 'local_${_uuid.v4()}';
    final now = DateTime.now();
    final rec = Maintenance(
      id: localId,
      carId: carId,
      ownerId: uid,
      type: request.type,
      title: request.title,
      cost: request.cost,
      mileage: request.mileage,
      date: request.date ?? now,
      garage: request.garage,
      category: request.category,
      notes: request.notes,
      parts: request.parts ?? const [],
      nextServiceMileage: request.nextServiceMileage,
      createdAt: now,
      updatedAt: now,
    );
    _db.upsertEntity(uid, _entity, _key(carId, localId), rec.toJson());
    await _sync.enqueue(entity: _entity, op: OutboxOp.create, entityId: localId, payload: {'carId': carId, 'request': request.toJson()});
    return Result.success(rec);
  }

  @override
  Future<Result<Maintenance>> updateMaintenance(String carId, String id, UpdateMaintenanceRequest request) async {
    final uid = await _uid;
    final existing = _db.getEntity(uid, _entity, _key(carId, id));
    if (existing != null) {
      // Only the fields the caller actually changed are merged: toJson()
      // emits nulls for the rest, which would erase cached values offline.
      final patch = request.toJson()..removeWhere((_, v) => v == null);
      final merged = Map<String, dynamic>.from(existing)..addAll(patch);
      merged['updatedAt'] = DateTime.now().toIso8601String();
      _db.upsertEntity(uid, _entity, _key(carId, id), merged);
    }
    if (_connectivity.isOnline && !carId.startsWith('local_') && !id.startsWith('local_')) {
      final remote = await _api.updateMaintenance(carId, id, request);
      if (remote.isSuccess) {
        _db.upsertEntity(uid, _entity, _key(carId, remote.data!.id), remote.data!.toJson());
        return remote;
      }
      if (!_isNetwork(remote.error!)) return remote;
    }
    await _sync.enqueue(entity: _entity, op: OutboxOp.update, entityId: id, payload: {'carId': carId, 'request': request.toJson()});
    final local = _db.getEntity(uid, _entity, _key(carId, id));
    if (local != null) return Result.success(Maintenance.fromJson(local));
    return Result.failure(ApiException(code: 'NOT_FOUND', message: 'Maintenance not found locally'));
  }

  @override
  Future<Result<void>> deleteMaintenance(String carId, String id) async {
    final uid = await _uid;
    _db.deleteEntity(uid, _entity, _key(carId, id));
    if (id.startsWith('local_')) {
      _db.db.execute('DELETE FROM outbox WHERE user_id=? AND entity=? AND entity_id=?', [uid, _entity, id]);
      return Result.success(null);
    }
    if (_connectivity.isOnline && !carId.startsWith('local_')) {
      final remote = await _api.deleteMaintenance(carId, id);
      if (remote.isSuccess || (remote.isFailure && _isNotFound(remote.error!))) {
        _db.db.execute('DELETE FROM outbox WHERE user_id=? AND entity=? AND entity_id=?', [uid, _entity, id]);
        return Result.success(null);
      }
      if (!_isNetwork(remote.error!)) return remote;
    }
    await _sync.enqueue(entity: _entity, op: OutboxOp.delete, entityId: id, payload: {'carId': carId});
    return Result.success(null);
  }
}




