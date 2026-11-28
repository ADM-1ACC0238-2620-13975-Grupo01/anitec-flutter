// Feature context: scheduled activity domain data.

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

  /// Strips the time component from a [DateTime], returning a new instance set to midnight (00:00:00) of that day.
  static DateTime _dayOf(DateTime value) =>
      DateTime(value.year, value.month, value.day);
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
