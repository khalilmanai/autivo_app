import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';

import '../../core/network/api_client.dart';
import '../../core/storage/secure_storage_service.dart';
import '../../core/sync/connectivity_service.dart';
import '../../core/sync/sync_error.dart';
import '../../core/sync/sync_service.dart';
import '../../domain/repositories/car_repository.dart';
import '../datasources/remote/car_api.dart';
import '../local/local_database.dart';
import '../local/outbox_dao.dart';
import '../models/car.dart';
import '../models/vin_decode.dart';

class CarRepository implements ICarRepository {
  final CarApi _api;
  final LocalDatabase _db;
  final SecureStorageService _storage;
  final ConnectivityService _connectivity;
  final SyncService _sync;
  final Uuid _uuid = const Uuid();

  static const _entity = 'car';

  CarRepository(
    this._api,
    this._db,
    this._storage,
    this._connectivity,
    this._sync,
  ) {
    _sync.registerHandler(_entity, _handleOutbox);
  }

  Future<String> get _uid async => (await _storage.getUserId()) ?? 'anon';

  Future<void> _handleOutbox(OutboxItem item) async {
    final p = item.payload;
    switch (item.op) {
      case OutboxOp.create:
        final req = CreateCarRequest.fromJson(
          Map<String, dynamic>.from(p['request'] as Map),
        );
        final res = await _api.createCar(req);
        if (res.isFailure) throw res.error!;
        final car = res.data!;
        final uid = item.userId;
        // Replace temp local record with server record.
        _db.deleteEntity(uid, _entity, item.entityId);
        _db.upsertEntity(uid, _entity, car.id, car.toJson());
        _remapIdEverywhere(uid, item.entityId, car.id);
        return;
      case OutboxOp.update:
        if (p['deleteImage'] == true) {
          final res = await _api.deleteImage(item.entityId);
          if (res.isFailure) throw res.error!;
          _db.upsertEntity(
            item.userId,
            _entity,
            res.data!.id,
            res.data!.toJson(),
          );
          return;
        }
        final req = UpdateCarRequest.fromJson(
          Map<String, dynamic>.from(p['request'] as Map),
        );
        final res = await _api.updateCar(item.entityId, req);
        if (res.isFailure) throw res.error!;
        _db.upsertEntity(
          item.userId,
          _entity,
          res.data!.id,
          res.data!.toJson(),
        );
        return;
      case OutboxOp.delete:
        final res = await _api.deleteCar(item.entityId);
        if (res.isFailure) {
          final e = res.error!;
          if (_isNotFound(e)) return; // already gone
          throw e;
        }
        _db.deleteEntity(item.userId, _entity, item.entityId);
        return;
      case OutboxOp.upload:
        final path = item.filePath;
        if (path == null) {
          throw const SyncPermanentException('Missing image file for upload');
        }
        final res = await _api.uploadImage(item.entityId, XFile(path));
        if (res.isFailure) throw res.error!;
        _db.upsertEntity(
          item.userId,
          _entity,
          res.data!.id,
          res.data!.toJson(),
        );
        return;
      default:
        throw SyncPermanentException('Unknown car op: ${item.op}');
    }
  }

  void _remapIdEverywhere(String uid, String from, String to) {
    // Update outbox references for this car (e.g. pending maintenance/parts/uploads)
    _db.db.execute(
      'UPDATE outbox SET entity_id = ? WHERE user_id = ? AND entity = ? AND entity_id = ?',
      [to, uid, _entity, from],
    );
    _db.db.execute(
      'UPDATE outbox SET payload = replace(payload, ?, ?) WHERE user_id = ? AND payload LIKE ?',
      [from, to, uid, '%$from%'],
    );
    // Update cached maintenance/parts payloads that embed carId
    for (final entity in ['maintenance', 'car_part']) {
      final rows = _db.db.select(
        'SELECT key, payload FROM cache_entries WHERE user_id = ? AND entity = ?',
        [uid, entity],
      );
      for (final row in rows) {
        final payload = row['payload'] as String;
        if (!payload.contains(from)) continue;
        _db.db.execute(
          'UPDATE cache_entries SET payload = ?, key = replace(key, ?, ?) WHERE key = ?',
          [payload.replaceAll(from, to), from, to, row['key']],
        );
      }
    }
  }

