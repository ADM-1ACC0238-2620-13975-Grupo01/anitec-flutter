import 'package:anitec_flutter/app/router_paths.dart';
import 'package:anitec_flutter/core/designsystem/components.dart';
import 'package:anitec_flutter/core/network/app_error.dart';
import 'package:anitec_flutter/veterinary/presentation/patients_screen.dart';
import 'package:anitec_flutter/veterinary/presentation/vet_home_screen.dart';
import 'package:anitec_flutter/veterinary/veterinary_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../support/fakes.dart';
import 'pump_helpers.dart';
import 'vet_fixtures.dart';

/// The value text inside the metric card with this label.
Finder metricValue(String label, String value) => find.descendant(
  of: find.widgetWithText(MetricCard, label),
  matching: find.text(value),
);

final _routes = <RouteBase>[
  GoRoute(path: '/', builder: (context, state) => const VetHomeScreen()),
  GoRoute(
    path: Routes.animals,
    builder: (context, state) => const PatientsScreen(),
  ),
  GoRoute(
    path: Routes.health,
    builder: (context, state) => const Scaffold(body: Text('health tab')),
  ),
  ...veterinaryRoutes,
];

StubRepos _repos() {
  final repos = stubRepositories();
  stubVetCache(
    repos,
    clients: vetData.clients,
    herds: vetData.herds,
    animals: vetData.animals,
    events: vetData.events,
    activities: vetData.activities,
  );
  return repos;
}

