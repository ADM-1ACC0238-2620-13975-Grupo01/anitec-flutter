// Feature context: health event form state, validation and saving (US-014, US-015, US-016, US-019).

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../activities/activities_providers.dart';
import '../../activities/domain/activity.dart';
import '../../app/home/home_controller.dart';
import '../../core/network/app_error.dart';
import '../../core/outbox/offline_create.dart';
import '../../core/session/session_controller.dart';
import '../../core/session/user_session.dart';
import '../../livestock/livestock_providers.dart';
import '../domain/health_event.dart';
import '../sanitary_providers.dart';
import 'date_field.dart';
import 'health_list_controller.dart';

/// Which form to open: a new record (for [animalId] when given) or the edit of [eventId].
class HealthFormArgs {
  const HealthFormArgs({this.animalId, this.eventId});

  final int? animalId;
  final int? eventId;

  @override
  bool operator ==(Object other) =>
      other is HealthFormArgs &&
      other.animalId == animalId &&
      other.eventId == eventId;

  @override
  int get hashCode => Object.hash(animalId, eventId);
}

/// How a save ended, for the message the screen shows.
enum HealthSaveOutcome {
  /// The server has the record.
  saved,

  /// There was no connection: the record waits in the outbox.
  queued,
}

/// Form values and the state of the save. Field errors show only after a save attempt.
class HealthFormState {
  const HealthFormState({
    this.isEdit = false,
    this.animalId,
    this.type = HealthTypes.incident,
    this.date = '',
    this.nextDueDate = '',
    this.veterinarian = '',
    this.description = '',
    this.diagnosis = '',
    this.treatment = '',
    this.prescription = '',
    this.followUp = '',
    this.revision = 0,
    this.showErrors = false,
    this.saving = false,
    this.outcome,
    this.closed = false,
    this.error,
    this.conflict,
  });

  final bool isEdit;
  final int? animalId;
  final String type;
  final String date;
  final String nextDueDate;
  final String veterinarian;
  final String description;
  final String diagnosis;
  final String treatment;
  final String prescription;
  final String followUp;

  /// Counts the times the values were replaced from outside (the record to edit loaded), so the text
  /// fields start again from them.
  final int revision;
  final bool showErrors;
  final bool saving;

  /// Set when the save worked; the screen closes.
  final HealthSaveOutcome? outcome;

  /// The form has nothing more to do and closes (saved, or the user took the server's copy).
  final bool closed;

  /// Why the last save failed; cleared when the user edits a field.
  final AppError? error;

  /// Set when the server refused the edit because the record changed after the form opened.
  final OutOfDateError? conflict;

  /// The next check is not a day after the date of the record (US-019 scenario 2).
  bool get nextDueInvalid => !FollowUpRules.isValidNextCheck(date, nextDueDate);
  bool get animalMissing => showErrors && animalId == null;
  bool get dateMissing => showErrors && date.trim().isEmpty;
  bool get veterinarianMissing => showErrors && veterinarian.trim().isEmpty;
  bool get descriptionMissing => showErrors && description.trim().isEmpty;
  bool get isValid =>
      animalId != null &&
      date.trim().isNotEmpty &&
      veterinarian.trim().isNotEmpty &&
      description.trim().isNotEmpty &&
      !nextDueInvalid;

  HealthFormState copyWith({
    int? animalId,
    String? type,
    String? date,
    String? nextDueDate,
    String? veterinarian,
    String? description,
    String? diagnosis,
    String? treatment,
    String? prescription,
    String? followUp,
    int? revision,
    bool? showErrors,
    bool? saving,
    HealthSaveOutcome? outcome,
    bool? closed,
    AppError? error,
    OutOfDateError? conflict,
    bool clearError = false,
    bool clearConflict = false,
  }) => HealthFormState(
    isEdit: isEdit,
    animalId: animalId ?? this.animalId,
    type: type ?? this.type,
    date: date ?? this.date,
    nextDueDate: nextDueDate ?? this.nextDueDate,
    veterinarian: veterinarian ?? this.veterinarian,
    description: description ?? this.description,
    diagnosis: diagnosis ?? this.diagnosis,
    treatment: treatment ?? this.treatment,
    prescription: prescription ?? this.prescription,
    followUp: followUp ?? this.followUp,
    revision: revision ?? this.revision,
    showErrors: showErrors ?? this.showErrors,
    saving: saving ?? this.saving,
    outcome: outcome ?? this.outcome,
    closed: closed ?? this.closed,
    error: clearError ? null : error ?? this.error,
    conflict: clearConflict ? null : conflict ?? this.conflict,
  );
}