  bool _isNotFound(ApiException e) =>
      e.code == 'NOT_FOUND' || e.statusCode == 404 || e.code == 'CAR_NOT_FOUND';
  bool _isNetwork(ApiException e) =>
      e.code == 'NETWORK_ERROR' || e.code == 'TIMEOUT';

  @override
  Future<Result<Car>> createCar(CreateCarRequest request) async {
    final uid = await _uid;
    // Online-first direct create to avoid temp-id churn when connected.
    if (_connectivity.isOnline) {
      final remote = await _api.createCar(request);
      if (remote.isSuccess) {
        _db.upsertEntity(uid, _entity, remote.data!.id, remote.data!.toJson());
        return remote;
      }
      if (!_isNetwork(remote.error!)) return remote;
      // fall through to offline queue on network error
    }

    final localId = 'local_${_uuid.v4()}';
    final now = DateTime.now();
    final car = Car(
      id: localId,
      ownerId: uid,
      make: request.make,
      model: request.model,
      year: request.year,
      fuelType: request.fuelType,
      transmission: request.transmission,
      mileage: request.mileage,
      color: request.color,
      colorName: request.colorName,
      vin: request.vin,
      licensePlate: request.licensePlate,
      engine: request.engine,
      status: request.status ?? 'active',
      image: request.image,
      serviceInterval: request.serviceInterval ?? 10000,
      identification:
          request.identification ??
          const IdentificationData(
            method: 'manual',
            confidence: 'high',
            confirmedByUser: true,
          ),
      createdAt: now,
      updatedAt: now,
    );
    _db.upsertEntity(uid, _entity, localId, car.toJson());
    await _sync.enqueue(
      entity: _entity,
      op: OutboxOp.create,
      entityId: localId,
      payload: {'request': request.toJson()},
    );
    return Result.success(car);
  }

  @override
  Future<Result<List<Car>>> listCars() async {
    final uid = await _uid;
    final cached = _db.getEntityList(uid, _entity).map(Car.fromJson).toList();
    if (_connectivity.isOnline) {
      final remote = await _api.listCars();
      if (remote.isSuccess) {
        _db.upsertEntitiesMerge(
          uid,
          _entity,
          remote.data!.map((e) => e.toJson()).toList(),
          (m) => (m['id'] ?? '').toString(),
        );
        final merged = _db
            .getEntityList(uid, _entity)
            .map(Car.fromJson)
            .toList();
        return Result.success(merged);
      }
      if (cached.isNotEmpty) return Result.success(cached);
      return remote;
    }
    return Result.success(cached);
  }

  @override
  Future<Result<Car>> getCar(String id) async {
    final uid = await _uid;
    final cached = _db.getEntity(uid, _entity, id);
    if (_connectivity.isOnline && !id.startsWith('local_')) {
      final remote = await _api.getCar(id);
      if (remote.isSuccess) {
        _db.upsertEntity(uid, _entity, remote.data!.id, remote.data!.toJson());
        return remote;
      }
      if (cached != null) return Result.success(Car.fromJson(cached));
      return remote;
    }
    if (cached != null) return Result.success(Car.fromJson(cached));
    return Result.failure(
      ApiException(
        code: 'NETWORK_ERROR',
        message: 'No connection and no cached car',
      ),
    );
  }

