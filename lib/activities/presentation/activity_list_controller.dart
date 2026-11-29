// Feature context: state and actions of the activities list (US-025, US-026, US-028).

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/home/home_controller.dart';
import '../../core/network/app_error.dart';
import '../../core/sync/sync_providers.dart';
import '../activities_providers.dart';
import '../domain/activity.dart';

/// Cached activities in display order: upcoming first, then the finished or past ones.
final activitiesListProvider = StreamProvider.autoDispose<List<Activity>>(
  (ref) => ref
      .watch(activitiesRepositoryProvider)
      .watchActivities()
      .map((list) => sortedForDisplay(list, ref.read(clockProvider)())),
);

/// What the list shows besides the activities: the filter and the state of the last refresh.
class ActivityListState {
  const ActivityListState({
    this.filter = ActivityFilter.all,
    this.refreshing = false,
    this.error,
  });

  final ActivityFilter filter;
  final bool refreshing;

  /// Why the last refresh failed; cleared when the next one starts.
  final AppError? error;

  ActivityListState copyWith({
    ActivityFilter? filter,
    bool? refreshing,
    AppError? error,
    bool clearError = false,
  }) => ActivityListState(
    filter: filter ?? this.filter,
    refreshing: refreshing ?? this.refreshing,
    error: clearError ? null : error ?? this.error,
  );
}

/// What a change of an activity ended in.
sealed class ActivityChange {
  const ActivityChange();
}

/// The server accepted it.
final class ActivityChanged extends ActivityChange {
  const ActivityChanged();
}

/// The new date is in the past; nothing was sent.
final class ActivityDateInPast extends ActivityChange {
  const ActivityDateInPast();
}

/// The server or the connection refused it; the list is as it was.
final class ActivityChangeFailed extends ActivityChange {
  const ActivityChangeFailed(this.error);

  final AppError error;
}

/// Controller of the Activities tab; the activities come from [activitiesListProvider].
final activityListControllerProvider =
    NotifierProvider.autoDispose<ActivityListController, ActivityListState>(
      ActivityListController.new,
    );

class ActivityListController extends Notifier<ActivityListState> {
  @override
  ActivityListState build() {
    Future.microtask(refresh);
    return const ActivityListState(refreshing: true);
  }

  /// Refreshes the cache of every module in dependency order (a veterinarian's clients come first); the
  /// list updates itself when the cache changes. A refresh already running is joined.
  Future<void> refresh() async {
    if (!ref.mounted) return;
    state = state.copyWith(refreshing: true, clearError: true);
    try {
      await ref.read(dataRefresherProvider).refreshAll();
      if (ref.mounted) state = state.copyWith(refreshing: false);
    } on AppException catch (e) {
      if (!ref.mounted) return;
      state = state.copyWith(refreshing: false, error: e.error);
    }
  }

  void onFilterSelected(ActivityFilter filter) =>
      state = state.copyWith(filter: filter);

  /// The activity was attended: it is completed and keeps its date (US-028).
  Future<ActivityChange> markAttended(Activity activity) =>
      _change(activity, activity.toDraft(status: ActivityStatuses.completed));

  /// Moves the activity to [date] (US-028). A day in the past is refused without calling the server; the
  /// same day is a no-op. The reminder follows the cache, so it moves with the date.
  Future<ActivityChange> reschedule(Activity activity, String date) {
    if (!ActivityRules.canScheduleOn(date, ref.read(clockProvider)())) {
      return Future.value(const ActivityDateInPast());
    }
    if (date == activity.date) return Future.value(const ActivityChanged());
    return _change(activity, activity.toDraft(date: date));
  }

  /// Cancels the activity: it stays in the list as cancelled and gets no more reminders (US-026).
  Future<ActivityChange> cancel(Activity activity) =>
      _change(activity, activity.toDraft(status: ActivityStatuses.cancelled));

  /// Deletes the activity on the server and in the cache.
  Future<ActivityChange> delete(Activity activity) async {
    try {
      await ref
          .read(activitiesRepositoryProvider)
          .delete(activity.id, version: activity.version);
      return const ActivityChanged();
    } on AppException catch (e) {
      return ActivityChangeFailed(e.error);
    }
  }

  /// Saves a change of an existing activity against the version the user is looking at; a refused one
  /// leaves the list as it was (a 412 has already put the server's copy in the cache).
  Future<ActivityChange> _change(Activity activity, ActivityDraft draft) async {
    try {
      await ref.read(activitiesRepositoryProvider).update(activity.id, draft);
      return const ActivityChanged();
    } on AppException catch (e) {
      return ActivityChangeFailed(e.error);
    }
  }
}
