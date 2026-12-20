import 'package:autivo/data/local/local_database.dart';
import 'package:autivo/data/local/outbox_dao.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/offline_harness.dart';

OutboxItem _pendingItem({
  required String userId,
  required String entityId,
  String entity = 'car',
  String op = OutboxOp.update,
}) => OutboxItem(
  id: 'outbox-$entityId',
  userId: userId,
  entity: entity,
  op: op,
  entityId: entityId,
  payload: const {},
  createdAt: DateTime.now(),
  attempts: 0,
  status: 'pending',
);

void main() {
  late TempDatabase temp;
  late LocalDatabase db;
  late OutboxDao outbox;

  setUp(() async {
    temp = await openTempDatabase();
    db = temp.db;
    outbox = OutboxDao(db);
  });

  tearDown(() async {
    await temp.dispose();
  });

  group('cache entries', () {
    test('round-trips an entity and lists it per user', () {
      db.upsertEntity('u1', 'car', 'c1', {'id': 'c1', 'mileage': 10});
      db.upsertEntity('u2', 'car', 'c2', {'id': 'c2', 'mileage': 20});

      expect(db.getEntity('u1', 'car', 'c1'), {'id': 'c1', 'mileage': 10});
      expect(db.getEntity('u2', 'car', 'c1'), isNull);
      expect(db.getEntityList('u1', 'car'), hasLength(1));
      expect(db.getEntityList('u2', 'car'), hasLength(1));
    });

    test('deletes a single entity without touching the rest', () {
      db.upsertEntity('u1', 'car', 'c1', {'id': 'c1'});
      db.upsertEntity('u1', 'car', 'c2', {'id': 'c2'});

      db.deleteEntity('u1', 'car', 'c1');

      expect(db.getEntity('u1', 'car', 'c1'), isNull);
      expect(db.getEntity('u1', 'car', 'c2'), isNotNull);
    });
  });

  group('upsertEntitiesMerge', () {
    test('drops cached rows the server no longer returns', () {
      db.upsertEntity('u1', 'car', 'kept', {'id': 'kept'});
      db.upsertEntity('u1', 'car', 'deleted', {'id': 'deleted'});

      db.upsertEntitiesMerge(
        'u1',
        'car',
        [
          {'id': 'kept', 'mileage': 42},
        ],
        (m) => (m['id'] ?? '').toString(),
      );

      expect(db.getEntity('u1', 'car', 'deleted'), isNull);
      expect(db.getEntity('u1', 'car', 'kept')?['mileage'], 42);
    });

    test('keeps offline-created rows that the server has never seen', () {
      db.upsertEntity('u1', 'car', 'local_abc', {'id': 'local_abc'});

      db.upsertEntitiesMerge(
        'u1',
        'car',
        [
          {'id': 'server-car'},
        ],
        (m) => (m['id'] ?? '').toString(),
      );

      expect(db.getEntity('u1', 'car', 'local_abc'), isNotNull);
      expect(db.getEntity('u1', 'car', 'server-car'), isNotNull);
    });

    test('never overwrites a row that still has a pending outbox item', () {
      db.upsertEntity(
        'u1',
        'car',
        'c1',
        {'id': 'c1', 'mileage': 999},
      );
      outbox.enqueue(_pendingItem(userId: 'u1', entityId: 'c1'));

      db.upsertEntitiesMerge(
        'u1',
        'car',
        [
          {'id': 'c1', 'mileage': 1},
        ],
        (m) => (m['id'] ?? '').toString(),
      );

      // The local edit wins until its outbox item has been replayed.
      expect(db.getEntity('u1', 'car', 'c1')?['mileage'], 999);
    });

    test('protects rows whose outbox item already failed', () {
      db.upsertEntity('u1', 'car', 'c1', {'id': 'c1', 'color': 'red'});
      outbox.enqueue(
        OutboxItem(
          id: 'outbox-c1',
          userId: 'u1',
          entity: 'car',
          op: OutboxOp.update,
          entityId: 'c1',
          payload: const {},
          createdAt: DateTime.now(),
          attempts: 3,
          status: 'failed',
        ),
      );

      db.upsertEntitiesMerge(
        'u1',
        'car',
        [
          {'id': 'c1', 'color': 'blue'},
        ],
        (m) => (m['id'] ?? '').toString(),
      );

      expect(db.getEntity('u1', 'car', 'c1')?['color'], 'red');
    });
  });

  group('account isolation', () {
    test('wipeUser removes only that accountâ€™s cache and outbox', () async {
      db.upsertEntity('u1', 'car', 'c1', {'id': 'c1'});
      db.upsertEntity('u2', 'car', 'c2', {'id': 'c2'});
      outbox.enqueue(_pendingItem(userId: 'u1', entityId: 'c1'));
      outbox.enqueue(_pendingItem(userId: 'u2', entityId: 'c2'));

      await db.wipeUser('u1');

      expect(db.getEntityList('u1', 'car'), isEmpty);
      expect(outbox.pendingCount('u1'), 0);
      expect(db.getEntityList('u2', 'car'), hasLength(1));
      expect(outbox.pendingCount('u2'), 1);
    });

    test('wipeAll empties the database and leaves it usable', () async {
      db.upsertEntity('u1', 'car', 'c1', {'id': 'c1'});
      outbox.enqueue(_pendingItem(userId: 'u1', entityId: 'c1'));

      await db.wipeAll();

      expect(db.getEntityList('u1', 'car'), isEmpty);
      expect(outbox.pendingCount('u1'), 0);

      // Still open and encrypted after the wipe.
      db.upsertEntity('u1', 'car', 'c2', {'id': 'c2'});
      expect(db.getEntity('u1', 'car', 'c2'), isNotNull);
    });
  });
}
