import 'dart:async';

import 'package:anitec_flutter/core/network/app_error.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/fakes.dart';

void main() {
  late StubRepos repos;
  late List<String> order;

  setUp(() {
    repos = stubRepositories();
    order = [];
    when(repos.veterinary.refresh)
        .thenAnswer((_) async => order.add('clients'));
    when(repos.livestock.refresh)
        .thenAnswer((_) async => order.add('livestock'));
    when(repos.sanitary.refresh).thenAnswer((_) async => order.add('sanitary'));
    when(repos.activities.refresh)
        .thenAnswer((_) async => order.add('activities'));
    when(repos.financial.refresh)
        .thenAnswer((_) async => order.add('financial'));
    when(repos.devices.refresh).thenAnswer((_) async => order.add('devices'));
  });

  test(
    'refreshes the clients first, then what depends on the animals',
    () async {
      await repos.refresher(veterinarianSession).refreshAll();

      expect(order, [
        'clients',
        'livestock',
        'sanitary',
        'activities',
        'financial',
        'devices',
      ]);
    },
  );

  test('does nothing when nobody is signed in', () async {
    await repos.refresher(null).refreshAll();

    expect(order, isEmpty);
  });

  test(
    'the first failure stops the run and keeps what was refreshed',
    () async {
      when(repos.sanitary.refresh)
          .thenThrow(const AppException(ServerError(500)));

      await expectLater(
        repos.refresher().refreshAll(),
        throwsA(isA<AppException>()),
      );

      expect(order, ['clients', 'livestock']);
    },
  );

  test(
    'overlapping calls share one run, and a later call starts a new one',
    () async {
      final gate = Completer<void>();
      when(repos.livestock.refresh).thenAnswer((_) => gate.future);
      final refresher = repos.refresher();

      final first = refresher.refreshAll();
      final second = refresher.refreshAll();
      gate.complete();
      await Future.wait([first, second]);

      verify(repos.livestock.refresh).called(1);

      await refresher.refreshAll();
      verify(repos.livestock.refresh).called(1);
    },
  );

  test('a failed run can be repeated', () async {
    var fail = true;
    when(repos.devices.refresh).thenAnswer((_) async {
      if (fail) throw const AppException(NetworkError());
    });
    final refresher = repos.refresher();

    await expectLater(refresher.refreshAll(), throwsA(isA<AppException>()));
    fail = false;
    await refresher.refreshAll();

    verify(repos.devices.refresh).called(2);
  });

  test(
    'a failure of the local database is reported as a failed refresh',
    () async {
      when(repos.livestock.refresh).thenThrow(StateError('database is locked'));
      final refresher = repos.refresher();

      await expectLater(
        refresher.refreshAll(),
        throwsA(
          isA<AppException>().having(
            (e) => e.error,
            'error',
            isA<UnknownError>(),
          ),
        ),
      );
      // The run is over, so a retry starts a new one.
      when(repos.livestock.refresh).thenAnswer((_) async {});
      await refresher.refreshAll();
    },
  );
}
