// Activity model keeps API status text while deriving open, upcoming, and overdue states consistently.

import '../../core/session/user_session.dart';
import '../../core/util/iso_date.dart';

/// A scheduled farm task. `ownerId` is the rancher it concerns. Dates are ISO (`yyyy-MM-dd`);
/// [type], [priority] and [status] keep the API text.
class Activity {
  const Activity({
    required this.id,
    required this.ownerId,
    required this.title,
    required this.type,
    required this.date,
    required this.priority,
    required this.status,
    this.veterinarianId,
    this.version = 1,
  });

  final int id;
  final int? ownerId;
  final String title;
  final String type;
  final String date;
  final String priority;
  final String status;

  /// Veterinarian who created the activity, when one did.
  final int? veterinarianId;

  /// Version on the server; an edit sends it as `If-Match`.
  final int version;

  /// Whether the activity is completed, ignoring case.
  bool get isCompleted =>
      status.toLowerCase() == ActivityStatuses.completed.toLowerCase();

  /// Whether the activity was cancelled, ignoring case.
  bool get isCancelled =>
      status.toLowerCase() == ActivityStatuses.cancelled.toLowerCase();

  /// Still to be attended: neither completed nor cancelled. Only open activities get a reminder.
  bool get isOpen => !isCompleted && !isCancelled;

  /// Still to be done: open and not in the past.
  bool isUpcoming(DateTime today) {
    if (!isOpen) return false;
    final day = parseApiDay(date);
    return day != null && !day.isBefore(_dayOf(today));
  }

  /// Open and already past.
  bool isOverdue(DateTime today) {
    if (!isOpen) return false;
    final day = parseApiDay(date);
    return day != null && day.isBefore(_dayOf(today));
  }

  /// The values of this activity as a draft, to change its [status] or [date] against the version the
  /// user is looking at: an edit made elsewhere meanwhile is reported as a conflict, not overwritten.
  ActivityDraft toDraft({String? status, String? date}) => ActivityDraft(
    ownerId: ownerId,
    veterinarianId: veterinarianId,
    title: title,
    type: type,
    date: date ?? this.date,
    priority: priority,
    status: status ?? this.status,
    baseVersion: version,
  );

  /// Strips the time component from a [DateTime], returning a new instance set to midnight (00:00:00) of that day.
  static DateTime _dayOf(DateTime value) =>
      DateTime(value.year, value.month, value.day);
}

/// Values of an activity before it is saved (create or edit).
class ActivityDraft {
  const ActivityDraft({
    required this.ownerId,
    required this.veterinarianId,
    required this.title,
    required this.type,
    required this.date,
    required this.priority,
    required this.status,
    this.baseVersion,
  });

  final int? ownerId;
  final int? veterinarianId;
  final String title;
  final String type;
  final String date;
  final String priority;
  final String status;

  /// Version of the record the edit started from; null for a new record.
  final int? baseVersion;

  /// The JSON body of `farm-events`. Every field is always sent; the server rejects a missing one.
  Map<String, dynamic> toJson() => {
    'ownerId': ownerId,
    'veterinarianId': veterinarianId,
    'title': title,
    'type': type,
    'date': date,
    'priority': priority,
    'status': status,
  };
}

/// Activity types offered by the web; the API stores them as free text.
abstract final class ActivityTypes {
  static const health = 'Sanitario';
  static const vetVisit = 'Visita veterinaria';
  static const production = 'Productivo';
  static const financial = 'Financiero';
  static const reproductive = 'Reproductivo';
  static const all = [health, vetVisit, production, financial, reproductive];
}

/// Priority values used by the web.
abstract final class ActivityPriorities {
  static const high = 'Alta';
  static const medium = 'Media';
  static const low = 'Baja';
  static const all = [high, medium, low];
}

/// Status values used by the web.
abstract final class ActivityStatuses {
  static const pending = 'Pendiente';
  static const scheduled = 'Programado';
  static const completed = 'Completado';
  static const cancelled = 'Cancelado';
  static const all = [pending, scheduled, completed, cancelled];
}

/// Which activities the list shows.
enum ActivityFilter {
  all,
  open,
  attended,
  cancelled;

  bool matches(Activity activity) => switch (this) {
    all => true,
    open => activity.isOpen,
    attended => activity.isCompleted,
    cancelled => activity.isCancelled,
  };
}

/// Upcoming activities first (soonest first), then the finished or past ones (most recent first).
List<Activity> sortedForDisplay(List<Activity> activities, DateTime today) {
  final upcoming = [
    for (final activity in activities)
      if (activity.isUpcoming(today)) activity,
  ]..sort((a, b) => a.date.compareTo(b.date));
  final others = [
    for (final activity in activities)
      if (!activity.isUpcoming(today)) activity,
  ]..sort((a, b) => b.date.compareTo(a.date));
  return [...upcoming, ...others];
}

/// Rules of the schedule the backend does not enforce.
abstract final class ActivityRules {
  /// An open activity can only be moved to today or a later day (US-028).
  static bool canScheduleOn(String date, DateTime today) {
    final day = parseApiDay(date);
    return day != null &&
        !day.isBefore(DateTime(today.year, today.month, today.day));
  }
}

/// Client-side visibility rules for activities.
abstract final class ActivityScope {
  /// The API returns every activity, so the client filters. A rancher sees the ones about them; a
  /// veterinarian sees the ones they created and the ones about the clients that accepted them.
  static List<Activity> visible(
    List<Activity> activities,
    UserRole role,
    int userId,
    Set<int> clientRancherIds,
  ) => switch (role) {
    UserRole.rancher => activities.where((a) => a.ownerId == userId).toList(),
    UserRole.veterinarian =>
      activities
          .where(
            (a) =>
                a.veterinarianId == userId ||
                clientRancherIds.contains(a.ownerId),
          )
          .toList(),
  };

  /// Who a new activity belongs to and who created it, from the author's role: (ownerId, veterinarianId).
  static (int?, int?) ownership(
    UserRole role,
    int userId,
    int? selectedClientId,
  ) => switch (role) {
    UserRole.rancher => (userId, null),
    UserRole.veterinarian => (selectedClientId, userId),
  };
}
