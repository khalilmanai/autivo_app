import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../../data/local/local_database.dart';
import '../../data/local/outbox_dao.dart';
import '../storage/secure_storage_service.dart';
import 'connectivity_service.dart';
import 'sync_error.dart';
import 'sync_status.dart';

/// Drains the local outbox when connectivity is available.
/// Repositories enqueue operations and register per-entity replay handlers.
typedef SyncHandler = Future<void> Function(OutboxItem item);

class SyncService extends ChangeNotifier {
  final ConnectivityService connectivity;
  final SyncStatus status;
  final LocalDatabase db;
  final OutboxDao outbox;
  final SecureStorageService storage;
  final Uuid _uuid = const Uuid();

  final Map<String, SyncHandler> _handlers = {};
  bool _syncing = false;
  Timer? _debounce;
  Timer? _retryTimer;

  SyncService({
    required this.connectivity,
    required this.status,
    required this.db,
    required this.outbox,
    required this.storage,
  }) {
    connectivity.addListener(_onConnectivityChanged);
    status.setOnline(connectivity.isOnline);
  }

  void registerHandler(String entity, SyncHandler handler) {
    _handlers[entity] = handler;
  }

  Future<String> currentUserId() async => (await storage.getUserId()) ?? 'anon';

  Future<void> enqueue({
    required String entity,
    required String op,
    required String entityId,
    Map<String, dynamic> payload = const {},
    String? filePath,
  }) async {
    final userId = await currentUserId();
    outbox.enqueue(
      OutboxItem(
        id: _uuid.v4(),
        userId: userId,
        entity: entity,
        op: op,
        entityId: entityId,
        payload: payload,
        filePath: filePath,
        createdAt: DateTime.now(),
        attempts: 0,
        status: 'pending',
      ),
    );
    status.setPendingCount(outbox.pendingCount(userId));
    unawaited(syncNow());
  }

  void _onConnectivityChanged() {
    status.setOnline(connectivity.isOnline);
    if (!connectivity.isOnline) {
      _debounce?.cancel();
      return;
    }
    // Debounce reconnect: networks often flap before they are usable.
    _debounce?.cancel();
    _debounce = Timer(const Duration(seconds: 3), () {
      unawaited(syncNow());
    });
  }

  Future<void> syncNow() async {
    if (_syncing) return;
    if (!connectivity.isOnline) {
      status.setOnline(false);
      return;
    }
    _syncing = true;
    status.setSyncing(true);
    final userId = await currentUserId();
    var hadMissingHandler = false;
    var hadRetry = false;
    var hadPermanentFailure = false;
    try {
      final items = outbox.pending(userId);
      for (final item in items) {
        final handler = _handlers[item.entity];
        if (handler == null) {
          hadMissingHandler = true;
          continue;
        }
        try {
          await handler(item);
          outbox.markDone(item.id);
        } catch (e) {
          final mapped = mapSyncError(e);
          if (mapped is SyncPermanentException) {
            hadPermanentFailure = true;
            outbox.markFailed(
              item.id,
              attempts: item.attempts + 1,
              lastError: mapped.message,
            );
            status.setError(mapped.message);
            continue;
          }

          final attempts = item.attempts + 1;
          if (attempts >= SyncBackoff.maxAutoAttempts) {
            hadPermanentFailure = true;
            outbox.markFailed(
              item.id,
              attempts: attempts,
              lastError: 'Maximum retry attempts reached',
            );
            status.setError('Maximum retry attempts reached');
            continue;
          }

          final retryAfter = mapped is SyncRetryException
              ? mapped.retryAfter
              : null;
          final delay = retryAfter ?? SyncBackoff.delayForAttempt(attempts - 1);
          outbox.markRetry(
            item.id,
            attempts: attempts,
            nextAttemptAt: DateTime.now().add(delay),
            lastError: e.toString(),
          );
          status.setError(e.toString());
          hadRetry = true;
          break; // Stop this pass; the timer will pick up the rest.
        }
      }
      if (!hadRetry && !hadMissingHandler && !hadPermanentFailure) {
        status.markSuccess();
      }
    } catch (_) {
      // Logout/account switch can wipe and close the database while a drain is
      // in flight. There is nothing left to sync in that case, so stay quiet
      // instead of raising an unhandled async error.
      if (db.isInitialized) rethrow;
    } finally {
      if (db.isInitialized) {
        status.setPendingCount(outbox.pendingCount(userId));
        _scheduleRetry(userId);
      }
      status.setSyncing(false);
      _syncing = false;
    }
  }

  void _scheduleRetry(String userId) {
    _retryTimer?.cancel();
    final next = outbox.nextRetryAt(userId);
    if (next == null) return;
    final delay = next.difference(DateTime.now());
    _retryTimer = Timer(
      delay > Duration.zero ? delay : const Duration(milliseconds: 50),
      () => unawaited(syncNow()),
    );
  }

  /// Called after logout/account switch so stale pending state is not shown.
  void resetAfterWipe() {
    _debounce?.cancel();
    _retryTimer?.cancel();
    _syncing = false;
    status.setSyncing(false);
    status.setPendingCount(0);
    status.setError(null);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _retryTimer?.cancel();
    connectivity.removeListener(_onConnectivityChanged);
    super.dispose();
  }
}