/// Form controller; disposed when the screen closes.
final healthFormControllerProvider = NotifierProvider.autoDispose
    .family<HealthFormController, HealthFormState, HealthFormArgs>(
      HealthFormController.new,
    );

/// Holds the health event form and saves it: a new record works offline, an edit needs a connection and
/// is checked against the version the form started from.
class HealthFormController extends Notifier<HealthFormState> {
  HealthFormController(this.args);

  final HealthFormArgs args;

  // Version of the record when the form opened; an edit is sent against it.
  int? _baseVersion;

  // Next check the record had when the form opened; a follow-up activity is only made when it changes.
  String? _originalNextDue;

  UserSession? get _session => switch (ref.read(sessionControllerProvider)) {
    SignedIn(:final session) => session,
    _ => null,
  };

  @override
  HealthFormState build() {
    final session = _session;
    final today = ref.read(clockProvider)();
    ref.listen(healthAnimalsProvider, (_, animals) {
      // Without a chosen animal the first one is offered, as in the Android app.
      final first = animals.value?.firstOrNull;
      if (first != null && state.animalId == null) {
        state = state.copyWith(animalId: first.id);
      }
    });
    if (args.eventId != null) Future.microtask(_loadEvent);
    return HealthFormState(
      isEdit: args.eventId != null,
      // Without a chosen animal the first one cached is offered.
      animalId:
          args.animalId ??
          ref.read(healthAnimalsProvider).value?.firstOrNull?.id,
      // A veterinarian signs their own records; a rancher types the name of the professional.
      veterinarian: session?.role == UserRole.veterinarian
          ? session!.fullName
          : '',
      date: isoDay(today),
    );
  }

  /// Fills the form with the cached record; a record that is gone closes the form.
  Future<void> _loadEvent() async {
    final events = await ref
        .read(sanitaryRepositoryProvider)
        .watchEvents()
        .first;
    if (!ref.mounted) return;
    final event = events.where((e) => e.id == args.eventId).firstOrNull;
    if (event == null) {
      state = state.copyWith(closed: true);
      return;
    }
    _baseVersion = event.version;
    _originalNextDue = event.nextDueDate;
    state = state.copyWith(
      animalId: event.animalId,
      type: event.type,
      date: event.date,
      nextDueDate: event.nextDueDate ?? '',
      veterinarian: event.veterinarian,
      description: event.description,
      diagnosis: event.diagnosis,
      treatment: event.treatment,
      prescription: event.prescription,
      followUp: event.followUp,
      revision: state.revision + 1,
    );
  }

  void onAnimalChange(int value) =>
      state = state.copyWith(animalId: value, clearError: true);
  void onTypeChange(String value) =>
      state = state.copyWith(type: value, clearError: true);
  void onDateChange(String value) =>
      state = state.copyWith(date: value, clearError: true);
  void onNextDueDateChange(String value) =>
      state = state.copyWith(nextDueDate: value, clearError: true);
  void onVeterinarianChange(String value) =>
      state = state.copyWith(veterinarian: value, clearError: true);
  void onDescriptionChange(String value) =>
      state = state.copyWith(description: value, clearError: true);
  void onDiagnosisChange(String value) =>
      state = state.copyWith(diagnosis: value, clearError: true);
  void onTreatmentChange(String value) =>
      state = state.copyWith(treatment: value, clearError: true);
  void onPrescriptionChange(String value) =>
      state = state.copyWith(prescription: value, clearError: true);
  void onFollowUpChange(String value) =>
      state = state.copyWith(followUp: value, clearError: true);

