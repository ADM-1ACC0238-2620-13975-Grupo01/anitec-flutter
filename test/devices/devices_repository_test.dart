import 'package:anitec_flutter/core/database/app_database.dart';
import 'package:anitec_flutter/core/network/app_error.dart';
import 'package:anitec_flutter/devices/data/devices_repository_impl.dart';
import 'package:anitec_flutter/devices/domain/device.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';

import '../support/db.dart';
import '../support/fakes.dart';

Map<String, dynamic> deviceJson({
  int id = 1,
  String name = 'Collar 01',
  String type = 'SmartCollar',
  int? herdId = 1,
  int? animalId,
  String status = 'Online',
}) => {
  'id': id,
  'name': name,
  'type': type,
  'serialNumber': 'IOT-001',
  'status': status,
  'herdId': herdId,
  'animalId': animalId,
};

Map<String, dynamic> metric(int deviceId, String at, num value) => {
  'id': 1,
  'deviceId': deviceId,
  'type': 'Temperature',
  'value': value,
  'unit': '°C',
  'recordedAt': at,
};

const draft = DeviceDraft(
  name: ' Collar 01 ',
  type: DeviceTypes.smartCollar,
  serialNumber: ' IOT-001 ',
  status: DeviceStatuses.online,
  herdId: 1,
);

void main() {
  late FakeAdapter adapter;
  late AppDatabase db;
  late DevicesRepositoryImpl repository;

  setUp(() async {
    db = memoryDb();
    adapter = FakeAdapter({});
    repository = DevicesRepositoryImpl(fakeDio(adapter), db);
    // Farms 1 and 2 are the rancher's.
    await db
        .into(db.herds)
        .insert(
          HerdsCompanion.insert(
            id: const Value(1),
            name: 'Los Pinos',
            ownerId: 7,
          ),
        );
  });

  Future<List<Device>> cached() => repository.watchDevices().first;

  group('normalization', () {
    test('maps older labels to the canonical value and keeps unknown text', () {
      expect(DeviceTypes.normalize('Collar inteligente'), 'SmartCollar');
      expect(DeviceTypes.normalize('arete de identificación'), 'RFIDTag');
      expect(DeviceTypes.normalize('scale'), 'Scale');
      expect(DeviceTypes.normalize('Drone'), 'Drone');
      expect(DeviceStatuses.normalize('Activo'), 'Online');
      expect(DeviceStatuses.normalize('mantenimiento'), 'Maintenance');
      expect(DeviceStatuses.normalize('offline'), 'Offline');
      expect(DeviceStatuses.normalize('???'), '???');
    });
  });

  group('create', () {
    test(
      'sends all six fields, with null where it does not apply, and caches it',
      () async {
        adapter.responses['POST devices'] = (201, deviceJson(id: 9));

        final device = await repository.create(draft);

        final request = adapter.requests.single;
        expect(request.method, 'POST');
        expect(request.body, {
          'name': 'Collar 01',
          'type': 'SmartCollar',
          'serialNumber': 'IOT-001',
          'status': 'Online',
          'herdId': 1,
          'animalId': null,
        });
        expect(device.id, 9);
        expect((await cached()).single.id, 9);
      },
    );

    test('without a connection it fails and caches nothing', () async {
      adapter.offline = true;

      await expectLater(
        repository.create(draft),
        throwsA(
          isA<AppException>().having(
            (e) => e.error,
            'error',
            isA<NetworkError>(),
          ),
        ),
      );
      expect(await cached(), isEmpty);
    });

    test('a draft cannot belong to a farm and an animal at once', () {
      expect(
        () => DeviceDraft(
          name: 'x',
          type: 'Scale',
          serialNumber: 'y',
          status: 'Online',
          herdId: 1,
          animalId: 2,
        ),
        throwsA(isA<AssertionError>()),
      );
    });
  });

  group('update and delete', () {
    setUp(() async {
      adapter.responses['GET devices'] = (200, [deviceJson()]);
      adapter.responses['GET device-metrics'] = (
        200,
        [
          metric(1, '2026-10-20T08:00:00', 38.5),
          metric(1, '2026-10-21T08:00:00', 39.1),
        ],
      );
      await repository.refresh();
      adapter.requests.clear();
    });

    test('an update keeps the cached readings', () async {
      adapter.responses['PUT devices/1'] = (
        200,
        deviceJson(name: 'Collar renamed', status: 'Maintenance'),
      );

      await repository.update(
        1,
        const DeviceDraft(
          name: 'Collar renamed',
          type: 'SmartCollar',
          serialNumber: 'IOT-001',
          status: 'Maintenance',
          herdId: 1,
        ),
      );

      final request = adapter.requests.single;
      expect(request.method, 'PUT');
      expect((request.body as Map).keys, {
        'name',
        'type',
        'serialNumber',
        'status',
        'herdId',
        'animalId',
      });
      final device = (await cached()).single;
      expect(device.name, 'Collar renamed');
      expect(device.status, 'Maintenance');
      expect(device.readingCount, 2);
      expect(device.reading?.value, 39.1);
    });

    test('a delete drops the device from the cache', () async {
      adapter.responses['DELETE devices/1'] = (204, null);

      await repository.delete(1);

      expect(adapter.requests.single.method, 'DELETE');
      expect(await cached(), isEmpty);
    });

    test('a refused delete keeps the device', () async {
      adapter.responses['DELETE devices/1'] = (403, null);

      await expectLater(repository.delete(1), throwsA(isA<AppException>()));
      expect(await cached(), hasLength(1));
    });
  });

  group('readings', () {
    test('the history comes newest first', () async {
      adapter.responses['GET devices/1/metrics'] = (
        200,
        [
          metric(1, '2026-10-20T08:00:00', 1),
          metric(1, '2026-10-22T08:00:00', 3),
          metric(1, '2026-10-21T08:00:00', 2),
        ],
      );

      final history = await repository.history(1);

      expect([for (final r in history) r.value], [3, 2, 1]);
    });

    test('the latest reading is read from its endpoint', () async {
      adapter.responses['GET devices/1/latest-metric'] = (
        200,
        metric(1, '2026-10-22T08:00:00', 3),
      );

      final latest = await repository.latestReading(1);

      expect(latest?.value, 3);
      expect(latest?.unit, '°C');
    });

    test(
      'a device without readings answers 404 and that is not a failure',
      () async {
        adapter.responses['GET devices/1/latest-metric'] = (404, null);

        expect(await repository.latestReading(1), isNull);
      },
    );

    test('other failures of the latest reading still surface', () async {
      adapter.responses['GET devices/1/latest-metric'] = (500, null);

      await expectLater(
        repository.latestReading(1),
        throwsA(isA<AppException>()),
      );
    });
  });
}