void main() {
  Future<void> open(
    WidgetTester tester,
    StubRepos repos, {
    Locale locale = const Locale('en'),
  }) => pumpRouted(
    tester,
    repos: repos,
    initialLocation: '/',
    routes: _routes,
    locale: locale,
  );

  testWidgets(
    'shows the greeting, the totals over the accepted clients and what is recent',
    (tester) async {
      await open(tester, _repos());

      expect(find.text('Hello, Vera Vet'), findsOneWidget);
      expect(find.text('Veterinarian'), findsOneWidget);
      expect(metricValue('Clients', '1'), findsOneWidget);
      expect(metricValue('Need attention', '2'), findsOneWidget);
      expect(metricValue('Clinical records', '3'), findsOneWidget);
      expect(metricValue('Pending follow-ups', '1'), findsOneWidget);
      expect(metricValue('Upcoming activities', '2'), findsOneWidget);

      // Upcoming activities, soonest first, and the latest records of the patients of Ana only.
      expect(find.text('De Dora'), findsOneWidget);
      expect(find.text('Vacunar'), findsOneWidget);
      expect(find.text('Hecha'), findsNothing);
      expect(find.text('Pasada'), findsNothing);
      expect(find.text('Mora'), findsOneWidget);
      expect(find.text('Tita'), findsOneWidget);
      expect(find.text('Luna'), findsOneWidget);
      expect(find.text('DeDora'), findsNothing);
    },
  );

  testWidgets('shows a card per client with the state of the request', (
    tester,
  ) async {
    await open(tester, _repos());

    expect(find.text('Ana Pérez'), findsOneWidget);
    expect(find.text('2 farms · 3 animals'), findsOneWidget);
    expect(find.text('Los Pinos'), findsOneWidget);
    expect(find.text('2 alerts'), findsOneWidget);
    expect(find.text('2 species · 3 records · 1 follow-up'), findsOneWidget);
    expect(find.text('View patients'), findsOneWidget);

    // A client who has not accepted has no figures and no way to see patients.
    expect(find.text('Beto'), findsOneWidget);
    expect(find.text('Pending'), findsOneWidget);
    expect(find.text('Waiting for the rancher to accept.'), findsOneWidget);
    expect(find.text('Carla'), findsOneWidget);
    expect(find.text('Revoked'), findsOneWidget);
    expect(find.text('The rancher did not grant access.'), findsOneWidget);
    // No API text is shown raw.
    expect(find.text('Accepted'), findsNothing);
    expect(find.text('Revoked'), findsOneWidget);
  });

  testWidgets('renders in Spanish', (tester) async {
    await open(tester, _repos(), locale: spanish);

    expect(find.text('Hola, Vera Vet'), findsOneWidget);
    expect(find.text('Veterinario'), findsOneWidget);
    expect(metricValue('Clientes', '1'), findsOneWidget);
    expect(metricValue('Requieren atención', '2'), findsOneWidget);
    expect(metricValue('Registros clínicos', '3'), findsOneWidget);
    expect(metricValue('Seguimientos pendientes', '1'), findsOneWidget);
    expect(find.text('Tus clientes'), findsOneWidget);
    expect(find.text('Solicitar acceso'), findsOneWidget);
    expect(find.text('Revisar registros'), findsOneWidget);
    expect(find.text('2 fincas · 3 animales'), findsOneWidget);
    expect(find.text('Pendiente'), findsOneWidget);
    expect(find.text('Revocado'), findsOneWidget);
  });

  testWidgets('narrows the totals to one client', (tester) async {
    await open(tester, _repos());

    await tester.tap(find.byType(DropdownMenu<int?>));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(MenuItemButton, 'Ana Pérez'));
    await tester.pumpAndSettle();

    expect(metricValue('Clients', '1'), findsOneWidget);
    expect(metricValue('Upcoming activities', '1'), findsOneWidget);
    // The activity of another rancher left the list.
    expect(find.text('De Dora'), findsNothing);
    expect(find.text('Vacunar'), findsOneWidget);
  });

  testWidgets('says so when there are no clients yet', (tester) async {
    final repos = stubRepositories();
    stubVetCache(
      repos,
      clients: const [],
      herds: const [],
      animals: const [],
      events: const [],
      activities: const [],
    );
    await open(tester, repos);

    // A cache that stays empty after a good refresh is an empty dashboard, not an error.
    expect(
      find.text('You have no clients yet. Ask a rancher for access to start.'),
      findsOneWidget,
    );
    expect(metricValue('Clients', '0'), findsOneWidget);
    expect(find.byType(DropdownMenu<int?>), findsNothing);
  });

  testWidgets('"View patients" opens the patients tab on that client', (
    tester,
  ) async {
    await open(tester, _repos());

    await tester.tap(find.text('View patients'));
    await tester.pumpAndSettle();

    expect(find.text('Search by name, tag or breed'), findsOneWidget);
    expect(find.text('Luna'), findsOneWidget);
    expect(find.text('DeDora'), findsNothing);
    // The client is already chosen.
    expect(find.text('2 farms · 3 animals shown'), findsOneWidget);
  });

  testWidgets(
    '"Request access" opens the add-client screen and "View all" the list',
    (tester) async {
      final repos = _repos();
      when(repos.veterinary.availableRanchers).thenAnswer((_) async => [carla]);
      await open(tester, repos);

      await tester.tap(find.text('Request access'));
      await tester.pumpAndSettle();
      expect(find.text('Carla Ruiz'), findsOneWidget);

      tester.state<NavigatorState>(find.byType(Navigator).first).pop();
      await tester.pumpAndSettle();
      await tester.tap(find.text('View all'));
      await tester.pumpAndSettle();
      expect(
        find.text('Ranchers whose animals you look after.'),
        findsOneWidget,
      );
    },
  );

  testWidgets('"Review records" goes to the health tab', (tester) async {
    await open(tester, _repos());

    await tester.tap(find.text('Review records'));
    await tester.pumpAndSettle();

    expect(find.text('health tab'), findsOneWidget);
  });

  testWidgets('shows a spinner while the first load runs', (tester) async {
    final repos = stubRepositories();
    stubVetCache(repos);
    when(repos.veterinary.refresh)
        .thenAnswer((_) => Future.delayed(const Duration(seconds: 5)));
    await pumpRouted(
      tester,
      repos: repos,
      initialLocation: '/',
      routes: _routes,
      settle: false,
    );
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.textContaining('Loading your livestock'), findsOneWidget);
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets('a failed first load shows the error and retries', (
    tester,
  ) async {
    final repos = stubRepositories();
    stubVetCache(repos);
    when(repos.veterinary.refresh)
        .thenThrow(const AppException(NetworkError()));
    await open(tester, repos);

    expect(find.textContaining('Could not reach the server'), findsOneWidget);
    expect(metricValue('Clients', '0'), findsNothing);

    when(repos.veterinary.refresh).thenAnswer((_) async {});
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Could not reach the server'), findsNothing);
    expect(metricValue('Clients', '0'), findsOneWidget);
  });

  testWidgets('a failed refresh keeps the last data under a banner', (
    tester,
  ) async {
    final repos = _repos();
    await pumpRouted(
      tester,
      repos: repos,
      initialLocation: '/',
      routes: _routes,
      height: 800,
    );
    when(repos.veterinary.refresh)
        .thenThrow(const AppException(NetworkError()));

    // Pull-to-refresh needs a drag of a quarter of the height.
    await tester.drag(find.byType(ListView), const Offset(0, 700));
    await tester.pumpAndSettle();

    expect(
      find.text('You are offline. Showing the last data loaded.'),
      findsOneWidget,
    );
    expect(metricValue('Clinical records', '3'), findsOneWidget);
  });
}
