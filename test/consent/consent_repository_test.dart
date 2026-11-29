import 'package:anitec_flutter/consent/data/consent_repository_impl.dart';
import 'package:anitec_flutter/consent/domain/consent.dart';
import 'package:anitec_flutter/core/network/app_error.dart';
import 'package:anitec_flutter/core/session/user_session.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/db.dart';
import '../support/fakes.dart';

Matcher _failsWith<T extends AppError>() =>
    throwsA(isA<AppException>().having((e) => e.error, 'error', isA<T>()));

void main() {
  late FakeAdapter adapter;

  ConsentRepositoryImpl build([UserSession? session = rancherSession]) =>
      ConsentRepositoryImpl(fakeDio(adapter), () => session);

  setUp(() {
    adapter = FakeAdapter({
      'GET rancher/7/veterinarian-links': (
        200,
        [
          {
            'id': 1,
            'veterinarianId': 9,
            'veterinarianName': 'Vera Vet',
            'veterinarianUsername': 'vet',
            'status': 'Pending',
            'requestedAt': '2026-10-20T08:30:00',
          },
          {'id': 2, 'status': 'Quizá'},
        ],
      ),
      'POST rancher/7/veterinarian-links/1/accept': (200, {'id': 1}),
      'POST rancher/7/veterinarian-links/1/reject': (200, {'id': 1}),
      'POST rancher/7/veterinarian-links/1/revoke': (200, {'id': 1}),
    });
  });

  test(
    'reads the requests with a state the app knows or a closed one',
    () async {
      final links = await build().links();

      expect(links, hasLength(2));
      expect(links.first.status, LinkStatus.pending);
      expect(links.first.displayName, 'Vera Vet');
      expect(links.first.requestedDay, '2026-10-20');
      // A state of a newer server is shown as closed, never as access.
      expect(links.last.status, LinkStatus.unknown);
      expect(links.last.requestedDay, '');
      expect(adapter.requests.single.path, 'rancher/7/veterinarian-links');
    },
  );

  test('answers a request with the endpoint of each decision', () async {
    final repository = build();

    await repository.accept(1);
    await repository.reject(1);
    await repository.revoke(1);

    expect(adapter.requests.map((r) => '${r.method} ${r.path}'), [
      'POST rancher/7/veterinarian-links/1/accept',
      'POST rancher/7/veterinarian-links/1/reject',
      'POST rancher/7/veterinarian-links/1/revoke',
    ]);
  });

  test('a request that was already answered is a conflict', () async {
    adapter.responses['POST rancher/7/veterinarian-links/1/accept'] = (
      409,
      null,
    );

    await expectLater(build().accept(1), _failsWith<ConflictError>());
  });

  test('revoking a veterinarian without access is not found', () async {
    adapter.responses['POST rancher/7/veterinarian-links/1/revoke'] = (
      404,
      null,
    );

    await expectLater(build().revoke(1), _failsWith<NotFoundError>());
  });

  test('without a connection every call fails with a network error', () async {
    adapter.offline = true;
    final repository = build();

    await expectLater(repository.links(), _failsWith<NetworkError>());
    await expectLater(repository.accept(1), _failsWith<NetworkError>());
    await expectLater(repository.reject(1), _failsWith<NetworkError>());
    await expectLater(repository.revoke(1), _failsWith<NetworkError>());
  });

  test('only a rancher can read or answer requests', () async {
    for (final session in [null, veterinarianSession]) {
      final repository = build(session);
      await expectLater(repository.links(), _failsWith<UnauthorizedError>());
      await expectLater(repository.accept(1), _failsWith<UnauthorizedError>());
    }
    expect(adapter.requests, isEmpty);
  });

  group('the three groups of the screen', () {
    const links = [
      VeterinarianLink(
        id: 1,
        veterinarianId: 1,
        status: LinkStatus.pending,
        veterinarianUsername: 'old',
        requestedAt: '2026-10-01T10:00:00',
      ),
      VeterinarianLink(
        id: 2,
        veterinarianId: 2,
        status: LinkStatus.pending,
        veterinarianName: 'New',
        requestedAt: '2026-10-05T10:00:00',
      ),
      VeterinarianLink(
        id: 3,
        veterinarianId: 3,
        status: LinkStatus.accepted,
        veterinarianName: 'zeta',
        requestedAt: '2026-09-01T10:00:00',
      ),
      VeterinarianLink(
        id: 4,
        veterinarianId: 4,
        status: LinkStatus.accepted,
        veterinarianName: 'Alfa',
        requestedAt: '2026-09-02T10:00:00',
      ),
      VeterinarianLink(
        id: 5,
        veterinarianId: 5,
        status: LinkStatus.rejected,
        requestedAt: '2026-08-01T10:00:00',
      ),
      VeterinarianLink(
        id: 6,
        veterinarianId: 6,
        status: LinkStatus.revoked,
        requestedAt: '2026-08-10T10:00:00',
      ),
    ];

    test('requests newest first, access by name, closed newest first', () {
      expect(links.pending.map((l) => l.id), [2, 1]);
      expect(links.withAccess.map((l) => l.id), [4, 3]);
      expect(links.closed.map((l) => l.id), [6, 5]);
    });

    test('a link without full name shows the username', () {
      expect(links.first.displayName, 'old');
    });
  });
}
