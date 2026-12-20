import 'dart:async';
import 'dart:math';

import 'package:autivo/core/sync/connectivity_service.dart';
import 'package:autivo/core/sync/sync_error.dart';
import 'package:autivo/core/sync/sync_service.dart';
import 'package:autivo/core/sync/sync_status.dart';
import 'package:autivo/data/local/outbox_dao.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/offline_harness.dart';

void main() {
  late TempDatabase temp;
  late OutboxDao outbox;
  late ConnectivityService connectivity;
  late SyncStatus status;
  late SyncService sync;
  late FakeSecureStorageService storage;

  final replayed = <OutboxItem>[];

  setUp(() async {
    temp = await openTempDatabase();
    outbox = OutboxDao(temp.db);
    connectivity = ConnectivityService();
    status = SyncStatus();
    storage = FakeSecureStorageService();
    replayed.clear();
    sync = SyncService(
      connectivity: connectivity,
      status: status,
      db: temp.db,
      outbox: outbox,
      storage: storage,
    );
  });

  tearDown(() async {
    sync.dispose();
    await temp.dispose();
  });

  /// Enqueues while offline, which is the state the app is in whenever the
  /// user edits data with no connection.
  Future<void> enqueueOffline(String entityId) async {
    connectivity.debugSetOnline(false);
    await sync.enqueue(
      entity: 'car',
      op: OutboxOp.update,
      entityId: entityId,
      payload: {'request': {'id': entityId}},
    );
    // enqueue() kicks off an unawaited syncNow(); let it settle.
    await Future<void>.delayed(Duration.zero);
  }

  group('offline queueing', () {
    test('persists the operation and does not replay it while offline',
        () async {
      await enqueueOffline('local_1');

      expect(replayed, isEmpty);
      expect(outbox.pendingCount('anon'), 1);
      expect(status.pendingCount, 1);
      expect(status.online, isFalse);
    });

    test('keeps queued work across a restart of the sync engine', () async {
      await enqueueOffline('local_1');

      // Simulate a process restart: a brand new SyncService over the same DB.
      final restarted = SyncService(
        connectivity: connectivity,
        status: SyncStatus(),
        db: temp.db,
        outbox: outbox,
        storage: storage,
      );
      restarted.registerHandler('car', (item) async => replayed.add(item));
      addTearDown(restarted.dispose);

      expect(outbox.pendingCount('anon'), 1);
    });

    test('syncNow refuses to run while offline', () async {
      await enqueueOffline('local_1');

      await sync.syncNow();

      expect(replayed, isEmpty);
      expect(outbox.pendingCount('anon'), 1);
      expect(status.syncing, isFalse);
    });
  });

  group('draining', () {
    test('replays queued operations once connectivity returns', () async {
      connectivity.debugSetOnline(false);
      final done = Completer<void>();
      sync.registerHandler('car', (item) async {
        replayed.add(item);
        if (!done.isCompleted) done.complete();
      });
      await sync.enqueue(
        entity: 'car',
        op: OutboxOp.update,
        entityId: 'local_1',
      );
      expect(replayed, isEmpty);

      connectivity.debugSetOnline(true);
      // The reconnect path is debounced by 3 seconds.
      await done.future.timeout(const Duration(seconds: 6));

      expect(replayed, hasLength(1));
      expect(replayed.single.entityId, 'local_1');
      await Future<void>.delayed(Duration.zero);
      expect(outbox.pendingCount('anon'), 0);
      expect(status.pendingCount, 0);
    });

    test('drains immediately when already online', () async {
      connectivity.debugSetOnline(true);
      final done = Completer<void>();
      sync.registerHandler('car', (item) async {
        replayed.add(item);
        if (!done.isCompleted) done.complete();
      });

      await sync.enqueue(
        entity: 'car',
        op: OutboxOp.create,
        entityId: 'local_2',
      );
      await done.future.timeout(const Duration(seconds: 2));

      expect(replayed, hasLength(1));
      await Future<void>.delayed(Duration.zero);
      expect(outbox.pendingCount('anon'), 0);
      expect(status.lastError, isNull);
      expect(status.lastSyncAt, isNotNull);
    });

    test('leaves work queued when no handler is registered for the entity',
        () async {
      connectivity.debugSetOnline(true);
      await sync.enqueue(entity: 'unknown', op: OutboxOp.update, entityId: 'x');
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(replayed, isEmpty);
      expect(outbox.pendingCount('anon'), 1);
      expect(status.lastSyncAt, isNull);
    });
  });

  group('failure handling', () {
    test('a retryable failure backs off instead of dropping the item',
        () async {
      connectivity.debugSetOnline(true);
      sync.registerHandler(
        'car',
        (item) async => throw SyncRetryException(
          retryAfter: const Duration(minutes: 5),
          cause: Exception('offline'),
        ),
      );

      await sync.enqueue(entity: 'car', op: OutboxOp.update, entityId: 'c1');
      await Future<void>.delayed(const Duration(milliseconds: 100));

      expect(outbox.pendingCount('anon'), 1);
      final items = outbox.pending('anon');
      expect(items, isEmpty); // gated by next_attempt_at
      final failed = outbox.failed('anon');
      expect(failed, isEmpty);
      final raw = temp.db.db.select(
        'SELECT attempts, next_attempt_at, status FROM outbox WHERE entity_id = ?',
        ['c1'],
      );
      expect(raw.single['attempts'], 1);
      expect(raw.single['status'], 'pending');
      expect(raw.single['next_attempt_at'], isNotNull);
      expect(status.lastError, isNotNull);
      expect(status.syncing, isFalse);
    });

    test('a permanent failure moves the item to the failed queue', () async {
      connectivity.debugSetOnline(true);
      sync.registerHandler(
        'car',
        (item) async => throw const SyncPermanentException('VIN already used'),
      );

      await sync.enqueue(entity: 'car', op: OutboxOp.create, entityId: 'c1');
      await Future<void>.delayed(const Duration(milliseconds: 100));

      expect(outbox.pendingCount('anon'), 0);
      final failed = outbox.failed('anon');
      expect(failed, hasLength(1));
      expect(failed.single.lastError, 'VIN already used');
      expect(failed.single.entityId, 'c1');
      expect(status.lastError, 'VIN already used');
    });

    test('gives up after the maximum number of automatic attempts', () async {
      connectivity.debugSetOnline(true);
      sync.registerHandler(
        'car',
        (item) async => throw SyncRetryException(
          retryAfter: Duration.zero, // always eligible for the next pass
        ),
      );

      await sync.enqueue(entity: 'car', op: OutboxOp.update, entityId: 'c1');
      // enqueue() starts the first pass itself; keep passing until the item is
      // retired to the failed queue. The guard keeps a regression from hanging.
      var passes = 0;
      while (outbox.failed('anon').isEmpty &&
          passes <= SyncBackoff.maxAutoAttempts + 5) {
        await sync.syncNow();
        passes++;
      }

      final failed = outbox.failed('anon');
      expect(failed, hasLength(1));
      expect(failed.single.attempts, SyncBackoff.maxAutoAttempts);
      expect(failed.single.lastError, 'Maximum retry attempts reached');
      expect(outbox.pendingCount('anon'), 0);
    });

    test('a failed item is not retried by a later sync pass', () async {
      connectivity.debugSetOnline(true);
      var calls = 0;
      sync.registerHandler('car', (item) async {
        calls++;
        throw const SyncPermanentException('nope');
      });

      await sync.enqueue(entity: 'car', op: OutboxOp.update, entityId: 'c1');
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await sync.syncNow();

      expect(calls, 1);
    });
  });

  group('backoff policy', () {
    test('treats timeouts, 408, 429 and 5xx as retryable', () {
      expect(SyncBackoff.isRetryableStatus(null), isTrue);
      expect(SyncBackoff.isRetryableStatus(408), isTrue);
      expect(SyncBackoff.isRetryableStatus(429), isTrue);
      expect(SyncBackoff.isRetryableStatus(500), isTrue);
      expect(SyncBackoff.isRetryableStatus(503), isTrue);
    });

    test('treats other 4xx as permanent', () {
      expect(SyncBackoff.isRetryableStatus(400), isFalse);
      expect(SyncBackoff.isRetryableStatus(404), isFalse);
      expect(SyncBackoff.isRetryableStatus(422), isFalse);
    });

    test('caps the exponential delay at one minute', () {
      expect(
        SyncBackoff.delayForAttempt(0, random: _FixedRandom(0)).inMilliseconds,
        lessThanOrEqualTo(2000),
      );
      expect(
        SyncBackoff.delayForAttempt(30, random: _FixedRandom(0)).inMilliseconds,
        lessThanOrEqualTo(60000),
      );
      expect(SyncBackoff.delayForAttempt(30, random: _FixedRandom(0)).inSeconds,
          lessThanOrEqualTo(60));
    });
  });

  group('mapSyncError', () {
    test('keeps explicit retryable and permanent classifications', () {
      const retry = SyncRetryException();
      const permanent = SyncPermanentException('bad');
      expect(mapSyncError(retry), same(retry));
      expect(mapSyncError(permanent), same(permanent));
    });

    test('maps unknown errors to retryable', () {
      expect(mapSyncError(Exception('boom')), isA<SyncRetryException>());
    });
  });
}

class _FixedRandom implements Random {
  _FixedRandom(this.value);
  final int value;

  @override
  int nextInt(int max) => value % max;

  @override
  double nextDouble() => 0;

  @override
  bool nextBool() => false;
}
