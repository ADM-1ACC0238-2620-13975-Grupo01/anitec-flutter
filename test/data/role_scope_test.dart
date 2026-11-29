import 'package:anitec_flutter/activities/data/activities_repository_impl.dart';
import 'package:anitec_flutter/core/database/app_database.dart';
import 'package:anitec_flutter/core/outbox/outbox.dart';
import 'package:anitec_flutter/devices/data/devices_repository_impl.dart';
import 'package:anitec_flutter/financial/data/financial_repository_impl.dart';
import 'package:anitec_flutter/livestock/data/livestock_repository_impl.dart';
import 'package:anitec_flutter/veterinary/data/veterinary_repository_impl.dart';
import 'package:anitec_flutter/veterinary/domain/vet_client.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/db.dart';
import '../support/fakes.dart';

void main() {
  late FakeAdapter adapter;
  late AppDatabase db;

  setUp(() {
    db = memoryDb();
    adapter = FakeAdapter({
      'GET veterinarian/9/clients': (
        200,
        [
          {
            'id': 1,
            'rancherId': 7,
            'rancherName': 'Ana',
            'status': 'Accepted',
            'herds': 2,
            'animals': 5,
          },
          {
            'id': 2,
            'rancherId': 8,
            'rancherName': 'Beto',
            'status': 'Pending',
            'herds': 0,
            'animals': 0,
          },
        ],
      ),
      'GET herds': (
        200,
        [
          {'id': 1, 'name': 'De Ana', 'ownerId': 7},
          {'id': 2, 'name': 'De Beto', 'ownerId': 8},
          {
            'id': 3,
            'name': 'Que nombra al vet',
            'ownerId': 50,
            'veterinarianId': 9,
          },
          {'id': 4, 'name': 'Ajena', 'ownerId': 99},
        ],
      ),
      'GET corrals': (
        200,
        [
          {'id': 1, 'name': 'C1', 'herdId': 1},
          {'id': 2, 'name': 'C2', 'herdId': 2},
        ],
      ),
      'GET animals': (
        200,
        [
          {'id': 1, 'name': 'Luna', 'status': 'Saludable', 'herdId': 1},
          {'id': 2, 'name': 'Mora', 'status': 'Saludable', 'herdId': 2},
          {'id': 3, 'name': 'Tita', 'status': 'Saludable', 'herdId': 3},
        ],
      ),
      'GET farm-events': (
        200,
        [
          {'id': 1, 'ownerId': 7, 'title': 'De Ana', 'date': 'd'},
          {'id': 2, 'ownerId': 8, 'title': 'De Beto', 'date': 'd'},
          {
            'id': 3,
            'ownerId': 99,
            'veterinarianId': 9,
            'title': 'Creada',
            'date': 'd',
          },
          {'id': 4, 'ownerId': 99, 'title': 'Ajena', 'date': 'd'},
        ],
      ),
      'GET devices': (
        200,
        [
          {'id': 1, 'name': 'Collar', 'herdId': 1},
          {'id': 2, 'name': 'Ajeno', 'herdId': 4},
          {'id': 3, 'name': 'Del animal', 'animalId': 3},
        ],
      ),
      'GET device-metrics': (
        200,
        [
          {
            'deviceId': 1,
            'type': 'Temp',
            'value': 38.5,
            'unit': 'C',
            'recordedAt': '2026-10-01T10:00:00',
          },
          {
            'deviceId': 1,
            'type': 'Temp',
            'value': 39.1,
            'unit': 'C',
            'recordedAt': '2026-10-02T10:00:00',
          },
        ],
      ),
      'GET financial-records': (
        200,
        [
          {'id': 1, 'ownerId': 7, 'type': 'Ingreso', 'amount': 10, 'date': 'd'},
          {'id': 2, 'ownerId': 8, 'type': 'Egreso', 'amount': 5, 'date': 'd'},
        ],
      ),
    });
  });

  test('a veterinarian sees only the clients that accepted and the farms that name them', () async {
    final dio = fakeDio(adapter);
    await VeterinaryRepositoryImpl(
      dio,
      db,
      () => veterinarianSession,
    ).refresh();
    final livestock = LivestockRepositoryImpl(
      dio,
      db,
      () => veterinarianSession,
    );

    await livestock.refresh();

    final clients = await VeterinaryRepositoryImpl(
      dio,
      db,
      () => veterinarianSession,
    ).watchClients().first;
    expect(clients.map((c) => c.rancherName), ['Ana', 'Beto']);
    expect(acceptedRancherIds(clients), {7});
    expect(
      (await livestock.watchHerds().first).map((h) => h.id),
      unorderedEquals([1, 3]),
    );
    expect((await livestock.watchCorrals().first).map((c) => c.id), [1]);
    expect(
      (await livestock.watchAnimals().first).map((a) => a.id),
      unorderedEquals([1, 3]),
    );
  });

  test('a rancher gets no clients and the request is not even made', () async {
    final dio = fakeDio(adapter);

    await VeterinaryRepositoryImpl(dio, db, () => rancherSession).refresh();

    expect(adapter.requests, isEmpty);
  });

  test('a veterinarian sees the activities they created and those of accepted clients', () async {
    final dio = fakeDio(adapter);
    await VeterinaryRepositoryImpl(
      dio,
      db,
      () => veterinarianSession,
    ).refresh();
    final activities = ActivitiesRepositoryImpl(
      dio,
      db,
      () => veterinarianSession,
    );

    await activities.refresh();

    expect(
      (await activities.watchActivities().first).map((a) => a.id),
      unorderedEquals([1, 3]),
    );
  });

  test('a veterinarian has no finances and none is requested', () async {
    final dio = fakeDio(adapter);
    final financial = FinancialRepositoryImpl(
      dio,
      db,
      () => veterinarianSession,
      OutboxQueue(db),
    );

    await financial.refresh();

    expect(adapter.requests, isEmpty);
    expect(await financial.watchRecords().first, isEmpty);
  });

  test('a rancher keeps only their own financial records', () async {
    final financial = FinancialRepositoryImpl(
      fakeDio(adapter),
      db,
      () => rancherSession,
      OutboxQueue(db),
    );

    await financial.refresh();

    expect((await financial.watchRecords().first).map((r) => r.id), [1]);
  });

  test(
    'devices follow the visible farms and animals and carry the latest reading',
    () async {
      final dio = fakeDio(adapter);
      await VeterinaryRepositoryImpl(
        dio,
        db,
        () => veterinarianSession,
      ).refresh();
      await LivestockRepositoryImpl(
        dio,
        db,
        () => veterinarianSession,
      ).refresh();
      final devices = DevicesRepositoryImpl(dio, db);

      await devices.refresh();

      final list = await devices.watchDevices().first;
      expect(list.map((d) => d.id), unorderedEquals([1, 3]));
      final collar = list.firstWhere((d) => d.id == 1);
      expect(collar.reading!.value, 39.1);
      expect(collar.readingCount, 2);
      expect(list.firstWhere((d) => d.id == 3).reading, isNull);
    },
  );

  test('nobody signed in refreshes nothing', () async {
    await LivestockRepositoryImpl(fakeDio(adapter), db, () => null).refresh();
    await ActivitiesRepositoryImpl(fakeDio(adapter), db, () => null).refresh();

    expect(adapter.requests, isEmpty);
  });
}
