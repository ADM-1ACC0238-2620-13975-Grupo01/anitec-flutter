import 'package:anitec_flutter/app/home/home_controller.dart';
import 'package:anitec_flutter/core/network/app_error.dart';
import 'package:anitec_flutter/core/session/session_controller.dart';
import 'package:anitec_flutter/core/sync/sync_providers.dart';
import 'package:anitec_flutter/livestock/domain/livestock.dart';
import 'package:anitec_flutter/livestock/livestock_providers.dart';
import 'package:anitec_flutter/sanitary/sanitary_providers.dart';
import 'package:anitec_flutter/activities/activities_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/fakes.dart';

void main() {
  late StubRepos repos;
  late ProviderContainer container;

  setUp(() {
    repos = stubRepositories();
    container = ProviderContainer(
      overrides: [
        sessionControllerProvider.overrideWith(
          () => SignedInSessionController(rancherSession),
        ),
        livestockRepositoryProvider.overrideWithValue(repos.livestock),
        sanitaryRepositoryProvider.overrideWithValue(repos.sanitary),
        activitiesRepositoryProvider.overrideWithValue(repos.activities),
        dataRefresherProvider.overrideWithValue(repos.refresher()),
        clockProvider.overrideWithValue(() => today),
      ],
    );
    addTearDown(container.dispose);
  });

  /// Keeps the dashboard alive, which also starts its first refresh.
  void open() => container.listen(homeControllerProvider, (_, _) {});

  HomeState state() => container.read(homeControllerProvider);
  HomeController controller() =>
      container.read(homeControllerProvider.notifier);

  Future<void> loaded() => Future<void>.delayed(Duration.zero);

  test('starts refreshing and then shows the rancher\'s data', () async {
    open();
    expect(state().refreshing, isTrue);

    await loaded();

    expect(state().refreshing, isFalse);
    expect(state().error, isNull);
    final summary = state().summary!;
    expect(summary.animalCount, 3);
    expect(summary.recordCount, 2);
    expect(summary.upcomingCount, 1);
    expect(state().data!.today, today);
  });

  test(
    'shows the cached data at once, without waiting for the refresh',
    () async {
      when(repos.livestock.refresh)
          .thenAnswer((_) => Future<void>.delayed(const Duration(seconds: 30)));
      open();
      await loaded();

      expect(state().refreshing, isTrue);
      expect(state().summary!.animalCount, 3);
    },
  );

  test(
    'selecting a farm narrows the summary and null goes back to all',
    () async {
      open();
      await loaded();

      controller().onHerdSelected(2);
      expect(state().summary!.animalCount, 1);
      expect(state().summary!.attentionCount, 1);

      controller().onHerdSelected(null);
      expect(state().summary!.animalCount, 3);
    },
  );

  test('a failed first refresh with an empty cache keeps the error', () async {
    emptyCache(repos);
    when(repos.livestock.refresh).thenThrow(const AppException(NetworkError()));
    open();

    await loaded();

    expect(state().data, isNull);
    expect(state().error, isA<NetworkError>());
    expect(state().refreshing, isFalse);
  });

  test('an empty cache after a successful refresh shows zeros', () async {
    emptyCache(repos);
    open();

    await loaded();

    expect(state().data, isNotNull);
    expect(state().summary!.animalCount, 0);
    expect(state().error, isNull);
  });

  test(
    'a failed refresh keeps the data on screen and clears on success',
    () async {
      open();
      await loaded();
      when(repos.sanitary.refresh)
          .thenThrow(const AppException(ServerError(500)));

      await controller().refresh();

      expect(state().error, isA<ServerError>());
      expect(state().summary!.animalCount, 3);

      when(repos.sanitary.refresh).thenAnswer((_) async {});
      await controller().refresh();

      expect(state().error, isNull);
    },
  );

  test('a change in the cache reaches the dashboard', () async {
    open();
    await loaded();
    when(repos.livestock.watchAnimals).thenAnswer(
      (_) => Stream.value([
        ...animals.where((a) => a.herdId != 3),
        const Animal(id: 10, name: 'Nueva', status: 'Saludable', herdId: 1),
      ]),
    );
    container.invalidate(homeControllerProvider);
    open();
    await loaded();

    expect(state().summary!.animalCount, 4);
  });

  test('refresh calls every module once and joins overlapping calls', () async {
    open();
    await loaded();
    clearInteractions(repos.livestock);

    await Future.wait([controller().refresh(), controller().refresh()]);

    verify(repos.livestock.refresh).called(1);
  });
}
