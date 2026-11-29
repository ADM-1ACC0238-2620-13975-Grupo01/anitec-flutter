// Feature context: activity form state, validation and saving (US-025, US-026).

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/home/home_controller.dart';
import '../../core/network/app_error.dart';
import '../../core/outbox/offline_create.dart';
import '../../core/session/session_controller.dart';
import '../../core/session/user_session.dart';
import '../../sanitary/presentation/date_field.dart';
import '../../veterinary/domain/vet_client.dart';
import '../../veterinary/veterinary_providers.dart';
import '../activities_providers.dart';
import '../domain/activity.dart';

/// The clients a veterinarian can schedule an activity for: the ones that accepted them.
final activityClientsProvider = StreamProvider.autoDispose<List<VetClient>>(
  (ref) => ref
      .watch(veterinaryRepositoryProvider)
      .watchClients()
      .map(
        (clients) => [
          for (final client in clients)
            if (client.isAccepted) client,
        ],
      ),
);

/// How a save ended, for the message the screen shows.
enum ActivitySaveOutcome {
  /// The server has the activity.
  saved,

  /// There was no connection: the activity waits in the outbox.
  queued,
}

/// Form values and the state of the save. Field errors show only after a save attempt.
class ActivityFormState {
  const ActivityFormState({
    required this.today,
    this.isEdit = false,
    this.isVeterinarian = false,
    this.title = '',
    this.type = ActivityTypes.health,
    this.date = '',
    this.priority = ActivityPriorities.medium,
    this.status = ActivityStatuses.pending,
    this.clientId,
    this.originalDate,
    this.revision = 0,
    this.showErrors = false,
    this.saving = false,
    this.outcome,
    this.closed = false,
    this.error,
    this.conflict,
  });

  final DateTime today;
  final bool isEdit;
  final bool isVeterinarian;
  final String title;
  final String type;
  final String date;
  final String priority;
  final String status;

  /// Rancher a veterinarian schedules the activity for; only used on a new activity.
  final int? clientId;

  /// Day the activity had when the form opened; an unchanged past date stays allowed, so an overdue
  /// activity can still be edited.
  final String? originalDate;

  /// Counts the times the values were replaced from outside (the activity to edit loaded), so the text
  /// fields start again from them.
  final int revision;
  final bool showErrors;
  final bool saving;

  /// Set when the save worked; the screen closes.
  final ActivitySaveOutcome? outcome;

  /// The form has nothing more to do and closes (saved, or the user took the server's copy).
  final bool closed;

  /// Why the last save failed; cleared when the user edits a field.
  final AppError? error;

  /// Set when the server refused the edit because the activity changed after the form opened.
  final OutOfDateError? conflict;

  bool get _isOpenStatus {
    final lower = status.toLowerCase();
    return lower != ActivityStatuses.completed.toLowerCase() &&
        lower != ActivityStatuses.cancelled.toLowerCase();
  }

  /// An open activity was moved to a day that has passed (US-028). An unchanged past date is allowed.
  bool get dateInPast =>
      _isOpenStatus &&
      date.trim().isNotEmpty &&
      date != originalDate &&
      !ActivityRules.canScheduleOn(date, today);

  bool get titleMissing => showErrors && title.trim().isEmpty;
  bool get dateMissing => showErrors && date.trim().isEmpty;

  /// A veterinarian must say which client the activity is for, or the rancher could not see it.
  bool get clientMissing =>
      showErrors && isVeterinarian && !isEdit && clientId == null;
  bool get isValid =>
      title.trim().isNotEmpty &&
      date.trim().isNotEmpty &&
      !dateInPast &&
      !(isVeterinarian && !isEdit && clientId == null);

  ActivityFormState copyWith({
    int? clientId,
    String? title,
    String? type,
    String? date,
    String? priority,
    String? status,
    String? originalDate,
    int? revision,
    bool? showErrors,
    bool? saving,
    ActivitySaveOutcome? outcome,
    bool? closed,
    AppError? error,
    OutOfDateError? conflict,
    bool clearError = false,
    bool clearConflict = false,
  }) => ActivityFormState(
    today: today,
    isEdit: isEdit,
    isVeterinarian: isVeterinarian,
    clientId: clientId ?? this.clientId,
    title: title ?? this.title,
    type: type ?? this.type,
    date: date ?? this.date,
    priority: priority ?? this.priority,
    status: status ?? this.status,
    originalDate: originalDate ?? this.originalDate,
    revision: revision ?? this.revision,
    showErrors: showErrors ?? this.showErrors,
    saving: saving ?? this.saving,
    outcome: outcome ?? this.outcome,
    closed: closed ?? this.closed,
    error: clearError ? null : error ?? this.error,
    conflict: clearConflict ? null : conflict ?? this.conflict,
  );
}

