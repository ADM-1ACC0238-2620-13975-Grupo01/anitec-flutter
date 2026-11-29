// Feature context: state of the health records list (US-014).

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/app_error.dart';
import '../../core/sync/sync_providers.dart';
import '../../livestock/domain/livestock.dart';
import '../../livestock/livestock_providers.dart';
import '../domain/health_event.dart';
import '../sanitary_providers.dart';

/// A health record with the name of its animal.
class HealthItem {
  const HealthItem(this.event, this.animalName);

  final HealthEvent event;

  /// Empty when the animal is not in the cache; the card then shows the animal id.
  final String animalName;
}

/// Cached health records, newest first.
final healthEventsProvider = StreamProvider.autoDispose<List<HealthEvent>>(
  (ref) => ref.watch(sanitaryRepositoryProvider).watchEvents(),
);

/// Cached animals, for the names on the cards, the filter and the form.
final healthAnimalsProvider = StreamProvider.autoDispose<List<Animal>>(
  (ref) => ref.watch(livestockRepositoryProvider).watchAnimals(),
);

/// Records joined with the names of their animals; loading until the records are read.
final healthItemsProvider = Provider.autoDispose<AsyncValue<List<HealthItem>>>((
  ref,
) {
  final events = ref.watch(healthEventsProvider);
  final names = {
    for (final animal in ref.watch(healthAnimalsProvider).value ?? const [])
      animal.id: animal.name,
  };
  return events.whenData(
    (list) => [
      for (final event in list) HealthItem(event, names[event.animalId] ?? ''),
    ],
  );
});

/// The type and animal chosen on the list; null means all.
class HealthFilters {
  const HealthFilters({this.type, this.animalId});

  final String? type;
  final int? animalId;

  bool get isActive => type != null || animalId != null;

  /// The records that pass both filters.
  List<HealthItem> apply(List<HealthItem> items) => [
    for (final item in items)
      if ((type == null || item.event.type == type) &&
          (animalId == null || item.event.animalId == animalId))
        item,
  ];
}

/// What the list shows besides the records: the filters and the state of the last refresh.
class HealthListState {
  const HealthListState({
    this.filters = const HealthFilters(),
    this.refreshing = false,
    this.error,
  });

  final HealthFilters filters;
  final bool refreshing;

  /// Why the last refresh failed; cleared when the next one starts.
  final AppError? error;

  HealthListState copyWith({
    HealthFilters? filters,
    bool? refreshing,
    AppError? error,
    bool clearError = false,
  }) => HealthListState(
    filters: filters ?? this.filters,
    refreshing: refreshing ?? this.refreshing,
    error: clearError ? null : error ?? this.error,
  );
}

/// Controller of the Health tab; the records themselves come from [healthItemsProvider].
final healthListControllerProvider =
    NotifierProvider.autoDispose<HealthListController, HealthListState>(
      HealthListController.new,
    );

class HealthListController extends Notifier<HealthListState> {
  @override
  HealthListState build() {
    Future.microtask(refresh);
    return const HealthListState(refreshing: true);
  }

  /// Refreshes the cache of every module in dependency order (records depend on the animals); the list
  /// updates itself when the cache changes. A refresh already running is joined.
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

  /// Shows only records of [type]; null shows every type.
  void onTypeSelected(String? type) => state = state.copyWith(
    filters: HealthFilters(type: type, animalId: state.filters.animalId),
  );

  /// Shows only records of [animalId]; null shows every animal.
  void onAnimalSelected(int? animalId) => state = state.copyWith(
    filters: HealthFilters(type: state.filters.type, animalId: animalId),
  );
}
