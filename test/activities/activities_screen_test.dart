import 'package:anitec_flutter/activities/domain/activity.dart';
import 'package:anitec_flutter/activities/presentation/activities_screen.dart';
import 'package:anitec_flutter/core/designsystem/components.dart';
import 'package:anitec_flutter/core/network/app_error.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/fakes.dart';
import '../support/pump_app.dart';

/// Titles of the cards, top to bottom.
List<String> shownTitles(WidgetTester tester) => [
  for (final card in tester.widgetList<RecordCard>(find.byType(RecordCard)))
    card.title,
];

/// Opens the menu of the card with this title and taps [action].
Future<void> chooseAction(
  WidgetTester tester,
  String title,
  String action,
) async {
  await tester.tap(
    find.descendant(
      of: find.widgetWithText(RecordCard, title),
      matching: find.byTooltip('More actions'),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text(action).last);
  await tester.pumpAndSettle();
}

ActivityDraft lastDraft(StubRepos repos) =>
    verify(() => repos.activities.update(any(), captureAny())).captured.single
        as ActivityDraft;

void main() {
  setUpAll(() {
    registerFallbackValue(
      const ActivityDraft(
        ownerId: 0,
        veterinarianId: 0,
        title: '',
        type: '',
        date: '',
        priority: '',
        status: '',
      ),
    );
  });

  late StubRepos repos;

  setUp(() {
    repos = stubRepositories();
    when(() => repos.activities.update(any(), any()))
        .thenAnswer((_) async => activities.first);
    when(() => repos.activities.delete(any(), version: any(named: 'version')))
        .thenAnswer((_) async {});
  });

  Future<void> open(WidgetTester tester, {Locale? locale}) async {
    await pumpScreen(
      tester,
      const ActivitiesScreen(),
      repos: repos,
      locale: locale ?? const Locale('en'),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('lists upcoming first, then the rest, only the rancher\'s own', (
    tester,
  ) async {
    await open(tester);

    expect(shownTitles(tester), [
      'Foot-and-mouth vaccination',
      'Done last week',
      'Forgotten visit',
    ]);
    expect(find.text('Somebody else task'), findsNothing);
    expect(find.text('2026-10-01 · Overdue'), findsOneWidget);
    expect(find.text('New activity'), findsOneWidget);
  });

  testWidgets('refreshes the cache when it opens and on pull', (tester) async {
    await pumpScreen(
      tester,
      const ActivitiesScreen(),
      repos: repos,
      height: 1200,
    );
    await tester.pumpAndSettle();
    verify(repos.activities.refresh).called(1);

    await tester.drag(find.byType(ListView), const Offset(0, 500));
    await tester.pumpAndSettle();

    verify(repos.activities.refresh).called(1);
  });

  testWidgets('filters by open, attended and cancelled', (tester) async {
    await open(tester);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Open'));
    await tester.pumpAndSettle();
    expect(shownTitles(tester), [
      'Foot-and-mouth vaccination',
      'Forgotten visit',
    ]);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Attended'));
    await tester.pumpAndSettle();
    expect(shownTitles(tester), ['Done last week']);

    final cancelled = find.widgetWithText(ChoiceChip, 'Cancelled');
    await tester.ensureVisible(cancelled);
    await tester.tap(cancelled);
    await tester.pumpAndSettle();
    expect(find.text('No activities match the filter.'), findsOneWidget);

    final all = find.widgetWithText(ChoiceChip, 'All');
    await tester.ensureVisible(all);
    await tester.tap(all);
    await tester.pumpAndSettle();
    expect(shownTitles(tester), hasLength(3));
  });

  testWidgets('an empty cache shows the empty state', (tester) async {
    emptyCache(repos);
    await open(tester);

    expect(find.text('No activities scheduled.'), findsOneWidget);
    expect(find.byType(ChoiceChip), findsNothing);
  });

  testWidgets('a cancelled activity shows its localized status', (
    tester,
  ) async {
    when(repos.activities.watchActivities).thenAnswer(
      (_) => Stream.value([
        const Activity(
          id: 9,
          ownerId: 7,
          title: 'Called off',
          type: ActivityTypes.production,
          date: '2026-10-30',
          priority: ActivityPriorities.low,
          status: ActivityStatuses.cancelled,
        ),
      ]),
    );
    await open(tester);

    expect(find.text('Status: Cancelled', findRichText: true), findsOneWidget);
  });

  testWidgets('an activity waiting to sync is marked and has no actions', (
    tester,
  ) async {
    when(repos.activities.watchActivities).thenAnswer(
      (_) => Stream.value([
        const Activity(
          id: -1,
          ownerId: 7,
          title: 'Made offline',
          type: ActivityTypes.health,
          date: '2026-10-30',
          priority: ActivityPriorities.medium,
          status: ActivityStatuses.pending,
        ),
        activities.first,
      ]),
    );
    await open(tester);

    expect(find.text('Pending sync'), findsOneWidget);
    expect(find.byTooltip('More actions'), findsOneWidget);
  });

  testWidgets('a failed refresh keeps the activities and offers a retry', (
    tester,
  ) async {
    when(repos.activities.refresh)
        .thenAnswer((_) async => throw const AppException(NetworkError()));
    await open(tester);

    expect(find.textContaining('Could not reach the server'), findsOneWidget);
    expect(shownTitles(tester), hasLength(3));
  });

  group('attend (US-028)', () {
    testWidgets('completes the activity against its version', (tester) async {
      await open(tester);

      await chooseAction(
        tester,
        'Foot-and-mouth vaccination',
        'Mark as attended',
      );

      final draft = lastDraft(repos);
      expect(draft.status, 'Completado');
      expect(draft.date, '2026-10-25');
      expect(draft.baseVersion, 1);
      expect(draft.ownerId, 7);
      expect(find.text('Activity marked as attended'), findsOneWidget);
    });

    testWidgets('a finished activity cannot be attended or rescheduled', (
      tester,
    ) async {
      await open(tester);

      await tester.tap(
        find.descendant(
          of: find.widgetWithText(RecordCard, 'Done last week'),
          matching: find.byTooltip('More actions'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Edit'), findsOneWidget);
      expect(find.text('Delete'), findsOneWidget);
      expect(find.text('Mark as attended'), findsNothing);
      expect(find.text('Reschedule'), findsNothing);
      expect(find.text('Cancel activity'), findsNothing);
    });

    testWidgets('an offline attempt says so and changes nothing', (
      tester,
    ) async {
      when(() => repos.activities.update(any(), any()))
          .thenAnswer((_) async => throw const AppException(NetworkError()));
      await open(tester);

      await chooseAction(
        tester,
        'Foot-and-mouth vaccination',
        'Mark as attended',
      );

      expect(
        find.text(
          'Could not reach the server. Check your connection and try again.',
        ),
        findsOneWidget,
      );
      expect(find.text('Activity marked as attended'), findsNothing);
    });

    testWidgets('a 412 reports that the activity changed elsewhere', (
      tester,
    ) async {
      when(() => repos.activities.update(any(), any()))
          .thenAnswer((_) async => throw const AppException(OutOfDateError()));
      await open(tester);

      await chooseAction(
        tester,
        'Foot-and-mouth vaccination',
        'Mark as attended',
      );

      expect(
        find.text(
          'This item was changed somewhere else. Review the new version before saving.',
        ),
        findsOneWidget,
      );
    });
  });

  group('reschedule (US-028)', () {
    testWidgets('moves an open activity to a later day', (tester) async {
      await open(tester);

      await chooseAction(tester, 'Foot-and-mouth vaccination', 'Reschedule');
      await tester.tap(find.text('28').last);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      final draft = lastDraft(repos);
      expect(draft.date, '2026-10-28');
      expect(draft.status, 'Programado');
      expect(draft.baseVersion, 1);
      expect(find.text('Activity rescheduled'), findsOneWidget);
    });

    testWidgets('a day in the past is refused without calling the server', (
      tester,
    ) async {
      await open(tester);

      await chooseAction(tester, 'Foot-and-mouth vaccination', 'Reschedule');
      await tester.tap(find.text('20').last);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      expect(find.text('The date cannot be in the past.'), findsOneWidget);
      verifyNever(() => repos.activities.update(any(), any()));
    });

    testWidgets('today is allowed', (tester) async {
      await open(tester);

      await chooseAction(tester, 'Foot-and-mouth vaccination', 'Reschedule');
      await tester.tap(find.text('23').last);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      expect(lastDraft(repos).date, '2026-10-23');
    });

    testWidgets('choosing the same day changes nothing', (tester) async {
      await open(tester);

      await chooseAction(tester, 'Foot-and-mouth vaccination', 'Reschedule');
      await tester.tap(find.text('25').last);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      verifyNever(() => repos.activities.update(any(), any()));
    });
  });

  group('cancel (US-026)', () {
    testWidgets('asks first and keeps the activity if the user keeps it', (
      tester,
    ) async {
      await open(tester);

      await chooseAction(
        tester,
        'Foot-and-mouth vaccination',
        'Cancel activity',
      );
      expect(
        find.textContaining('Cancel Foot-and-mouth vaccination?'),
        findsOneWidget,
      );
      await tester.tap(find.text('Keep it'));
      await tester.pumpAndSettle();

      verifyNever(() => repos.activities.update(any(), any()));
    });

    testWidgets('cancelling sets the Spanish API status', (tester) async {
      await open(tester);

      await chooseAction(
        tester,
        'Foot-and-mouth vaccination',
        'Cancel activity',
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Cancel activity'));
      await tester.pumpAndSettle();

      expect(lastDraft(repos).status, 'Cancelado');
      expect(find.text('Activity cancelled'), findsOneWidget);
    });
  });

  group('delete (US-026)', () {
    testWidgets('confirms, then deletes against the version', (tester) async {
      await open(tester);

      await chooseAction(tester, 'Forgotten visit', 'Delete');
      expect(
        find.text(
          'Delete the activity "Forgotten visit"? This cannot be undone.',
        ),
        findsOneWidget,
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
      await tester.pumpAndSettle();

      verify(() => repos.activities.delete(3, version: 1)).called(1);
      expect(find.text('Activity deleted'), findsOneWidget);
    });

    testWidgets('cancelling the dialog keeps the activity', (tester) async {
      await open(tester);

      await chooseAction(tester, 'Forgotten visit', 'Delete');
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      verifyNever(
        () => repos.activities.delete(any(), version: any(named: 'version')),
      );
    });
  });

  testWidgets('renders in Spanish', (tester) async {
    await open(tester, locale: const Locale('es'));

    expect(find.text('Nueva actividad'), findsOneWidget);
    expect(find.widgetWithText(ChoiceChip, 'Atendidas'), findsOneWidget);
    expect(find.text('2026-10-01 · Vencida'), findsOneWidget);
  });
}
