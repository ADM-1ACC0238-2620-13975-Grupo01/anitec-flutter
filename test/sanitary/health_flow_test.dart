import 'package:anitec_flutter/core/outbox/offline_create.dart';
import 'package:anitec_flutter/sanitary/domain/health_event.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/fakes.dart';
import '../support/pump_app.dart';

void main() {
  setUpAll(() {
    registerFallbackValue(
      const HealthEventDraft(
        animalId: 0,
        type: '',
        date: '',
        description: '',
        veterinarian: '',
      ),
    );
  });

  testWidgets('add a record from the Health tab and come back to the list', (
    tester,
  ) async {
    final repos = stubRepositories();
    when(() => repos.sanitary.create(any())).thenAnswer(
      (_) async => const Created(
        HealthEvent(
          id: 50,
          animalId: 1,
          type: HealthTypes.incident,
          date: '2026-10-23',
          description: 'Cojera',
        ),
      ),
    );
    await pumpApp(
      tester,
      repos: repos,
      auth: MockAuthRepository(),
      store: InMemorySessionStore(rancherSession),
    );
    await openTab(tester, 'Health');

    await tester.tap(find.text('New record'));
    await tester.pumpAndSettle();
    expect(find.text('New health record'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Veterinarian'),
      'Dr. Mora',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Description'),
      'Cojera',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    verify(() => repos.sanitary.create(any())).called(1);
    expect(find.text('New health record'), findsNothing);
    expect(find.text('Record saved'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('edit opens from the menu of a record', (tester) async {
    await pumpApp(
      tester,
      repos: stubRepositories(),
      auth: MockAuthRepository(),
      store: InMemorySessionStore(rancherSession),
    );
    await openTab(tester, 'Health');

    await tester.tap(find.byTooltip('More actions').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();

    expect(find.text('Edit health record'), findsOneWidget);
    expect(find.text('Mastitis'), findsOneWidget);
  });
}
