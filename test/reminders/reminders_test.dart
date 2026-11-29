import 'dart:async';

import 'package:anitec_flutter/activities/domain/activity.dart';
import 'package:anitec_flutter/app/router.dart';
import 'package:anitec_flutter/core/designsystem/theme.dart';
import 'package:anitec_flutter/core/i18n/locale_controller.dart';
import 'package:anitec_flutter/core/session/session_controller.dart';
import 'package:anitec_flutter/l10n/app_localizations.dart';
import 'package:anitec_flutter/reminders/domain/reminder.dart';
import 'package:anitec_flutter/reminders/presentation/reminder_settings_tile.dart';
import 'package:anitec_flutter/reminders/reminders_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../support/fakes.dart';
import '../support/pump_app.dart';

class FakeReminders implements ReminderScheduler, NotificationAccess {
  final List<List<ReminderNotification>> calls = [];
  ReminderChannelText? channel;
  bool allowed = true;
  bool grantsOnRequest = false;
  int requests = 0;
  int settingsOpened = 0;

  List<ReminderNotification> get last => calls.last;

  @override
  Future<void> reconcile(
    List<ReminderNotification> reminders,
    ReminderChannelText channel,
  ) async {
    calls.add(reminders);
    this.channel = channel;
  }

  @override
  Future<void> cancelAll() async => calls.add(const []);

  @override
  Future<bool> isAllowed() async => allowed;

  @override
  Future<bool> request() async {
    requests++;
    allowed = grantsOnRequest;
    return allowed;
  }

  @override
  Future<void> openSettings() async => settingsOpened++;
}

Activity act(
  int id,
  String date, {
  String status = ActivityStatuses.scheduled,
  String title = 'Task',
}) => Activity(
  id: id,
  ownerId: 7,
  title: title,
  type: ActivityTypes.health,
  date: date,
  priority: ActivityPriorities.high,
  status: status,
);

