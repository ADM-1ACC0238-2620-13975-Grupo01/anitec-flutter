import 'package:anitec_flutter/core/database/app_database.dart';
import 'package:anitec_flutter/core/network/app_error.dart';
import 'package:anitec_flutter/core/session/user_session.dart';
import 'package:anitec_flutter/veterinary/data/veterinary_repository_impl.dart';
import 'package:anitec_flutter/veterinary/domain/available_rancher.dart';
import 'package:anitec_flutter/veterinary/domain/vet_client.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/db.dart';
import '../support/fakes.dart';

const _ana = {
  'id': 1,
  'rancherId': 7,
  'rancherName': 'Ana Pérez',
  'status': 'Accepted',
  'herds': 2,
  'animals': 5,
};
const _beto = {
  'id': 2,
  'rancherId': 8,
  'rancherName': 'Beto',
  'status': 'Pending',
};

void main() {
  late AppDatabase db;
  late FakeAdapter adapter;
  late VeterinaryRepositoryImpl repository;

  VeterinaryRepositoryImpl build({UserSession session = veterinarianSession}) =>
      VeterinaryRepositoryImpl(fakeDio(adapter), db, () => session);

  setUp(() {
    db = memoryDb();
    adapter = FakeAdapter({
      'GET veterinarian/9/clients': (200, [_ana, _beto]),
      'GET veterinarian/9/available-ranchers': (
        200,
        [
          {
            'id': 11,
            'username': 'carla',
            'fullName': 'Carla Ruiz',
            'herds': 1,
            'animals': 3,
          },
          {'id': 12, 'username': 'dario'},
        ],
      ),
      'POST veterinarian/9/clients/11': (
        201,
        {'id': 3, 'veterinarianId': 9, 'rancherId': 11, 'status': 'Pending'},
      ),
      'DELETE veterinarian/9/clients/8': (204, null),
    });
    repository = build();
  });

  test('refresh keeps every link with its state, sorted by name', () async {
    await repository.refresh();

    final clients = await repository.watchClients().first;
    expect(clients.map((c) => c.rancherName), ['Ana Pérez', 'Beto']);
    expect(clients.first.isAccepted, isTrue);
    expect(clients.last.isPending, isTrue);
    expect(clients.last.herds, 0);
    expect(acceptedRancherIds(clients), {7});
  });

  test(
    'lists the ranchers that can still be asked, with a safe name',
    () async {
      final ranchers = await repository.availableRanchers();

      expect(ranchers.map((r) => r.displayName), ['Carla Ruiz', 'dario']);
      expect(ranchers.first.herds, 1);
      expect(ranchers.last.animals, 0);
      expect(adapter.requests.single.path, 'veterinarian/9/available-ranchers');
    },
  );

  test('asking for access posts the link and refreshes the clients', () async {
    await repository.addClient(11);

    expect(adapter.requests.map((r) => '${r.method} ${r.path}'), [
      'POST veterinarian/9/clients/11',
      'GET veterinarian/9/clients',
    ]);
  });

  test(
    'removing a client deletes the link and drops it from the cache',
    () async {
      await repository.refresh();

      await repository.removeClient(8);

      expect(adapter.requests.last.method, 'DELETE');
      final clients = await repository.watchClients().first;
      expect(clients.map((c) => c.rancherId), [7]);
    },
  );

  test('a rancher that already has a request answers a conflict', () async {
    adapter.responses['POST veterinarian/9/clients/11'] = (409, null);

    await expectLater(
      repository.addClient(11),
      throwsA(
        isA<AppException>().having(
          (e) => e.error,
          'error',
          isA<ConflictError>(),
        ),
      ),
    );
  });

  test('a user who is not a rancher is a 404 and nothing is cached', () async {
    adapter.responses['POST veterinarian/9/clients/11'] = (404, null);

    await expectLater(
      repository.addClient(11),
      throwsA(
        isA<AppException>().having(
          (e) => e.error,
          'error',
          isA<NotFoundError>(),
        ),
      ),
    );
    expect(await repository.watchClients().first, isEmpty);
  });

  test('without a connection the writes fail and the cache stays', () async {
    await repository.refresh();
    adapter.offline = true;

    for (final write in [
      () => repository.addClient(11),
      () => repository.removeClient(8),
      repository.availableRanchers,
    ]) {
      await expectLater(
        write(),
        throwsA(
          isA<AppException>().having(
            (e) => e.error,
            'error',
            isA<NetworkError>(),
          ),
        ),
      );
    }
    expect((await repository.watchClients().first), hasLength(2));
  });

  test('a rancher has no clients and cannot ask for access', () async {
    final asRancher = build(session: rancherSession);

    await asRancher.refresh();
    expect(adapter.requests, isEmpty);
    await expectLater(
      asRancher.addClient(11),
      throwsA(
        isA<AppException>().having(
          (e) => e.error,
          'error',
          isA<UnauthorizedError>(),
        ),
      ),
    );
  });

  test('searches the ranchers by name or username', () {
    const ranchers = [
      AvailableRancher(id: 1, username: 'carla', fullName: 'Carla Ruiz'),
      AvailableRancher(id: 2, username: 'dario'),
    ];

    expect(searchRanchers(ranchers, ' RUIZ ').map((r) => r.id), [1]);
    expect(searchRanchers(ranchers, 'dar').map((r) => r.id), [2]);
    expect(searchRanchers(ranchers, 'carla').map((r) => r.id), [1]);
    expect(searchRanchers(ranchers, ''), ranchers);
    expect(initialsOf('Carla  Ruiz Gómez'), 'CR');
    expect(initialsOf('  '), '?');
  });
}