/// Form controller; disposed when the screen closes. The argument is the activity to edit, or null.
final activityFormControllerProvider = NotifierProvider.autoDispose
    .family<ActivityFormController, ActivityFormState, int?>(
      ActivityFormController.new,
    );

/// Holds the activity form and saves it: a new activity works offline, an edit needs a connection and
/// is checked against the version the form started from.
class ActivityFormController extends Notifier<ActivityFormState> {
  ActivityFormController(this.activityId);

  final int? activityId;

  // The activity being edited; it keeps who it belongs to and who created it.
  Activity? _existing;

  // Version of the activity when the form opened; an edit is sent against it.
  int? _baseVersion;

  UserSession? get _session => switch (ref.read(sessionControllerProvider)) {
    SignedIn(:final session) => session,
    _ => null,
  };

  @override
  ActivityFormState build() {
    final today = ref.read(clockProvider)();
    final isVeterinarian = _session?.role == UserRole.veterinarian;
    if (isVeterinarian) {
      ref.listen(activityClientsProvider, (_, clients) {
        // Without a chosen client the first one is offered, as in the Android app.
        final first = clients.value?.firstOrNull;
        if (first != null && state.clientId == null) {
          state = state.copyWith(clientId: first.rancherId);
        }
      });
    }
    if (activityId != null) Future.microtask(_loadActivity);
    return ActivityFormState(
      today: today,
      isEdit: activityId != null,
      isVeterinarian: isVeterinarian,
      date: isoDay(today),
      clientId: isVeterinarian
          ? ref.read(activityClientsProvider).value?.firstOrNull?.rancherId
          : null,
    );
  }

  /// Fills the form with the cached activity; one that is gone closes the form.
  Future<void> _loadActivity() async {
    final cached = await ref
        .read(activitiesRepositoryProvider)
        .watchActivities()
        .first;
    if (!ref.mounted) return;
    final activity = cached.where((a) => a.id == activityId).firstOrNull;
    if (activity == null) {
      state = state.copyWith(closed: true);
      return;
    }
    _existing = activity;
    _baseVersion = activity.version;
    state = state.copyWith(
      title: activity.title,
      type: activity.type,
      date: activity.date,
      priority: activity.priority,
      status: activity.status,
      originalDate: activity.date,
      revision: state.revision + 1,
    );
  }

  void onTitleChange(String value) =>
      state = state.copyWith(title: value, clearError: true);
  void onTypeChange(String value) =>
      state = state.copyWith(type: value, clearError: true);
  void onDateChange(String value) =>
      state = state.copyWith(date: value, clearError: true);
  void onPriorityChange(String value) =>
      state = state.copyWith(priority: value, clearError: true);
  void onStatusChange(String value) =>
      state = state.copyWith(status: value, clearError: true);
  void onClientChange(int value) =>
      state = state.copyWith(clientId: value, clearError: true);

  /// The user keeps their edit over the version that appeared meanwhile: it is sent again against it.
  Future<void> keepMine() {
    final conflict = state.conflict;
    if (conflict == null) return Future.value();
    _baseVersion = conflict.currentVersion;
    state = state.copyWith(clearConflict: true);
    return save();
  }

  /// The user takes the server's version; the cache already holds it, so the form closes.
  void keepServer() =>
      state = state.copyWith(clearConflict: true, closed: true);

  /// The user goes back to the form with their edit.
  void dismissConflict() => state = state.copyWith(clearConflict: true);

  /// Validates and saves.
  Future<void> save() async {
    final current = state;
    final user = _session;
    if (user == null || current.saving) return;
    if (!current.isValid) {
      state = current.copyWith(showErrors: true);
      return;
    }
    state = current.copyWith(saving: true, clearError: true);
    final existing = _existing;
    final (ownerId, veterinarianId) = existing != null
        ? (existing.ownerId, existing.veterinarianId)
        : ActivityScope.ownership(user.role, user.userId, current.clientId);
    final draft = ActivityDraft(
      ownerId: ownerId,
      veterinarianId: veterinarianId,
      title: current.title.trim(),
      type: current.type,
      date: current.date,
      priority: current.priority,
      status: current.status,
      baseVersion: _baseVersion,
    );
    final repository = ref.read(activitiesRepositoryProvider);
    try {
      final outcome = activityId == null
          ? switch (await repository.create(draft)) {
              Created() => ActivitySaveOutcome.saved,
              Queued() => ActivitySaveOutcome.queued,
            }
          : await repository
                .update(activityId!, draft)
                .then((_) => ActivitySaveOutcome.saved);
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
}