void main() {
  final now = DateTime(2026, 10, 23, 7, 0);

  group('ReminderPlanner (TS-009)', () {
    test('one reminder at 08:00 of the day of each open activity', () {
      final plan = ReminderPlanner.plan([
        act(2, '2026-10-30'),
        act(1, '2026-10-23'),
      ], now);

      expect(plan, [
        Reminder(1, DateTime(2026, 10, 23, 8)),
        Reminder(2, DateTime(2026, 10, 30, 8)),
      ]);
    });

    test('completed, cancelled and invalid-date activities get none', () {
      final plan = ReminderPlanner.plan([
        act(1, '2026-10-30', status: ActivityStatuses.completed),
        act(2, '2026-10-30', status: 'cancelado'),
        act(3, 'not a date'),
        act(4, '2026-10-30', status: ActivityStatuses.pending),
      ], now);

      expect(plan.map((r) => r.activityId), [4]);
    });

    test('a reminder time that has passed is not planned', () {
      expect(
        ReminderPlanner.plan([
          act(1, '2026-10-23'),
          act(2, '2026-10-22'),
        ], DateTime(2026, 10, 23, 8)),
        isEmpty,
      );
    });

    test('the payload gives back the activity and tells moments apart', () {
      final a = ReminderPayload.of(Reminder(5, DateTime(2026, 10, 30, 8)));
      final b = ReminderPayload.of(Reminder(5, DateTime(2026, 11, 2, 8)));

      expect(ReminderPayload.activityIdOf(a), 5);
      expect(a, isNot(b));
      expect(ReminderPayload.activityIdOf('something else'), isNull);
      expect(ReminderPayload.activityIdOf(null), isNull);
    });
  });

  group('reconciliation with the cache', () {
    late FakeReminders fake;
    late StreamController<List<Activity>> cache;
    late ProviderContainer container;

    Future<void> start({Map<String, Object> prefs = const {}}) async {
      fake = FakeReminders();
      cache = StreamController<List<Activity>>();
      addTearDown(cache.close);
      final repos = stubRepositories();
      when(repos.activities.watchActivities).thenAnswer((_) => cache.stream);
      final overrides = await baseOverrides(repos: repos, preferences: prefs);
      container = ProviderContainer(
        overrides: [
          ...overrides,
          reminderSchedulerProvider.overrideWithValue(fake),
          notificationAccessProvider.overrideWithValue(fake),
          sessionControllerProvider.overrideWith(
            () => SignedInSessionController(rancherSession),
          ),
        ],
      );
      addTearDown(container.dispose);
      container.listen(reminderBootstrapProvider, (_, _) {});
    }

    Future<void> emit(List<Activity> list) async {
      cache.add(list);
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);
    }

    test('schedules the open activities with localized text', () async {
      await start();

      await emit([act(1, '2026-10-30', title: 'Vaccination')]);

      expect(fake.last.single.title, 'Vaccination');
      expect(fake.last.single.body, 'Today · Health · High priority');
      expect(fake.last.single.reminder.triggerAt, DateTime(2026, 10, 30, 8));
      expect(fake.channel!.name, 'Activity reminders');
    });

    test('attending, cancelling or deleting removes the reminder', () async {
      await start();
      await emit([act(1, '2026-10-30'), act(2, '2026-10-31')]);
      expect(fake.last.map((n) => n.reminder.activityId), [1, 2]);

      await emit([
        act(1, '2026-10-30', status: ActivityStatuses.completed),
        act(2, '2026-10-31'),
      ]);
      expect(fake.last.map((n) => n.reminder.activityId), [2]);

      await emit([
        act(1, '2026-10-30', status: ActivityStatuses.completed),
        act(2, '2026-10-31', status: ActivityStatuses.cancelled),
      ]);
      expect(fake.last, isEmpty);

      await emit([]);
      expect(fake.last, isEmpty);
    });

    test('rescheduling moves the reminder to the new day', () async {
      await start();
      await emit([act(1, '2026-10-30')]);

      await emit([act(1, '2026-11-04')]);

      expect(fake.last.single.reminder.triggerAt, DateTime(2026, 11, 4, 8));
    });

    test('turning reminders off removes them and the choice is kept', () async {
      await start();
      await emit([act(1, '2026-10-30')]);

      await container.read(remindersEnabledProvider.notifier).set(false);
      await Future<void>.delayed(Duration.zero);
      expect(fake.last, isEmpty);

      await container.read(remindersEnabledProvider.notifier).set(true);
      await Future<void>.delayed(Duration.zero);
      expect(fake.last, hasLength(1));
    });

    test('they are on by default and off when the user chose so', () async {
      await start(prefs: {'reminders_enabled': false});
      expect(container.read(remindersEnabledProvider), isFalse);
      await emit([act(1, '2026-10-30')]);
      expect(fake.last, isEmpty);
    });

    test('the text follows the language of the app', () async {
      await start();
      await emit([act(1, '2026-10-30')]);

      await container
          .read(languageControllerProvider.notifier)
          .select(AppLanguage.spanish);
      await Future<void>.delayed(Duration.zero);

      expect(fake.last.single.body, 'Hoy · Sanitario · prioridad Alta');
      expect(fake.channel!.name, 'Recordatorios de actividades');
    });
  });

  group('tapping a notification (TS-009 scenario 1)', () {
    late GoRouter router;

    Future<ProviderContainer> start() async {
      router = GoRouter(
        routes: [
          GoRoute(path: '/', builder: (_, _) => const SizedBox()),
          GoRoute(path: '/activity-form', builder: (_, _) => const SizedBox()),
        ],
      );
      addTearDown(router.dispose);
      final overrides = await baseOverrides(repos: stubRepositories());
      final container = ProviderContainer(
        overrides: [
          ...overrides,
          routerProvider.overrideWithValue(router),
          reminderSchedulerProvider.overrideWithValue(FakeReminders()),
          notificationAccessProvider.overrideWithValue(FakeReminders()),
          sessionControllerProvider.overrideWith(
            () => SignedInSessionController(rancherSession),
          ),
        ],
      );
      addTearDown(container.dispose);
      container.listen(reminderBootstrapProvider, (_, _) {});
      return container;
    }

    test('opens the activity of the payload', () async {
      final container = await start();

      container
          .read(reminderTapProvider.notifier)
          .onTapped(ReminderPayload.of(Reminder(5, DateTime(2026, 10, 30, 8))));
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);

      expect(
        router.routeInformationProvider.value.uri.toString(),
        '/activity-form?activityId=5',
      );
      expect(container.read(reminderTapProvider), isNull);
    });

    test('a payload that is not a reminder is ignored', () async {
      final container = await start();

      container.read(reminderTapProvider.notifier).onTapped('other');
      await Future<void>.delayed(Duration.zero);

      expect(container.read(reminderTapProvider), isNull);
      expect(router.routeInformationProvider.value.uri.toString(), '/');
    });
  });

  group('the reminders row of the More tab', () {
    late FakeReminders fake;

    Future<void> pumpTile(WidgetTester tester) async {
      fake = FakeReminders();
      final repos = stubRepositories();
      final overrides = await baseOverrides(repos: repos);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            ...overrides,
            reminderSchedulerProvider.overrideWithValue(fake),
            notificationAccessProvider.overrideWithValue(fake),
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
            home: const Scaffold(body: ReminderSettingsTile()),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('a switch, on by default, that can be turned off', (
      tester,
    ) async {
      await pumpTile(tester);

      expect(find.text('Activity reminders'), findsOneWidget);
      expect(
        tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
        isTrue,
      );
      expect(find.text('Turn on notifications'), findsNothing);

      await tester.tap(find.byType(SwitchListTile));
      await tester.pumpAndSettle();

      expect(
        tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
        isFalse,
      );
    });

    testWidgets('blocked notifications are explained and can be turned on', (
      tester,
    ) async {
      fake = FakeReminders()..allowed = false;
      final overrides = await baseOverrides(repos: stubRepositories());
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            ...overrides,
            reminderSchedulerProvider.overrideWithValue(fake),
            notificationAccessProvider.overrideWithValue(fake),
          ],
          child: MaterialApp(
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: const Scaffold(body: ReminderSettingsTile()),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Notifications are turned off'),
        findsOneWidget,
      );

      // The first tap asks the system; after a refusal the next one opens the settings.
      await tester.tap(find.text('Turn on notifications'));
      await tester.pumpAndSettle();
      expect(fake.requests, 1);
      await tester.tap(find.text('Turn on notifications'));
      await tester.pumpAndSettle();
      expect(fake.settingsOpened, 1);

      fake.allowed = true;
      await tester.tap(find.text('Turn on notifications'));
      await tester.pumpAndSettle();
      expect(find.text('Turn on notifications'), findsNothing);
    });
  });
}
