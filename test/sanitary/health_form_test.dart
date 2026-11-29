import 'package:anitec_flutter/activities/domain/activity.dart';
import 'package:anitec_flutter/core/network/app_error.dart';
import 'package:anitec_flutter/core/outbox/offline_create.dart';
import 'package:anitec_flutter/core/session/session_controller.dart';
import 'package:anitec_flutter/sanitary/domain/health_event.dart';
import 'package:anitec_flutter/sanitary/presentation/health_form_controller.dart';
import 'package:anitec_flutter/sanitary/presentation/health_form_screen.dart';
import 'package:anitec_flutter/sanitary/presentation/health_list_controller.dart';
import 'package:anitec_flutter/sanitary/sanitary_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/fakes.dart';
import '../support/pump_app.dart';

const _saved = HealthEvent(
  id: 50,
  animalId: 1,
  type: HealthTypes.incident,
  date: '2026-10-23',
  description: 'Cojera',
  veterinarian: 'Dr. Mora',
);

Finder field(String label) => find.widgetWithText(TextFormField, label);

/// The draft that the repository received in its only call to [create] or [update].
HealthEventDraft sentDraft(Invocation invocation) =>
    invocation.positionalArguments.last as HealthEventDraft;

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

  group('location', () {
    test('builds the form location with its query', () {
      expect(healthFormLocation(), '/health-form');
      expect(healthFormLocation(animalId: 4), '/health-form?animalId=4');
      expect(healthFormLocation(eventId: 9), '/health-form?eventId=9');
    });
  });

  group('new record', () {
    testWidgets('starts with the first animal, today and the incident type', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        const HealthFormScreen(),
        repos: stubRepositories(),
      );
      await tester.pumpAndSettle();

      expect(find.text('New health record'), findsOneWidget);
      expect(find.text('Luna'), findsOneWidget);
      expect(find.text('Incident'), findsOneWidget);
      expect(find.text('2026-10-23'), findsOneWidget);
    });

    testWidgets('opens for the animal it was linked from', (tester) async {
      await pumpScreen(
        tester,
        const HealthFormScreen(animalId: 3),
        repos: stubRepositories(),
      );
      await tester.pumpAndSettle();

      expect(find.text('Tita'), findsOneWidget);
    });

    testWidgets('does not save without the required fields', (tester) async {
      final repos = stubRepositories();
      await pumpScreen(tester, const HealthFormScreen(), repos: repos);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(find.text('This field is required'), findsNWidgets(2));
      verifyNever(() => repos.sanitary.create(any()));
    });

    testWidgets('saves every field with the Spanish API type', (tester) async {
      final repos = stubRepositories();
      when(() => repos.sanitary.create(any()))
          .thenAnswer((_) async => const Created(_saved));
      await pumpScreen(tester, const HealthFormScreen(), repos: repos);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Incident'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Vaccine').last);
      await tester.pumpAndSettle();
      await tester.enterText(field('Veterinarian'), '  Dr. Mora ');
      await tester.enterText(field('Description'), 'Aftosa  ');
      await tester.enterText(field('Treatment'), 'Dose 1');
      await tester.ensureVisible(find.text('Save'));
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      final draft =
          verify(() => repos.sanitary.create(captureAny())).captured.single
              as HealthEventDraft;
      expect(draft.animalId, 1);
      expect(draft.type, 'Vacuna');
      expect(draft.veterinarian, 'Dr. Mora');
      expect(draft.description, 'Aftosa');
      expect(draft.treatment, 'Dose 1');
      expect(draft.diagnosis, '');
      expect(draft.nextDueDate, isNull);
      expect(draft.baseVersion, isNull);
      expect(find.text('Record saved'), findsOneWidget);
    });

    testWidgets('a record saved offline says it will sync later', (
      tester,
    ) async {
      final repos = stubRepositories();
      when(() => repos.sanitary.create(any()))
          .thenAnswer((_) async => const Queued<HealthEvent>(-1));
      await pumpScreen(tester, const HealthFormScreen(), repos: repos);
      await tester.pumpAndSettle();

      await tester.enterText(field('Veterinarian'), 'Dr. Mora');
      await tester.enterText(field('Description'), 'Cojera');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Saved on this device. It will sync when you are back online.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('the next check must be after the record (US-019)', (
      tester,
    ) async {
      final repos = stubRepositories();
      when(() => repos.sanitary.create(any()))
          .thenAnswer((_) async => const Created(_saved));
      await pumpScreen(tester, const HealthFormScreen(), repos: repos);
      await tester.pumpAndSettle();
      await tester.enterText(field('Veterinarian'), 'Dr. Mora');
      await tester.enterText(field('Description'), 'Cojera');

      // The same day as the record is refused.
      await tester.tap(find.byTooltip('Choose date').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('23').last);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(
        find.text('The next check must be a day after the date of the record.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      verifyNever(() => repos.sanitary.create(any()));

      // The day after is accepted and sent.
      await tester.tap(find.byTooltip('Choose date').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('24').last);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      final draft =
          verify(() => repos.sanitary.create(captureAny())).captured.single
              as HealthEventDraft;
      expect(draft.nextDueDate, '2026-10-24');
    });

    testWidgets('a refused save shows a localized message and keeps the form', (
      tester,
    ) async {
      final repos = stubRepositories();
      when(() => repos.sanitary.create(any()))
          .thenAnswer((_) async => throw const AppException(ValidationError()));
      await pumpScreen(tester, const HealthFormScreen(), repos: repos);
      await tester.pumpAndSettle();
      await tester.enterText(field('Veterinarian'), 'Dr. Mora');
      await tester.enterText(field('Description'), 'Cojera');

      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(find.text('The record could not be saved.'), findsOneWidget);
      expect(find.text('Dr. Mora'), findsOneWidget);
    });
  });

  group('edit', () {
    testWidgets('loads the cached record and saves against its version', (
      tester,
    ) async {
      final repos = stubRepositories();
      when(() => repos.sanitary.update(any(), any()))
          .thenAnswer((_) async => events.first);
      await pumpScreen(
        tester,
        const HealthFormScreen(eventId: 1),
        repos: repos,
      );
      await tester.pumpAndSettle();

      expect(find.text('Edit health record'), findsOneWidget);
      expect(find.text('Mastitis'), findsOneWidget);
      expect(find.text('2026-10-30'), findsOneWidget);

      await tester.enterText(field('Veterinarian'), 'Dr. Mora');
      await tester.enterText(field('Description'), 'Mastitis severa');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      final call = verify(
        () => repos.sanitary.update(captureAny(), captureAny()),
      ).captured;
      expect(call.first, 1);
      final draft = call.last as HealthEventDraft;
      expect(draft.baseVersion, 1);
      expect(draft.description, 'Mastitis severa');
      expect(draft.nextDueDate, '2026-10-30');
      verifyNever(() => repos.sanitary.create(any()));
    });

    testWidgets('offline, the edit explains that it needs a connection', (
      tester,
    ) async {
      final repos = stubRepositories();
      when(() => repos.sanitary.update(any(), any()))
          .thenAnswer((_) async => throw const AppException(NetworkError()));
      await pumpScreen(
        tester,
        const HealthFormScreen(eventId: 1),
        repos: repos,
      );
      await tester.pumpAndSettle();
      await tester.enterText(field('Veterinarian'), 'Dr. Mora');

      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Could not reach the server. Check your connection and try again.',
        ),
        findsOneWidget,
      );
    });

    group('a record changed elsewhere (412, US-032)', () {
      const conflict = AppException(
        OutOfDateError(
          currentVersion: 4,
          differences: [FieldDifference('description', 'Mine', 'Theirs')],
        ),
      );

      testWidgets('keep mine sends the edit again against the new version', (
        tester,
      ) async {
        final repos = stubRepositories();
        var calls = 0;
        when(() => repos.sanitary.update(any(), any())).thenAnswer((_) async {
          if (calls++ == 0) throw conflict;
          return events.first;
        });
        await pumpScreen(
          tester,
          const HealthFormScreen(eventId: 1),
          repos: repos,
        );
        await tester.pumpAndSettle();
        await tester.enterText(field('Veterinarian'), 'Dr. Mora');
        await tester.enterText(field('Description'), 'Mine');

        await tester.tap(find.text('Save'));
        await tester.pumpAndSettle();
        expect(find.text('This item changed somewhere else'), findsOneWidget);
        expect(find.text('Yours: Mine'), findsOneWidget);
        expect(find.text('Server: Theirs'), findsOneWidget);

        await tester.tap(find.text('Keep mine'));
        await tester.pumpAndSettle();

        final drafts = verify(() => repos.sanitary.update(any(), captureAny()))
            .captured
            .cast<HealthEventDraft>();
        expect(drafts.map((d) => d.baseVersion), [1, 4]);
        expect(find.text('Record saved'), findsOneWidget);
      });

      testWidgets('use the server version closes without saving again', (
        tester,
      ) async {
        final repos = stubRepositories();
        when(() => repos.sanitary.update(any(), any()))
            .thenAnswer((_) async => throw conflict);
        await pumpScreen(
          tester,
          const HealthFormScreen(eventId: 1),
          repos: repos,
        );
        await tester.pumpAndSettle();
        await tester.enterText(field('Veterinarian'), 'Dr. Mora');

        await tester.tap(find.text('Save'));
        await tester.pumpAndSettle();
        await tester.tap(find.text("Use the server's version"));
        await tester.pumpAndSettle();

        verify(() => repos.sanitary.update(any(), any())).called(1);
        expect(find.text('Record saved'), findsNothing);
      });

      testWidgets('cancelling the dialog keeps the edit in the form', (
        tester,
      ) async {
        final repos = stubRepositories();
        when(() => repos.sanitary.update(any(), any()))
            .thenAnswer((_) async => throw conflict);
        await pumpScreen(
          tester,
          const HealthFormScreen(eventId: 1),
          repos: repos,
        );
        await tester.pumpAndSettle();
        await tester.enterText(field('Description'), 'Mine');
        await tester.enterText(field('Veterinarian'), 'Dr. Mora');

        await tester.tap(find.text('Save'));
        await tester.pumpAndSettle();
        await tester.tap(
          find.descendant(
            of: find.byType(AlertDialog),
            matching: find.text('Cancel'),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Mine'), findsOneWidget);
        expect(find.byType(AlertDialog), findsNothing);
      });
    });
  });

  group('follow-up activity of a veterinarian (US-019)', () {
    late StubRepos repos;
    late ProviderContainer container;

    Future<ProviderContainer> open({
      required SignedInSessionController session,
    }) async {
      repos = stubRepositories();
      when(() => repos.sanitary.create(any()))
          .thenAnswer((_) async => const Created(_saved));
      when(() => repos.sanitary.update(any(), any()))
          .thenAnswer((_) async => _saved);
      when(() => repos.activities.create(any()))
          .thenAnswer((_) async => const Queued<Activity>(-1));
      final overrides = await baseOverrides(repos: repos);
      container = ProviderContainer(
        overrides: [
          ...overrides,
          sessionControllerProvider.overrideWith(() => session),
        ],
      );
      addTearDown(container.dispose);
      return container;
    }

    HealthFormController controllerFor(HealthFormArgs args) {
      final provider = healthFormControllerProvider(args);
      container.listen(provider, (_, _) {});
      container.listen(healthAnimalsProvider, (_, _) {});
      return container.read(provider.notifier);
    }

    Future<void> fill(HealthFormController form, {String? nextDue}) async {
      form.onDescriptionChange('Control');
      if (nextDue != null) form.onNextDueDateChange(nextDue);
      await Future<void>.delayed(Duration.zero);
    }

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

    test(
      'a new next check creates an activity for the owner of the animal',
      () async {
        await open(session: SignedInSessionController(veterinarianSession));
        const args = HealthFormArgs(animalId: 1);
        final form = controllerFor(args);
        await container.read(healthAnimalsProvider.future);
        // The veterinarian's own name is filled in.
        expect(
          container.read(healthFormControllerProvider(args)).veterinarian,
          'Vera Vet',
        );
        await fill(form, nextDue: '2026-11-20');

        await form.save((animal) => 'Follow-up check: $animal');

        final draft =
            verify(() => repos.activities.create(captureAny())).captured.single
                as ActivityDraft;
        expect(draft.ownerId, 7);
        expect(draft.veterinarianId, 9);
        expect(draft.title, 'Follow-up check: Luna');
        expect(draft.type, 'Visita veterinaria');
        expect(draft.date, '2026-11-20');
        expect(draft.priority, 'Media');
        expect(draft.status, 'Programado');
      },
    );

    test('no next check, no activity', () async {
      await open(session: SignedInSessionController(veterinarianSession));
      final form = controllerFor(const HealthFormArgs(animalId: 1));
      await container.read(healthAnimalsProvider.future);
      await fill(form);

      await form.save((animal) => animal);

      verifyNever(() => repos.activities.create(any()));
    });

    test('a rancher does not create an activity', () async {
      await open(session: SignedInSessionController(rancherSession));
      final form = controllerFor(const HealthFormArgs(animalId: 1));
      await container.read(healthAnimalsProvider.future);
      form.onVeterinarianChange('Dr. Mora');
      await fill(form, nextDue: '2026-11-20');

      await form.save((animal) => animal);

      verifyNever(() => repos.activities.create(any()));
    });

    test('editing without changing the next check creates nothing', () async {
      await open(session: SignedInSessionController(veterinarianSession));
      final form = controllerFor(const HealthFormArgs(eventId: 1));
      await container.read(healthAnimalsProvider.future);
      await Future<void>.delayed(Duration.zero);
      form.onVeterinarianChange('Vera Vet');
      form.onDescriptionChange('Mastitis, reviewed');

      await form.save((animal) => animal);

      verify(() => repos.sanitary.update(any(), any())).called(1);
      verifyNever(() => repos.activities.create(any()));
    });

    test('a failing activity does not undo the saved record', () async {
      await open(session: SignedInSessionController(veterinarianSession));
      when(() => repos.activities.create(any()))
          .thenAnswer((_) async => throw const AppException(ServerError(500)));
      const args = HealthFormArgs(animalId: 1);
      final form = controllerFor(args);
      await container.read(healthAnimalsProvider.future);
      await fill(form, nextDue: '2026-11-20');

      await form.save((animal) => animal);

      final state = container.read(healthFormControllerProvider(args));
      expect(state.closed, isTrue);
      expect(state.error, isNull);
    });
  });
}
