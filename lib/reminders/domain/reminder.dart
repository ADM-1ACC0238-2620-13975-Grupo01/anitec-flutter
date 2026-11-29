// Feature context: which reminders must exist for the cached activities (TS-009, US-026, US-027, US-028).

import '../../activities/domain/activity.dart';
import '../../core/util/iso_date.dart';

/// A notification due for an activity at [triggerAt] (the device's local time).
class Reminder {
  const Reminder(this.activityId, this.triggerAt);

  final int activityId;
  final DateTime triggerAt;

  @override
  bool operator ==(Object other) =>
      other is Reminder &&
      other.activityId == activityId &&
      other.triggerAt == triggerAt;

  @override
  int get hashCode => Object.hash(activityId, triggerAt);

  @override
  String toString() => 'Reminder($activityId at $triggerAt)';
}

/// Decides which reminders should exist for a list of activities.
///
/// The plan is a pure function of the activities and the clock, so it is recomputed after every change to
/// the cache and compared with what is scheduled: a cancelled, completed or deleted activity loses its
/// reminder, and a rescheduled one gets a new one that replaces the old (US-026, US-028).
abstract final class ReminderPlanner {
  /// Hour of the day, in the device's time zone, at which the reminder of an activity is shown.
  static const reminderHour = 8;

  /// One reminder for each open activity whose reminder time has not passed yet. An activity with no valid
  /// date, one that is completed or cancelled, and one whose day already began get none.
  static List<Reminder> plan(List<Activity> activities, DateTime now) {
    final byActivity = <int, Reminder>{};
    for (final activity in activities) {
      if (!activity.isOpen) continue;
      final day = parseApiDay(activity.date);
      if (day == null) continue;
      final trigger = DateTime(day.year, day.month, day.day, reminderHour);
      if (trigger.isAfter(now)) {
        byActivity.putIfAbsent(
          activity.id,
          () => Reminder(activity.id, trigger),
        );
      }
    }
    return byActivity.values.toList()
      ..sort((a, b) => a.triggerAt.compareTo(b.triggerAt));
  }
}

/// A [Reminder] with the localized text of its notification.
class ReminderNotification {
  const ReminderNotification({
    required this.reminder,
    required this.title,
    required this.body,
  });

  final Reminder reminder;
  final String title;
  final String body;

  /// What the notification carries so a tap opens its activity (TS-009 scenario 1). The moment is part of
  /// it, so a rescheduled activity is told apart from the one already scheduled.
  String get payload => ReminderPayload.of(reminder);
}

/// Name and description of the notification channel, in the language of the app.
class ReminderChannelText {
  const ReminderChannelText({required this.name, required this.description});

  final String name;
  final String description;
}

/// The text a notification carries and how the app reads it back when the user taps it.
abstract final class ReminderPayload {
  static const _prefix = 'activity:';

  static String of(Reminder reminder) =>
      '$_prefix${reminder.activityId}:${reminder.triggerAt.millisecondsSinceEpoch}';

  /// The activity id a payload points to, or null for any other payload.
  static int? activityIdOf(String? payload) {
    if (payload == null || !payload.startsWith(_prefix)) return null;
    return int.tryParse(payload.substring(_prefix.length).split(':').first);
  }

  /// Whether [payload] was made by [of], so the scheduler leaves other notifications alone.
  static bool isReminder(String? payload) => activityIdOf(payload) != null;
}

/// Puts the planned reminders in the system so they are shown on time, even if the app is closed.
abstract interface class ReminderScheduler {
  /// Makes the scheduled reminders exactly [reminders]: stale ones are removed, changed ones replaced and
  /// the ones already waiting for the same moment and text are left alone.
  Future<void> reconcile(
    List<ReminderNotification> reminders,
    ReminderChannelText channel,
  );

  /// Removes every scheduled reminder.
  Future<void> cancelAll();
}

/// Whether the system lets the app show notifications, and how to ask for it.
abstract interface class NotificationAccess {
  /// True when notifications are allowed (permission granted and not turned off in the settings).
  Future<bool> isAllowed();

  /// Asks the system for the permission (Android 13+). Returns whether notifications are allowed after.
  Future<bool> request();

  /// Opens the system screen where the user can allow notifications for the app; asking again after a
  /// refusal does nothing, so this is the only way left.
  Future<void> openSettings();
}