  /// The user keeps their edit over the version that appeared meanwhile: it is sent again against it.
  Future<void> keepMine(String Function(String animal) followUpTitle) {
    final conflict = state.conflict;
    if (conflict == null) return Future.value();
    _baseVersion = conflict.currentVersion;
    state = state.copyWith(clearConflict: true);
    return save(followUpTitle);
  }

  /// The user takes the server's version; the cache already holds it, so the form closes.
  void keepServer() =>
      state = state.copyWith(clearConflict: true, closed: true);

  /// The user goes back to the form with their edit.
  void dismissConflict() => state = state.copyWith(clearConflict: true);

  /// Validates and saves. [followUpTitle] names the follow-up activity a veterinarian's new next check
  /// creates; it receives the animal's name.
  Future<void> save(String Function(String animal) followUpTitle) async {
    final current = state;
    if (current.saving) return;
    if (!current.isValid) {
      state = current.copyWith(showErrors: true);
      return;
    }
    state = current.copyWith(saving: true, clearError: true);
    final draft = HealthEventDraft(
      animalId: current.animalId!,
      type: current.type,
      date: current.date,
      description: current.description.trim(),
      veterinarian: current.veterinarian.trim(),
      diagnosis: current.diagnosis.trim(),
      treatment: current.treatment.trim(),
      prescription: current.prescription.trim(),
      followUp: current.followUp.trim(),
      nextDueDate: current.nextDueDate.trim().isEmpty
          ? null
          : current.nextDueDate.trim(),
      baseVersion: _baseVersion,
    );
    final repository = ref.read(sanitaryRepositoryProvider);
    try {
      final outcome = args.eventId == null
          ? switch (await repository.create(draft)) {
              Created() => HealthSaveOutcome.saved,
              Queued() => HealthSaveOutcome.queued,
            }
          : await repository
                .update(args.eventId!, draft)
                .then((_) => HealthSaveOutcome.saved);
      await _scheduleNextCheck(draft, followUpTitle);
      if (!ref.mounted) return;
      state = state.copyWith(saving: false, outcome: outcome, closed: true);
    } on AppException catch (e) {
      if (!ref.mounted) return;
      final error = e.error;
      state = error is OutOfDateError
          ? state.copyWith(saving: false, conflict: error)
          : state.copyWith(saving: false, error: error);
    }
  }

  /// A veterinarian who sets a new date for the next check gets an activity for it, for the rancher the
  /// patient belongs to (US-019). The record is already saved, so a failure here loses nothing; offline
  /// the activity waits in the queue like any other.
  Future<void> _scheduleNextCheck(
    HealthEventDraft draft,
    String Function(String animal) followUpTitle,
  ) async {
    final user = _session;
    final date = draft.nextDueDate;
    if (user == null ||
        user.role != UserRole.veterinarian ||
        date == null ||
        date == _originalNextDue) {
      return;
    }
    final livestock = ref.read(livestockRepositoryProvider);
    final animal = (await livestock.watchAnimals().first)
        .where((a) => a.id == draft.animalId)
        .firstOrNull;
    if (animal == null) return;
    final owner = (await livestock.watchHerds().first)
        .where((h) => h.id == animal.herdId)
        .firstOrNull
        ?.ownerId;
    if (owner == null) return;
    try {
      await ref
          .read(activitiesRepositoryProvider)
          .create(
            ActivityDraft(
              ownerId: owner,
              veterinarianId: user.userId,
              title: followUpTitle(
                animal.name.isEmpty ? animal.tag : animal.name,
              ),
              type: ActivityTypes.vetVisit,
              date: date,
              priority: ActivityPriorities.medium,
              status: ActivityStatuses.scheduled,
            ),
          );
    } on AppException {
      // The health record stays saved; the check can still be scheduled by hand.
    }
  }
}
