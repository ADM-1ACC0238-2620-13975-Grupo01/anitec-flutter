// Feature context: home state coordination across modules.

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../activities/activities_providers.dart';
import '../../activities/domain/activity.dart';
import '../../core/network/app_error.dart';
import '../../core/sync/sync_providers.dart';
import '../../livestock/domain/livestock.dart';
import '../../livestock/livestock_providers.dart';
import '../../sanitary/domain/health_event.dart';
import '../../sanitary/sanitary_providers.dart';
import 'home_summary.dart';

/// Source of "today"; tests replace it.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// Dashboard state: the cached data, the selected farm and the refresh status.
class HomeState {
  const HomeState({
    this.data,
    this.selectedHerdId,
    this.refreshing = false,
    this.error,
  });

  /// Null until the first read of the cache.
  final HomeData? data;

  /// Farm shown on the dashboard; null shows all of them.
  final int? selectedHerdId;
  final bool refreshing;

  /// Why the last refresh failed; cleared when the next one starts.
  final AppError? error;

  /// Counters and recent records for the selected farm; null until the data loads.
  HomeSummary? get summary {
    final loaded = data;
    if (loaded == null) return null;
    return HomeSummary.of(loaded, selectedHerdId: selectedHerdId);
  }

  /// Creates a copy of this [HomeState] with the given fields replaced with new values.
  /// Supports clearing optional fields like [selectedHerdId] and [error] using explicit flags.
  HomeState copyWith({
    HomeData? data,
    int? selectedHerdId,
    bool clearSelectedHerd = false,
    bool? refreshing,
    AppError? error,
    bool clearError = false,
  }) => HomeState(
    data: data ?? this.data,
    selectedHerdId: clearSelectedHerd
        ? null
        : selectedHerdId ?? this.selectedHerdId,
    refreshing: refreshing ?? this.refreshing,
    error: clearError ? null : error ?? this.error,
  );
}

/// Dashboard controller; disposed when the screen closes.
final homeControllerProvider =
    NotifierProvider.autoDispose<HomeController, HomeState>(HomeController.new);

/// Dashboard of the rancher: counters and recent records for all farms or one selected farm. It reads
/// the local cache, so it shows data at once and offline, and refreshes the cache from the API.
class HomeController extends Notifier<HomeState> {
  List<Herd>? _herds;
  List<Animal>? _animals;
  List<HealthEvent>? _events;
  List<Activity>? _activities;
  bool _refreshedOnce = false;

  @override
  HomeState build() {
    final subscriptions = [
      ref.read(livestockRepositoryProvider).watchHerds().listen((value) {
        _herds = value;
        _publish();
      }),
      ref.read(livestockRepositoryProvider).watchAnimals().listen((value) {
        _animals = value;
        _publish();
      }),
      ref.read(sanitaryRepositoryProvider).watchEvents().listen((value) {
        _events = value;
        _publish();
      }),
      ref.read(activitiesRepositoryProvider).watchActivities().listen((value) {
        _activities = value;
        _publish();
      }),
    ];
    ref.onDispose(() {
      for (final subscription in subscriptions) {
        subscription.cancel();
      }
    });
    Future.microtask(refresh);
    return const HomeState(refreshing: true);
  }

  /// Shows the cache once the four lists were read.
  void _publish() {
    if (!ref.mounted) return;
    final herds = _herds;
    final animals = _animals;
    final events = _events;
    final activities = _activities;
    if (herds == null ||
        animals == null ||
        events == null ||
        activities == null) {
      return;
    }
    // An empty cache says nothing until a refresh succeeds: a failed first refresh must show the error
    // screen, not a dashboard of zeros.
    final hasContent =
        herds.isNotEmpty ||
        animals.isNotEmpty ||
        events.isNotEmpty ||
        activities.isNotEmpty;
    if (!hasContent && !_refreshedOnce) return;
    state = state.copyWith(
      data: HomeData.fromCache(
        herds: herds,
        animals: animals,
        events: events,
        activities: activities,
        today: ref.read(clockProvider)(),
      ),
    );
  }

  /// Refreshes the cache from the API; the screen updates itself when the cache changes. A refresh that
  /// is already running is joined, not started again.
  Future<void> refresh() async {
    if (!ref.mounted) return;
    state = state.copyWith(refreshing: true, clearError: true);
    try {
      await ref.read(dataRefresherProvider).refreshAll();
      if (!ref.mounted) return;
      _refreshedOnce = true;
      state = state.copyWith(refreshing: false);
      _publish();
    } on AppException catch (e) {
      if (!ref.mounted) return;
      state = state.copyWith(refreshing: false, error: e.error);
    }
  }

  /// Shows one farm on the dashboard, or all of them when [herdId] is null.
  void onHerdSelected(int? herdId) => state = herdId == null
      ? state.copyWith(clearSelectedHerd: true)
      : state.copyWith(selectedHerdId: herdId);
}
