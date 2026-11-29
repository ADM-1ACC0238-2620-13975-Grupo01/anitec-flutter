import 'package:anitec_flutter/activities/activities_routes.dart';
import 'package:anitec_flutter/activities/domain/activity.dart';
import 'package:anitec_flutter/activities/presentation/activity_form_screen.dart';
import 'package:anitec_flutter/core/designsystem/theme.dart';
import 'package:anitec_flutter/core/network/app_error.dart';
import 'package:anitec_flutter/core/outbox/offline_create.dart';
import 'package:anitec_flutter/core/session/session_controller.dart';
import 'package:anitec_flutter/core/session/user_session.dart';
import 'package:anitec_flutter/l10n/app_localizations.dart';
import 'package:anitec_flutter/veterinary/domain/vet_client.dart';
import 'package:anitec_flutter/veterinary/veterinary_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/fakes.dart';
import '../support/pump_app.dart';

Finder field(String label) => find.widgetWithText(TextFormField, label);

/// The form of [activityId] for [session], over the stubbed repositories.
Future<void> pumpForm(
  WidgetTester tester,
  StubRepos repos, {
  int? activityId,
  UserSession session = rancherSession,
}) async {
  useTallScreen(tester);
  final overrides = await baseOverrides(repos: repos);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        ...overrides,
        veterinaryRepositoryProvider.overrideWithValue(repos.veterinary),
        sessionControllerProvider.overrideWith(
          () => SignedInSessionController(session),
        ),
      ],
      child: MaterialApp(
        theme: buildAniTecTheme(),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: ActivityFormScreen(activityId: activityId),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Activity createdActivity() => const Activity(
  id: 60,
  ownerId: 7,
  title: 'Saved',
  type: ActivityTypes.health,
  date: '2026-10-23',
  priority: ActivityPriorities.medium,
  status: ActivityStatuses.pending,
);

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
    when(() => repos.activities.create(any()))
        .thenAnswer((_) async => Created(createdActivity()));
    when(() => repos.activities.update(any(), any()))
        .thenAnswer((_) async => createdActivity());
  });

  ActivityDraft createdDraft() =>
      verify(() => repos.activities.create(captureAny())).captured.single
          as ActivityDraft;

  test('builds the form location', () {
    expect(activityFormLocation(), '/activity-form');
    expect(activityFormLocation(activityId: 5), '/activity-form?activityId=5');
  });

  group('new activity', () {
    testWidgets('starts with today, health, medium priority and pending', (
      tester,
    ) async {
      await pumpForm(tester, repos);

      expect(find.text('New activity'), findsOneWidget);
      expect(find.text('2026-10-23'), findsOneWidget);
      expect(find.text('Health'), findsOneWidget);
      expect(find.text('Medium'), findsOneWidget);
      expect(find.text('Pending'), findsOneWidget);
      // A rancher is not asked for a client.
      expect(find.text('Client'), findsNothing);
    });

    testWidgets('does not save without a title', (tester) async {
      await pumpForm(tester, repos);

      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(find.text('This field is required'), findsOneWidget);
      verifyNever(() => repos.activities.create(any()));
    });

    testWidgets('saves every field for the rancher, with the API values', (
      tester,
    ) async {
      await pumpForm(tester, repos);

      await tester.enterText(field('Title'), '  Deworming ');
      await tester.tap(find.text('Health'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Production').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Medium'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('High').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      final draft = createdDraft();
      expect(draft.title, 'Deworming');
      expect(draft.type, 'Productivo');
      expect(draft.priority, 'Alta');
      expect(draft.status, 'Pendiente');
      expect(draft.date, '2026-10-23');
      expect(draft.ownerId, 7);
      expect(draft.veterinarianId, isNull);
      expect(draft.baseVersion, isNull);
      expect(find.text('Activity saved'), findsOneWidget);
    });

    testWidgets('a day in the past is refused for an open activity', (
      tester,
    ) async {
      await pumpForm(tester, repos);
      await tester.enterText(field('Title'), 'Deworming');

      await tester.tap(find.byTooltip('Choose date'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('20').last);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(find.text('The date cannot be in the past.'), findsOneWidget);
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      verifyNever(() => repos.activities.create(any()));
    });

    testWidgets('saved offline, it says it will sync later', (tester) async {
      when(() => repos.activities.create(any()))
          .thenAnswer((_) async => const Queued<Activity>(-1));
      await pumpForm(tester, repos);
      await tester.enterText(field('Title'), 'Deworming');

      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Saved on this device. It will sync when you are back online.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('a refused save keeps the form with a localized message', (
      tester,
    ) async {
      when(() => repos.activities.create(any()))
          .thenAnswer((_) async => throw const AppException(ValidationError()));
      await pumpForm(tester, repos);
      await tester.enterText(field('Title'), 'Deworming');

      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(find.text('The activity could not be saved.'), findsOneWidget);
      expect(find.text('Deworming'), findsOneWidget);
    });
  });

  group('edit', () {
    testWidgets(
      'an overdue activity keeps its past date and saves with its version',
      (tester) async {
        await pumpForm(tester, repos, activityId: 3);

        expect(find.text('Edit activity'), findsOneWidget);
        expect(find.text('Forgotten visit'), findsOneWidget);
        expect(find.text('2026-10-01'), findsOneWidget);

        await tester.enterText(field('Title'), 'Forgotten visit, again');
        await tester.tap(find.text('Save'));
        await tester.pumpAndSettle();

        final call = verify(
          () => repos.activities.update(captureAny(), captureAny()),
        ).captured;
        expect(call.first, 3);
        final draft = call.last as ActivityDraft;
        expect(draft.title, 'Forgotten visit, again');
        expect(draft.date, '2026-10-01');
        expect(draft.type, 'Visita veterinaria');
        expect(draft.priority, 'Media');
        expect(draft.status, 'Pendiente');
        expect(draft.ownerId, 7);
        expect(draft.baseVersion, 1);
        verifyNever(() => repos.activities.create(any()));
      },
    );

    testWidgets('moving an open activity to another past day is refused', (
      tester,
    ) async {
      await pumpForm(tester, repos, activityId: 3);

      await tester.tap(find.byTooltip('Choose date'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('5').last);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      expect(find.text('The date cannot be in the past.'), findsOneWidget);
    });

    testWidgets('a finished activity may keep any date', (tester) async {
      await pumpForm(tester, repos, activityId: 3);

      await tester.tap(find.byTooltip('Choose date'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('5').last);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Pending'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Completed').last);
      await tester.pumpAndSettle();

      expect(find.text('The date cannot be in the past.'), findsNothing);
    });

    testWidgets('offline, the edit explains that it needs a connection', (
      tester,
    ) async {
      when(() => repos.activities.update(any(), any()))
          .thenAnswer((_) async => throw const AppException(NetworkError()));
      await pumpForm(tester, repos, activityId: 3);

      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Could not reach the server. Check your connection and try again.',
        ),
        findsOneWidget,
      );
    });

    group('an activity changed elsewhere (412, US-032)', () {
      const conflict = AppException(
        OutOfDateError(
          currentVersion: 6,
          differences: [FieldDifference('date', '2026-10-01', '2026-11-01')],
        ),
      );

      testWidgets('keep mine sends the edit again against the new version', (
        tester,
      ) async {
        var calls = 0;
        when(() => repos.activities.update(any(), any())).thenAnswer((_) async {
          if (calls++ == 0) throw conflict;
          return createdActivity();
        });
        await pumpForm(tester, repos, activityId: 3);

        await tester.tap(find.text('Save'));
        await tester.pumpAndSettle();
        expect(find.text('This item changed somewhere else'), findsOneWidget);
        expect(find.text('Server: 2026-11-01'), findsOneWidget);
        await tester.tap(find.text('Keep mine'));
        await tester.pumpAndSettle();

        final drafts = verify(
          () => repos.activities.update(any(), captureAny()),
        ).captured.cast<ActivityDraft>();
        expect(drafts.map((d) => d.baseVersion), [1, 6]);
        expect(find.text('Activity saved'), findsOneWidget);
      });

      testWidgets('use the server version closes without saving again', (
        tester,
      ) async {
        when(() => repos.activities.update(any(), any()))
            .thenAnswer((_) async => throw conflict);
        await pumpForm(tester, repos, activityId: 3);

        await tester.tap(find.text('Save'));
        await tester.pumpAndSettle();
        await tester.tap(find.text("Use the server's version"));
        await tester.pumpAndSettle();

        verify(() => repos.activities.update(any(), any())).called(1);
        expect(find.text('Activity saved'), findsNothing);
      });
    });
  });

  group('veterinarian', () {
    setUp(() {
      when(repos.veterinary.watchClients).thenAnswer(
        (_) => Stream.value(const [
          VetClient(
            rancherId: 7,
            rancherName: 'Ana Pérez',
            status: ClientStatuses.accepted,
          ),
          VetClient(
            rancherId: 8,
            rancherName: 'Pending Pete',
            status: ClientStatuses.pending,
          ),
          VetClient(
            rancherId: 10,
            rancherName: 'Beto Rojas',
            status: ClientStatuses.accepted,
          ),
        ]),
      );
    });

    testWidgets('picks one of the accepted clients and signs the activity', (
      tester,
    ) async {
      await pumpForm(tester, repos, session: veterinarianSession);
      await tester.enterText(field('Title'), 'Visit');

      // The first accepted client is offered; a pending request is not.
      expect(find.text('Ana Pérez'), findsOneWidget);
      await tester.tap(find.text('Ana Pérez'));
      await tester.pumpAndSettle();
      expect(find.text('Pending Pete'), findsNothing);
      await tester.tap(find.text('Beto Rojas').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      final draft = createdDraft();
      expect(draft.ownerId, 10);
      expect(draft.veterinarianId, 9);
    });

    testWidgets('without clients there is nobody to schedule it for', (
      tester,
    ) async {
      when(repos.veterinary.watchClients)
          .thenAnswer((_) => Stream.value(const []));
      await pumpForm(tester, repos, session: veterinarianSession);
      await tester.enterText(field('Title'), 'Visit');

      expect(
        find.textContaining('You have no active clients yet'),
        findsOneWidget,
      );
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(find.text('This field is required'), findsOneWidget);
      verifyNever(() => repos.activities.create(any()));
    });

    testWidgets('editing keeps who the activity belongs to', (tester) async {
      when(repos.activities.watchActivities).thenAnswer(
        (_) => Stream.value(const [
          Activity(
            id: 5,
            ownerId: 10,
            veterinarianId: 9,
            title: 'Their visit',
            type: ActivityTypes.vetVisit,
            date: '2026-10-30',
            priority: ActivityPriorities.high,
            status: ActivityStatuses.scheduled,
            version: 3,
          ),
        ]),
      );
      await pumpForm(
        tester,
        repos,
        activityId: 5,
        session: veterinarianSession,
      );

      // The client cannot be changed on an existing activity.
      expect(find.text('Client'), findsNothing);
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      final draft =
          verify(() => repos.activities.update(5, captureAny())).captured.single
              as ActivityDraft;
      expect(draft.ownerId, 10);
      expect(draft.veterinarianId, 9);
      expect(draft.baseVersion, 3);
    });
  });

  testWidgets('the Activities tab opens the form and comes back to the list', (
    tester,
  ) async {
    await pumpApp(
      tester,
      repos: repos,
      auth: MockAuthRepository(),
      store: InMemorySessionStore(rancherSession),
    );
    await openTab(tester, 'Activities');

    await tester.tap(find.text('New activity'));
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsNothing);
    await tester.enterText(field('Title'), 'Deworming');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    verify(() => repos.activities.create(any())).called(1);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Activity saved'), findsOneWidget);
  });
}
