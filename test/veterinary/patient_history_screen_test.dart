import 'package:anitec_flutter/activities/presentation/activity_card.dart';
import 'package:anitec_flutter/veterinary/veterinary_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/fakes.dart';
import 'pump_helpers.dart';
import 'vet_fixtures.dart';

/// The forms of the sanitary module are not built yet: a stub shows where the buttons lead.
final _routes = <RouteBase>[
  ...veterinaryRoutes,
  GoRoute(
    path: '/health-form',
    builder: (context, state) =>
        Scaffold(body: Text('health form ${state.uri}')),
  ),
  GoRoute(
    path: '/activity-form',
    builder: (context, state) =>
        Scaffold(body: Text('activity form ${state.uri}')),
  ),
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
    String location, {
    Locale locale = const Locale('en'),
  }) => pumpRouted(
    tester,
    repos: _repos(),
    initialLocation: location,
    routes: _routes,
    locale: locale,
  );

  test('the scanner opens the history with this location', () {
    expect(patientHistoryLocation(12), '/patient-history/12');
  });

  testWidgets('shows the animal, its records and the activities of its owner', (
    tester,
  ) async {
    await open(tester, patientHistoryLocation(1));

    expect(find.text('Clinical history'), findsOneWidget);
    // Header.
    expect(find.text('Luna'), findsWidgets);
    expect(find.text('T-001'), findsOneWidget);
    expect(find.text('Bovino · Holstein · Los Pinos'), findsOneWidget);
    expect(find.text('Ana Pérez'), findsOneWidget);
    expect(find.text('Under observation'), findsOneWidget);
    // Health records of this animal only.
    expect(find.text('Health records'), findsOneWidget);
    expect(find.text('Type: Incident', findRichText: true), findsOneWidget);
    expect(find.text('Type: Vaccine', findRichText: true), findsNothing);
    // Activities about the owner, each with a localized priority and the overdue mark.
    expect(find.text('Client activities'), findsOneWidget);
    expect(find.text('Vacunar'), findsOneWidget);
    expect(find.text('Hecha'), findsOneWidget);
    expect(find.text('Pasada'), findsOneWidget);
    expect(find.textContaining('Overdue'), findsOneWidget);
    expect(find.text('De Dora'), findsNothing);
  });

  testWidgets('renders in Spanish', (tester) async {
    await open(tester, patientHistoryLocation(1), locale: spanish);

    expect(find.text('Historial clínico'), findsOneWidget);
    expect(find.text('Registros sanitarios'), findsOneWidget);
    expect(find.text('Actividades del cliente'), findsOneWidget);
    expect(find.text('Nuevo registro'), findsOneWidget);
    expect(find.text('Nueva actividad'), findsOneWidget);
    expect(find.text('En observación'), findsOneWidget);
  });

  testWidgets(
    'says so when the animal has no records or the owner no activities',
    (tester) async {
      // DeDora: a farm that only names the veterinarian, with an animal that has no records.
      await open(tester, patientHistoryLocation(6));

      expect(find.text('DeDora'), findsWidgets);
      expect(find.text('This animal has no health records yet.'), findsNothing);
      expect(find.text('Type: Check-up', findRichText: true), findsOneWidget);
      expect(find.byType(ActivityCard), findsOneWidget);
    },
  );

  testWidgets('an animal without records says so', (tester) async {
    await open(tester, patientHistoryLocation(5));

    expect(find.text('This animal has no health records yet.'), findsOneWidget);
    expect(
      find.text('No activities scheduled for this client.'),
      findsOneWidget,
    );
  });

  testWidgets('"New record" opens the health form of this animal', (
    tester,
  ) async {
    await open(tester, patientHistoryLocation(1));

    await tester.tap(find.text('New record'));
    await tester.pumpAndSettle();

    expect(find.text('health form /health-form?animalId=1'), findsOneWidget);
  });

  testWidgets('"New activity" opens the activity form', (tester) async {
    await open(tester, patientHistoryLocation(1));

    await tester.tap(find.text('New activity'));
    await tester.pumpAndSettle();

    expect(find.text('activity form /activity-form'), findsOneWidget);
  });

  testWidgets('an animal that is not in the cache is not available', (
    tester,
  ) async {
    await open(tester, patientHistoryLocation(999));

    expect(find.text('This animal is not available.'), findsOneWidget);
    expect(find.text('New record'), findsNothing);
  });

  testWidgets('a path without a number is not available either', (
    tester,
  ) async {
    await open(tester, '/patient-history/abc');

    expect(find.text('This animal is not available.'), findsOneWidget);
  });
}
