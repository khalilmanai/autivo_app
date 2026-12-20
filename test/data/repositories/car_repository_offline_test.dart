import 'dart:convert';
import 'dart:typed_data';

import 'package:autivo/core/sync/connectivity_service.dart';
import 'package:autivo/core/sync/sync_service.dart';
import 'package:autivo/core/sync/sync_status.dart';
import 'package:autivo/data/datasources/remote/car_api.dart';
import 'package:autivo/data/local/outbox_dao.dart';
import 'package:autivo/data/models/car.dart';
import 'package:autivo/data/repositories/car_repository_impl.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/offline_harness.dart';

/// Records every request and lets a test decide how each one answers, so the
/// repository can be exercised with no network at all.
class _RecordingAdapter implements HttpClientAdapter {
  _RecordingAdapter(this.handler);

  Future<ResponseBody> Function(RequestOptions options) handler;
  final calls = <String>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    calls.add('${options.method} ${options.path}');
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _json(Map<String, dynamic> data, int statusCode) =>
    ResponseBody.fromString(
      jsonEncode(data),
      statusCode,
      headers: {Headers.contentTypeHeader: [Headers.jsonContentType]},
    );

Future<ResponseBody> _noNetwork(RequestOptions options) async =>
    throw DioException.connectionError(
      requestOptions: options,
      reason: 'no internet connection',
    );

Map<String, dynamic> _serverCar({String id = 'srv-1', int mileage = 100}) => {
  'id': id,
  'ownerId': 'user-1',
  'make': 'Toyota',
  'model': 'Corolla',
  'year': 2021,
  'fuelType': 'gasoline',
  'transmission': 'automatic',
  'mileage': mileage,
  'color': '#ffffff',
  'colorName': 'White',
  'vin': '1HGCM82633A004352',
  'licensePlate': '123-TN-4567',
  'engine': '1.6L',
  'status': 'active',
  'serviceInterval': 10000,
  'identification': {
    'method': 'manual',
    'confidence': 'high',
    'confirmedByUser': true,
  },
  'createdAt': '2026-01-01T00:00:00.000',
  'updatedAt': '2026-01-01T00:00:00.000',
};

CreateCarRequest _request({int mileage = 120}) => CreateCarRequest(
  make: 'Toyota',
  model: 'Corolla',
  year: 2021,
  fuelType: 'gasoline',
  transmission: 'automatic',
  mileage: mileage,
  color: '#ffffff',
  colorName: 'White',
  vin: '1HGCM82633A004352',
  licensePlate: '123-TN-4567',
  engine: '1.6L',
);

void main() {
  late TempDatabase temp;
  late _RecordingAdapter adapter;
  late ConnectivityService connectivity;
  late SyncService sync;
  late CarRepository repo;
  late OutboxDao outbox;

  setUp(() async {
    temp = await openTempDatabase();
    outbox = OutboxDao(temp.db);
    adapter = _RecordingAdapter(_jsonOk);
    final dio = Dio(BaseOptions(baseUrl: 'http://test'));
    dio.httpClientAdapter = adapter;
    connectivity = ConnectivityService();
    final storage = FakeSecureStorageService()..userId = 'user-1';
    sync = SyncService(
      connectivity: connectivity,
      status: SyncStatus(),
      db: temp.db,
      outbox: outbox,
      storage: storage,
    );
    repo = CarRepository(CarApi(dio), temp.db, storage, connectivity, sync);
    // Every test starts with the radio off unless it says otherwise.
    connectivity.debugSetOnline(false);
  });

  tearDown(() async {
    sync.dispose();
    await temp.dispose();
  });

  void seedServerCar({String id = 'srv-1', int mileage = 100}) {
    temp.db.upsertEntity('user-1', 'car', id, _serverCar(id: id, mileage: mileage));
  }

  group('reads', () {
    test('listCars serves the cache and never touches the network', () async {
      seedServerCar(mileage: 42);

      final result = await repo.listCars();

      expect(result.isSuccess, isTrue);
      expect(result.data!.single.mileage, 42);
      expect(adapter.calls, isEmpty);
    });

    test('listCars returns an empty list instead of failing offline', () async {
      final result = await repo.listCars();

      expect(result.isSuccess, isTrue);
      expect(result.data, isEmpty);
      expect(adapter.calls, isEmpty);
    });

    test('getCar serves the cache for a server id while offline', () async {
      seedServerCar();

      final result = await repo.getCar('srv-1');

      expect(result.isSuccess, isTrue);
      expect(result.data!.id, 'srv-1');
      expect(adapter.calls, isEmpty);
    });

    test('getCar fails with NETWORK_ERROR when nothing is cached', () async {
      final result = await repo.getCar('srv-1');

      expect(result.isFailure, isTrue);
      expect(result.error!.code, 'NETWORK_ERROR');
      expect(adapter.calls, isEmpty);
    });

    test('listCars falls back to the cache when the network drops mid-call',
        () async {
      connectivity.debugSetOnline(true);
      seedServerCar(mileage: 7);
      adapter.handler = _noNetwork;

      final result = await repo.listCars();

      expect(result.isSuccess, isTrue);
      expect(result.data!.single.mileage, 7);
    });
  });

  group('writes while offline', () {
    test('createCar stores a local record and queues the create', () async {
      final result = await repo.createCar(_request());

      expect(result.isSuccess, isTrue);
      final car = result.data!;
      expect(car.id, startsWith('local_'));
      expect(temp.db.getEntity('user-1', 'car', car.id), isNotNull);

      final pending = outbox.pending('user-1');
      expect(pending, hasLength(1));
      expect(pending.single.op, OutboxOp.create);
      expect(pending.single.entityId, car.id);
      expect(adapter.calls, isEmpty);
    });

    test('updateCar patches the cached record and queues the update',
        () async {
      seedServerCar(mileage: 100);

      final result = await repo.updateCar(
        'srv-1',
        const UpdateCarRequest(mileage: 555),
      );

      expect(result.isSuccess, isTrue);
      expect(result.data!.mileage, 555);
      expect(temp.db.getEntity('user-1', 'car', 'srv-1')?['mileage'], 555);
      // Fields the request never mentioned must survive the local merge.
      final cached = temp.db.getEntity('user-1', 'car', 'srv-1');
      expect(cached?['make'], 'Toyota');
      expect(cached?['vin'], '1HGCM82633A004352');
      expect(cached?['ownerId'], 'user-1');
      expect(outbox.pending('user-1').single.op, OutboxOp.update);
      expect(adapter.calls, isEmpty);
    });

    test('deleteCar drops the cached record and queues the delete', () async {
      seedServerCar();

      final result = await repo.deleteCar('srv-1');

      expect(result.isSuccess, isTrue);
      expect(temp.db.getEntity('user-1', 'car', 'srv-1'), isNull);
      expect(outbox.pending('user-1').single.op, OutboxOp.delete);
      expect(adapter.calls, isEmpty);
    });

    test('deleting an offline-created car cancels its queued create',
        () async {
      final created = await repo.createCar(_request());
      expect(outbox.pending('user-1'), hasLength(1));

      final result = await repo.deleteCar(created.data!.id);

      expect(result.isSuccess, isTrue);
      expect(outbox.pending('user-1'), isEmpty);
      expect(temp.db.getEntity('user-1', 'car', created.data!.id), isNull);
      expect(adapter.calls, isEmpty);
    });

    test('updateCar fails only when the record is nowhere to be found',
        () async {
      final result = await repo.updateCar(
        'srv-1',
        const UpdateCarRequest(mileage: 555),
      );

      expect(result.isFailure, isTrue);
      expect(result.error!.code, 'NOT_FOUND');
    });
  });

  group('online with a dead connection', () {
    test('createCar still queues instead of losing the input', () async {
      connectivity.debugSetOnline(true);
      adapter.handler = _noNetwork;

      final result = await repo.createCar(_request());

      expect(result.isSuccess, isTrue);
      expect(result.data!.id, startsWith('local_'));
      expect(outbox.pending('user-1').single.op, OutboxOp.create);
    });

    test('updateCar still queues on a connection error', () async {
      connectivity.debugSetOnline(true);
      seedServerCar();
      adapter.handler = _noNetwork;

      final result = await repo.updateCar(
        'srv-1',
        const UpdateCarRequest(mileage: 555),
      );

      expect(result.isSuccess, isTrue);
      expect(result.data!.mileage, 555);
      expect(outbox.pending('user-1'), hasLength(1));
    });

    test('a server rejection is not queued and is surfaced as-is', () async {
      connectivity.debugSetOnline(true);
      adapter.handler = (options) async =>
          _json({'success': false, 'error': {'code': 'VIN_ALREADY_EXISTS'}}, 409);

      final result = await repo.createCar(_request());

      expect(result.isFailure, isTrue);
      expect(result.error!.code, 'VIN_ALREADY_EXISTS');
      expect(outbox.pending('user-1'), isEmpty);
    });
  });

  group('reconnect', () {
    test('an offline create is replayed and its temp id is remapped',
        () async {
      final created = await repo.createCar(_request());
      final localId = created.data!.id;
      // A queued maintenance record references the temp id too.
      temp.db.upsertEntity(
        'user-1',
        'maintenance',
        'm1',
        {'id': 'm1', 'carId': localId},
      );

      connectivity.debugSetOnline(true);
      adapter.handler =
          (options) async => _json({'success': true, 'data': {'car': _serverCar()}}, 200);

      await sync.syncNow();

      expect(outbox.pending('user-1'), isEmpty);
      expect(temp.db.getEntity('user-1', 'car', localId), isNull);
      final synced = temp.db.getEntity('user-1', 'car', 'srv-1');
      expect(synced, isNotNull);
      expect(synced!['mileage'], 100);
      // The maintenance record now points at the server id.
      expect(
        temp.db.getEntity('user-1', 'maintenance', 'm1')?['carId'],
        'srv-1',
      );
      expect(adapter.calls, ['POST /cars']);
    });

    test('a queued update is replayed against the server', () async {
      seedServerCar(mileage: 100);
      await repo.updateCar('srv-1', const UpdateCarRequest(mileage: 999));

      connectivity.debugSetOnline(true);
      adapter.handler =
          (options) async => _json(
            {'success': true, 'data': {'car': _serverCar(mileage: 999)}},
            200,
          );

      await sync.syncNow();

      expect(outbox.pending('user-1'), isEmpty);
      expect(temp.db.getEntity('user-1', 'car', 'srv-1')?['mileage'], 999);
      expect(adapter.calls, ['PATCH /cars/srv-1']);
    });

    test('a queued delete is replayed and clears the local row', () async {
      seedServerCar();
      await repo.deleteCar('srv-1');

      connectivity.debugSetOnline(true);
      adapter.handler = (options) async => _json({'success': true}, 200);

      await sync.syncNow();

      expect(outbox.pending('user-1'), isEmpty);
      expect(temp.db.getEntity('user-1', 'car', 'srv-1'), isNull);
      expect(adapter.calls, ['DELETE /cars/srv-1']);
    });
  });
}

Future<ResponseBody> _jsonOk(RequestOptions options) async =>
    _json({'success': true}, 200);
