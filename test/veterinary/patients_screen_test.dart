import 'package:anitec_flutter/app/router_paths.dart';
import 'package:anitec_flutter/veterinary/domain/vet_client.dart';
import 'package:anitec_flutter/veterinary/presentation/patients_screen.dart';
import 'package:anitec_flutter/veterinary/veterinary_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../support/fakes.dart';
import 'pump_helpers.dart';
import 'vet_fixtures.dart';

final _routes = <RouteBase>[
  GoRoute(
    path: Routes.animals,
    builder: (context, state) => const PatientsScreen(),
  ),
  ...veterinaryRoutes,
];

StubRepos _repos({List<VetClient>? clients}) {
  final repos = stubRepositories();
  stubVetCache(
    repos,
    clients: clients ?? vetData.clients,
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
    double height = 2400,
  }) => pumpRouted(
    tester,
    repos: repos,
    initialLocation: Routes.animals,
    routes: _routes,
    locale: locale,
    height: height,
  );

  testWidgets(
    'lists the animals of the clients who accepted, under the name of the client',
    (tester) async {
      await open(tester, _repos());

      expect(find.text('Luna'), findsOneWidget);
      expect(find.text('Mora'), findsOneWidget);
      expect(find.text('Tita'), findsOneWidget);
      // Not the animals of a pending client, of a farm that only names the veterinarian, or archived ones.
      expect(find.text('DeBeto'), findsNothing);
      expect(find.text('DeDora'), findsNothing);
      expect(find.text('Vieja'), findsNothing);
      // Only the client that accepted heads a group.
      expect(find.text('Ana Pérez'), findsOneWidget);
      expect(find.text('T-001'), findsOneWidget);
      expect(find.text('Bovino · Holstein · Los Pinos'), findsOneWidget);
      expect(find.text('3 farms · 3 animals shown'), findsNothing);
      expect(find.text('2 farms · 3 animals shown'), findsOneWidget);
      // The status is localized, never the raw API text.
      expect(find.text('Under observation'), findsOneWidget);
      expect(find.text('In treatment'), findsOneWidget);
      expect(find.text('Healthy'), findsOneWidget);
      expect(find.text('Observacion'), findsNothing);
    },
  );

  testWidgets('renders in Spanish', (tester) async {
    await open(tester, _repos(), locale: spanish);

    expect(find.text('Buscar por nombre, arete o raza'), findsOneWidget);
    expect(find.text('Ver historial'), findsNWidgets(3));
    expect(find.text('En observación'), findsOneWidget);
    expect(find.text('En tratamiento'), findsOneWidget);
    expect(find.text('Saludable'), findsOneWidget);
    expect(find.text('2 fincas · 3 animales en vista'), findsOneWidget);
  });

  testWidgets('asks to add a client while nobody accepted', (tester) async {
    await open(
      tester,
      _repos(
        clients: const [
          VetClient(rancherId: 8, rancherName: 'Beto', status: 'Pending'),
        ],
      ),
    );

    expect(find.text('Add a client to see their patients.'), findsOneWidget);
    expect(find.text('DeBeto'), findsNothing);
  });

  testWidgets('narrows by client and farm', (tester) async {
    await open(tester, _repos());

    // Farms are offered only once a client is chosen.
    expect(find.text('Farm'), findsNothing);
    await tester.tap(find.byType(DropdownMenu<int?>));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(MenuItemButton, 'Ana Pérez'));
    await tester.pumpAndSettle();

    expect(find.text('Farm'), findsOneWidget);
    expect(find.text('2 farms · 3 animals shown'), findsOneWidget);
    // With a client chosen the patients are not grouped under its name again.
    expect(find.text('Ana Pérez'), findsOneWidget);

    await tester.tap(find.byType(DropdownMenu<int?>).last);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(MenuItemButton, 'El Roble'));
    await tester.pumpAndSettle();

    expect(find.text('Tita'), findsOneWidget);
    expect(find.text('Luna'), findsNothing);
    expect(find.text('1 farm · 1 animal shown'), findsOneWidget);
  });

  testWidgets('searches by name, tag and breed', (tester) async {
    await open(tester, _repos());
    final search = find.widgetWithText(
      TextField,
      'Search by name, tag or breed',
    );

    await tester.enterText(search, 'holst');
    await tester.pumpAndSettle();
    expect(find.text('Luna'), findsOneWidget);
    expect(find.text('Mora'), findsNothing);

    await tester.enterText(search, 't-002');
    await tester.pumpAndSettle();
    expect(find.text('Mora'), findsOneWidget);
    expect(find.text('Luna'), findsNothing);

    await tester.enterText(search, 'nadie');
    await tester.pumpAndSettle();
    expect(find.text('No patients match.'), findsOneWidget);
  });

  testWidgets('opens the clinical history of a patient', (tester) async {
    await open(tester, _repos());

    await tester.tap(find.text('View history').first);
    await tester.pumpAndSettle();

    expect(find.text('Clinical history'), findsOneWidget);
    expect(find.text('Health records'), findsOneWidget);
  });

  testWidgets('pull to refresh asks every module again, clients first', (
    tester,
  ) async {
    final repos = _repos();
    await open(tester, repos, height: 800);
    clearInteractions(repos.veterinary);
    clearInteractions(repos.livestock);

    await tester.drag(find.byType(ListView), const Offset(0, 700));
    await tester.pumpAndSettle();

    verifyInOrder([repos.veterinary.refresh, repos.livestock.refresh]);
  });
}