  @override
  Future<Result<Car>> updateCar(String id, UpdateCarRequest request) async {
    final uid = await _uid;
    final existing = _db.getEntity(uid, _entity, id);
    if (existing != null) {
      final merged = Map<String, dynamic>.from(existing);
      // toJson() always emits every field, and the ones the caller left unset
      // are null. Merging those would erase make/model/vin from the local copy,
      // so only the fields actually being changed are applied here.
      final patch = request.toJson()..removeWhere((_, v) => v == null);
      merged.addAll(patch);
      merged['updatedAt'] = DateTime.now().toIso8601String();
      _db.upsertEntity(uid, _entity, id, merged);
    }

    if (_connectivity.isOnline && !id.startsWith('local_')) {
      final remote = await _api.updateCar(id, request);
      if (remote.isSuccess) {
        _db.upsertEntity(uid, _entity, remote.data!.id, remote.data!.toJson());
        return remote;
      }
      if (!_isNetwork(remote.error!)) return remote;
      // network failure -> queue below
    }

    await _sync.enqueue(
      entity: _entity,
      op: OutboxOp.update,
      entityId: id,
      payload: {'request': request.toJson()},
    );
    final local = _db.getEntity(uid, _entity, id);
    if (local != null) return Result.success(Car.fromJson(local));
    return Result.failure(
      ApiException(code: 'NOT_FOUND', message: 'Car not found locally'),
    );
  }

  @override
  Future<Result<void>> deleteCar(String id) async {
    final uid = await _uid;
    _db.deleteEntity(uid, _entity, id);

    if (_connectivity.isOnline && !id.startsWith('local_')) {
      final remote = await _api.deleteCar(id);
      if (remote.isSuccess || (_isNotFound(remote.error!))) {
        _db.db.execute(
          'DELETE FROM outbox WHERE user_id = ? AND entity = ? AND entity_id = ?',
          [uid, _entity, id],
        );
        return Result.success(null);
      }
      if (!_isNetwork(remote.error!)) return remote;
      // network failure -> queue below
    }

    // local-only: remove any pending create for it and don't enqueue delete
    if (id.startsWith('local_')) {
      _db.db.execute(
        'DELETE FROM outbox WHERE user_id = ? AND entity = ? AND entity_id = ?',
        [uid, _entity, id],
      );
      return Result.success(null);
    }
    await _sync.enqueue(
      entity: _entity,
      op: OutboxOp.delete,
      entityId: id,
      payload: const {},
    );
    return Result.success(null);
  }

  @override
  Future<Result<VinDecodeResult>> decodeVin(String vin) => _api.decodeVin(vin);

  @override
  Future<Result<Car>> uploadImage(String carId, XFile file) async {
    final uid = await _uid;
    if (_connectivity.isOnline && !carId.startsWith('local_')) {
      final remote = await _api.uploadImage(carId, file);
      if (remote.isSuccess) {
        _db.upsertEntity(uid, _entity, remote.data!.id, remote.data!.toJson());
        return remote;
      }
      if (!_isNetwork(remote.error!)) return remote;
    }
    // Offline or network fail: queue upload using local file path.
    await _sync.enqueue(
      entity: _entity,
      op: OutboxOp.upload,
      entityId: carId,
      payload: const {},
      filePath: file.path,
    );
    final cached = _db.getEntity(uid, _entity, carId);
    if (cached != null) return Result.success(Car.fromJson(cached));
    return Result.failure(
      ApiException(
        code: 'NETWORK_ERROR',
        message: 'Offline and car not cached',
      ),
    );
  }

  @override
  Future<Result<Car>> deleteImage(String carId) async {
    final uid = await _uid;
    if (_connectivity.isOnline && !carId.startsWith('local_')) {
      final remote = await _api.deleteImage(carId);
      if (remote.isSuccess) {
        _db.upsertEntity(uid, _entity, remote.data!.id, remote.data!.toJson());
        return remote;
      }
      if (!_isNetwork(remote.error!)) return remote;
    }
    await _sync.enqueue(
      entity: _entity,
      op: OutboxOp.update,
      entityId: carId,
      payload: const {'deleteImage': true},
    );
    final cached = _db.getEntity(uid, _entity, carId);
    if (cached != null) {
      final m = Map<String, dynamic>.from(cached);
      m['image'] = null;
      _db.upsertEntity(uid, _entity, carId, m);
      return Result.success(Car.fromJson(m));
    }
    return Result.failure(
      ApiException(
        code: 'NETWORK_ERROR',
        message: 'Offline and car not cached',
      ),
    );
  }
}


