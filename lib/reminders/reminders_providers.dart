// Feature context: reminder providers: setting, scheduler, sync with the cache and notification taps (TS-009).

import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../activities/activities_providers.dart';
import '../activities/activities_routes.dart';
import '../activities/domain/activity.dart';
import '../activities/presentation/activity_card.dart';
import '../app/home/home_controller.dart';
import '../app/router.dart';
import '../core/i18n/locale_controller.dart';
import '../core/session/session_controller.dart';
import '../l10n/app_localizations.dart';
import 'data/local_notifications_scheduler.dart';
import 'domain/reminder.dart';

/// The user's choice of getting reminders, kept in the shared preferences. On by default.
final remindersEnabledProvider = NotifierProvider<RemindersEnabled, bool>(
  RemindersEnabled.new,
);

class RemindersEnabled extends Notifier<bool> {
  static const _key = 'reminders_enabled';

  @override
  bool build() => ref.read(sharedPreferencesProvider).getBool(_key) ?? true;

  Future<void> set(bool value) async {
    state = value;
    await ref.read(sharedPreferencesProvider).setBool(_key, value);
  }
}

/// The activity the user opened from a notification, until the app has shown it.
final reminderTapProvider = NotifierProvider<ReminderTap, int?>(
  ReminderTap.new,
);

class ReminderTap extends Notifier<int?> {
  @override
  int? build() => null;

  /// Remembers the activity of a notification [payload]; other payloads are ignored.
  void onTapped(String? payload) {
    final id = ReminderPayload.activityIdOf(payload);
    if (id != null) state = id;
  }

  void consume() => state = null;
}

/// Android notifications over the local notifications plugin; other platforms get none. Tests replace the
/// two providers below with fakes.
final _platformRemindersProvider = Provider<Object>((ref) {
  if (kIsWeb || !Platform.isAndroid) return const NoReminders();
  return LocalNotificationsReminders(
    onTap: ref.read(reminderTapProvider.notifier).onTapped,
  );
});

final reminderSchedulerProvider = Provider<ReminderScheduler>(
  (ref) => ref.watch(_platformRemindersProvider) as ReminderScheduler,
);

final notificationAccessProvider = Provider<NotificationAccess>(
  (ref) => ref.watch(_platformRemindersProvider) as NotificationAccess,
);

/// Whether the system lets the app show notifications; read again with [NotificationAllowed.refresh].
final notificationAllowedProvider = NotifierProvider<NotificationAllowed, bool>(
  NotificationAllowed.new,
);

class NotificationAllowed extends Notifier<bool> {
  bool _refused = false;

  @override
  bool build() {
    Future.microtask(refresh);
    return true;
  }

  Future<void> refresh() async {
    final allowed = await ref.read(notificationAccessProvider).isAllowed();
    if (ref.mounted) state = allowed;
  }

  /// Asks for the permission; after a refusal the system does not ask again, so the settings open instead.
  Future<void> turnOn() async {
    final access = ref.read(notificationAccessProvider);
    if (_refused) {
      await access.openSettings();
    } else {
      _refused = !await access.request();
    }
    await refresh();
  }
}

final _cachedActivitiesProvider = StreamProvider<List<Activity>>(
  (ref) => ref.watch(activitiesRepositoryProvider).watchActivities(),
);

/// Keeps the scheduled reminders equal to the plan for the cached activities.
///
/// Creating, rescheduling, attending, cancelling or deleting an activity, a refresh (which also gives a
/// record its real id after an offline sync), turning reminders off, changing the language and signing out
/// (which clears the cache) all end up here, so none of them needs its own scheduling code.
final reminderSyncProvider = Provider<void>((ref) {
  final scheduler = ref.watch(reminderSchedulerProvider);
  final enabled = ref.watch(remindersEnabledProvider);
  final language = ref.watch(languageControllerProvider);
  final activities = ref.watch(_cachedActivitiesProvider).value;
  if (activities == null) return;
  final l10n = lookupAppLocalizations(language.locale);
  final channel = ReminderChannelText(
    name: l10n.remindersChannelName,
    description: l10n.remindersChannelDescription,
  );
  final byId = {for (final activity in activities) activity.id: activity};
  final plan = enabled
      ? ReminderPlanner.plan(activities, ref.read(clockProvider)())
      : const <Reminder>[];
  scheduler.reconcile([
    for (final reminder in plan)
      ReminderNotification(
        reminder: reminder,
        title: byId[reminder.activityId]!.title,
        body: l10n.remindersText(
          activityTypeLabel(l10n, byId[reminder.activityId]!.type),
          activityPriorityLabel(l10n, byId[reminder.activityId]!.priority),
        ),
      ),
  ], channel);
});

/// Opens the activity of a tapped notification once somebody is signed in (a tap can start the app).
final reminderTapRouterProvider = Provider<void>((ref) {
  final pending = ref.watch(reminderTapProvider);
  final signedIn = ref.watch(sessionControllerProvider) is SignedIn;
  if (pending == null || !signedIn) return;
  Future.microtask(() {
    ref.read(reminderTapProvider.notifier).consume();
    ref.read(routerProvider).push(activityFormLocation(activityId: pending));
  });
});

/// Starts the reminders. Watch it once from the root widget (`ref.watch(reminderBootstrapProvider)` in
/// `AniTecApp.build`); the reminders row of the More tab also watches it, so it runs once that is open.
final reminderBootstrapProvider = Provider<void>((ref) {
  ref.watch(reminderSyncProvider);
  ref.watch(reminderTapRouterProvider);
});
