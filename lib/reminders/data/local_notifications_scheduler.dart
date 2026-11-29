// Feature context: activity reminders as local notifications (TS-009).

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../domain/reminder.dart';

/// [ReminderScheduler] and [NotificationAccess] over `flutter_local_notifications` (Android).
///
/// Each reminder is a notification scheduled for 08:00 of the day of its activity. The system keeps it
/// through restarts of the app and of the device (the plugin reschedules after a reboot) and, with an
/// inexact alarm, needs no exact-alarm permission: it may arrive a little after its time when the device
/// is idle.
class LocalNotificationsReminders
    implements ReminderScheduler, NotificationAccess {
  LocalNotificationsReminders({
    required this.onTap,
    FlutterLocalNotificationsPlugin? plugin,
  }) : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  /// Called with the payload of the notification the user tapped, also when that tap started the app.
  final void Function(String? payload) onTap;

  final FlutterLocalNotificationsPlugin _plugin;

  static const _channelId = 'activity_reminders';

  /// One notification per activity, so showing it again replaces it instead of stacking.
  static int notificationId(int activityId) => 10000 + activityId;

  Future<void>? _initialized;

  // Changes are applied one after the other: two overlapping reconciliations would race on what is pending.
  Future<void> _queue = Future.value();

  Future<void> _ensureInitialized() => _initialized ??= _initialize();

  Future<void> _initialize() async {
    tzdata.initializeTimeZones();
    final zone = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(zone.identifier));
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_notification'),
      ),
      onDidReceiveNotificationResponse: (response) => onTap(response.payload),
    );
    // A tap that started the app while it was closed.
    final launch = await _plugin.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp ?? false) {
      onTap(launch?.notificationResponse?.payload);
    }
  }

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  @override
  Future<void> reconcile(
    List<ReminderNotification> reminders,
    ReminderChannelText channel,
  ) => _queue = _queue
      .then((_) => _reconcile(reminders, channel))
      .catchError(_report);

  @override
  Future<void> cancelAll() => _queue = _queue
      .then((_) async {
        await _ensureInitialized();
        for (final pending in await _plugin.pendingNotificationRequests()) {
          if (ReminderPayload.isReminder(pending.payload)) {
            await _plugin.cancel(id: pending.id);
          }
        }
      })
      .catchError(_report);

  Future<void> _reconcile(
    List<ReminderNotification> reminders,
    ReminderChannelText channel,
  ) async {
    await _ensureInitialized();
    final desired = {
      for (final reminder in reminders)
        notificationId(reminder.reminder.activityId): reminder,
    };
    final pending = {
      for (final request in await _plugin.pendingNotificationRequests())
        if (ReminderPayload.isReminder(request.payload)) request.id: request,
    };
    // Whatever is scheduled but no longer planned (completed, cancelled, deleted, signed out) is removed...
    for (final id in pending.keys) {
      if (!desired.containsKey(id)) await _plugin.cancel(id: id);
    }
    // ...and each planned one is (re)scheduled unless it already waits for the same moment with the same text.
    for (final MapEntry(key: id, value: reminder) in desired.entries) {
      final existing = pending[id];
      if (existing != null &&
          existing.payload == reminder.payload &&
          existing.title == reminder.title &&
          existing.body == reminder.body) {
        continue;
      }
      final at = reminder.reminder.triggerAt;
      await _plugin.zonedSchedule(
        id: id,
        title: reminder.title,
        body: reminder.body,
        payload: reminder.payload,
        scheduledDate: tz.TZDateTime(
          tz.local,
          at.year,
          at.month,
          at.day,
          at.hour,
          at.minute,
        ),
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            _channelId,
            channel.name,
            channelDescription: channel.description,
            icon: 'ic_notification',
            category: AndroidNotificationCategory.reminder,
            autoCancel: true,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  }

  /// A scheduling failure must not break the app or the next reconciliation.
  void _report(Object error, StackTrace stack) =>
      debugPrint('Reminders: $error');

  @override
  Future<bool> isAllowed() async {
    await _ensureInitialized();
    return await _android?.areNotificationsEnabled() ?? false;
  }

  @override
  Future<bool> request() async {
    await _ensureInitialized();
    await _android?.requestNotificationsPermission();
    return isAllowed();
  }

  @override
  Future<void> openSettings() =>
      _plugin.openAppNotificationSettings().then((_) {});
}

/// [ReminderScheduler] and [NotificationAccess] of platforms without reminders: nothing is scheduled.
class NoReminders implements ReminderScheduler, NotificationAccess {
  const NoReminders();

  @override
  Future<void> reconcile(
    List<ReminderNotification> reminders,
    ReminderChannelText channel,
  ) async {}

  @override
  Future<void> cancelAll() async {}

  @override
  Future<bool> isAllowed() async => true;

  @override
  Future<bool> request() async => true;

  @override
  Future<void> openSettings() async {}
}
