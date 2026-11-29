import 'package:anitec_flutter/core/designsystem/components.dart';
import 'package:anitec_flutter/core/network/app_error.dart';
import 'package:anitec_flutter/sanitary/domain/health_event.dart';
import 'package:anitec_flutter/sanitary/presentation/health_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/fakes.dart';
import '../support/pump_app.dart';

Finder card(String animal) =>
    find.widgetWithText(RecordCard, animal, skipOffstage: false);

void main() {
  testWidgets('lists the records of the animals the rancher can see', (
    tester,
  ) async {
    await pumpScreen(tester, const HealthScreen(), repos: stubRepositories());
    await tester.pumpAndSettle();

    expect(card('Luna'), findsOneWidget);
    expect(card('Tita'), findsOneWidget);
    expect(find.text('Of a foreign animal'), findsNothing);
    expect(find.text('Follow-up'), findsOneWidget);
    expect(find.text('Closed'), findsOneWidget);
    expect(find.text('Type: Incident', findRichText: true), findsOneWidget);
    expect(find.text('New record'), findsOneWidget);
  });

  testWidgets('refreshes the cache when it opens and on pull', (tester) async {
    final repos = stubRepositories();
    await pumpScreen(tester, const HealthScreen(), repos: repos, height: 1200);
    await tester.pumpAndSettle();
    verify(repos.sanitary.refresh).called(1);

    await tester.drag(find.byType(ListView), const Offset(0, 500));
    await tester.pumpAndSettle();

    verify(repos.sanitary.refresh).called(1);
  });

  testWidgets('filters by type and by animal', (tester) async {
    await pumpScreen(tester, const HealthScreen(), repos: stubRepositories());
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ChoiceChip, 'Vaccine'));
    await tester.pumpAndSettle();
    expect(card('Tita'), findsOneWidget);
    expect(card('Luna'), findsNothing);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Incident'));
    await tester.pumpAndSettle();
    expect(card('Luna'), findsOneWidget);
    expect(card('Tita'), findsNothing);

    await tester.tap(find.widgetWithText(ChoiceChip, 'All'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButtonFormField<int?>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tita').last);
    await tester.pumpAndSettle();
    expect(card('Tita'), findsOneWidget);
    expect(card('Luna'), findsNothing);
  });

  testWidgets('a filter without matches says so', (tester) async {
    await pumpScreen(tester, const HealthScreen(), repos: stubRepositories());
    await tester.pumpAndSettle();

    final treatment = find.widgetWithText(ChoiceChip, 'Treatment');
    await tester.ensureVisible(treatment);
    await tester.tap(treatment);
    await tester.pumpAndSettle();

    expect(find.text('No records match the filters.'), findsOneWidget);
  });

  testWidgets('an empty cache shows the empty state', (tester) async {
    final repos = stubRepositories();
    emptyCache(repos);
    await pumpScreen(tester, const HealthScreen(), repos: repos);
    await tester.pumpAndSettle();

    expect(find.text('No health records yet.'), findsOneWidget);
    expect(find.byType(ChoiceChip), findsNothing);
  });

  testWidgets('a record waiting to sync is marked and has no actions', (
    tester,
  ) async {
    final repos = stubRepositories();
    when(repos.sanitary.watchEvents).thenAnswer(
      (_) => Stream.value([
        const HealthEvent(
          id: -1,
          animalId: 1,
          type: HealthTypes.checkup,
          date: '2026-10-22',
          description: 'Made offline',
        ),
        events.first,
      ]),
    );
    await pumpScreen(tester, const HealthScreen(), repos: repos);
    await tester.pumpAndSettle();

    expect(find.text('Pending sync'), findsOneWidget);
    // Only the synced record has the actions menu.
    expect(find.byTooltip('More actions'), findsOneWidget);
  });

  testWidgets('a failed refresh keeps the records and offers a retry', (
    tester,
  ) async {
    final repos = stubRepositories();
    when(repos.sanitary.refresh)
        .thenAnswer((_) async => throw const AppException(NetworkError()));
    await pumpScreen(tester, const HealthScreen(), repos: repos);
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Could not reach the server. Check your connection and try again.',
      ),
      findsOneWidget,
    );
    expect(card('Luna'), findsOneWidget);

    when(repos.sanitary.refresh).thenAnswer((_) async {});
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Could not reach'), findsNothing);
  });

  group('delete', () {
    testWidgets('asks first, then deletes against the record version', (
      tester,
    ) async {
      final repos = stubRepositories();
      when(() => repos.sanitary.delete(1, version: 1)).thenAnswer((_) async {});
      await pumpScreen(tester, const HealthScreen(), repos: repos);
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('More actions').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(
        find.text('Delete this health record? This cannot be undone.'),
        findsOneWidget,
      );
      verifyNever(
        () => repos.sanitary.delete(any(), version: any(named: 'version')),
      );

      await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
      await tester.pumpAndSettle();

      verify(() => repos.sanitary.delete(1, version: 1)).called(1);
      expect(find.text('Record deleted'), findsOneWidget);
    });

    testWidgets('cancelling keeps the record', (tester) async {
      final repos = stubRepositories();
      await pumpScreen(tester, const HealthScreen(), repos: repos);
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('More actions').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      verifyNever(
        () => repos.sanitary.delete(any(), version: any(named: 'version')),
      );
    });

    testWidgets('a refused delete shows the localized reason', (tester) async {
      final repos = stubRepositories();
      when(() => repos.sanitary.delete(any(), version: any(named: 'version')))
          .thenAnswer((_) async => throw const AppException(OutOfDateError()));
      await pumpScreen(tester, const HealthScreen(), repos: repos);
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('More actions').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
      await tester.pumpAndSettle();

      expect(
        find.text(
          'This item was changed somewhere else. Review the new version before saving.',
        ),
        findsOneWidget,
      );
    });
  });

  testWidgets('renders in Spanish with the API values localized', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      const HealthScreen(),
      repos: stubRepositories(),
      locale: const Locale('es'),
    );
    await tester.pumpAndSettle();

    expect(find.text('Nuevo registro'), findsOneWidget);
    expect(find.widgetWithText(ChoiceChip, 'Vacuna'), findsOneWidget);
    expect(find.text('Tipo: Incidencia', findRichText: true), findsOneWidget);
    expect(find.text('Seguimiento'), findsOneWidget);
    expect(find.text('Cerrado'), findsOneWidget);
  });
}
