// Health-event model retains clinical free text and the server version used for conflict-safe edits.

import '../../core/util/iso_date.dart';

/// A health record of one animal. Dates are ISO (`yyyy-MM-dd`).
class HealthEvent {
  const HealthEvent({
    required this.id,
    required this.animalId,
    required this.type,
    required this.date,
    this.description = '',
    this.veterinarian = '',
    this.diagnosis = '',
    this.treatment = '',
    this.prescription = '',
    this.followUp = '',
    this.nextDueDate,
    this.version = 1,
  });

  final int id;
  final int animalId;

  /// Raw API text; see [HealthTypes].
  final String type;
  final String date;
  final String description;

  /// Name of the veterinarian who attended the animal.
  final String veterinarian;
  final String diagnosis;
  final String treatment;
  final String prescription;
  final String followUp;

  /// Date of the next dose or check-up, if one is needed.
  final String? nextDueDate;

  /// Version on the server; an edit sends it as `If-Match`.
  final int version;

  /// Open events carry a next due date; the dashboard counts them as pending follow-ups.
  bool get hasFollowUp => nextDueDate != null;
}

/// Kinds of record the web offers; the API stores them as free text.
abstract final class HealthTypes {
  static const incident = 'Incidencia';
  static const vaccine = 'Vacuna';
  static const treatment = 'Tratamiento';
  static const diagnosis = 'Diagnostico';
  static const checkup = 'Revision';
  static const all = [incident, vaccine, treatment, diagnosis, checkup];
}

/// Values of a health event before it is saved (create or edit).
class HealthEventDraft {
  const HealthEventDraft({
    required this.animalId,
    required this.type,
    required this.date,
    required this.description,
    required this.veterinarian,
    this.diagnosis = '',
    this.treatment = '',
    this.prescription = '',
    this.followUp = '',
    this.nextDueDate,
    this.baseVersion,
  });

  final int animalId;
  final String type;
  final String date;
  final String description;
  final String veterinarian;
  final String diagnosis;
  final String treatment;
  final String prescription;
  final String followUp;
  final String? nextDueDate;

  /// Version of the record the edit started from; null for a new record.
  final int? baseVersion;

  /// The JSON body of `health-events`. Every field is always sent; the server rejects a missing one.
  Map<String, dynamic> toJson() => {
    'animalId': animalId,
    'type': type,
    'date': date,
    'description': description,
    'veterinarian': veterinarian,
    'diagnosis': diagnosis,
    'treatment': treatment,
    'prescription': prescription,
    'followUp': followUp,
    'nextDueDate': nextDueDate,
  };
}

/// Rules of the check that follows a health record (US-019).
abstract final class FollowUpRules {
  /// The next check is optional. When it is given it must be a real day after the day of the record, so
  /// a follow-up is never scheduled for the day of the visit itself or before it (US-019 scenario 2).
  static bool isValidNextCheck(String recordDate, String nextCheck) {
    if (nextCheck.trim().isEmpty) return true;
    final next = parseApiDay(nextCheck);
    if (next == null) return false;
    final record = parseApiDay(recordDate);
    if (record == null) return true;
    return next.isAfter(record);
  }
}

/// Client-side visibility rules for health records.
abstract final class SanitaryScope {
  /// The API returns every record; a user only sees the ones of animals they can see.
  static List<HealthEvent> visibleEvents(
    List<HealthEvent> events,
    Set<int> visibleAnimalIds,
  ) => events
      .where((event) => visibleAnimalIds.contains(event.animalId))
      .toList();
}
