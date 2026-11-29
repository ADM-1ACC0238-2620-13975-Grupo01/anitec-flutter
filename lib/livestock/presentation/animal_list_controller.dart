// Feature context: state of the animal list: filters, selection and bulk actions (US-008, US-012).

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/app_error.dart';
import '../../core/outbox/pending_sync.dart';
import '../../core/sync/sync_providers.dart';
import '../domain/animal_search.dart';
import '../domain/animal_status.dart';
import '../livestock_providers.dart';

/// What the list tells the user once an action is over.
enum AnimalListNotice { saved, archived, restored, deleted }

/// State of the animal list screen.
class AnimalListState {
  const AnimalListState({
    this.filters = const AnimalFilters(),
    this.showArchived = false,
    this.selectedIds = const {},
    this.refreshing = false,
    this.working = false,
    this.notice,
    this.error,
  });

  final AnimalFilters filters;

  /// True while the list shows the archived animals instead of the active ones.
  final bool showArchived;
  final Set<int> selectedIds;
  final bool refreshing;

  /// A bulk action is running.
  final bool working;
  final AnimalListNotice? notice;

  /// Why the last refresh or action failed.
  final AppError? error;

  bool get selectionMode => selectedIds.isNotEmpty;

  AnimalListState copyWith({
    AnimalFilters? filters,
    bool? showArchived,
    Set<int>? selectedIds,
    bool? refreshing,
    bool? working,
    AnimalListNotice? notice,
    AppError? error,
    bool clearMessage = false,
  }) => AnimalListState(
    filters: filters ?? this.filters,
    showArchived: showArchived ?? this.showArchived,
    selectedIds: selectedIds ?? this.selectedIds,
    refreshing: refreshing ?? this.refreshing,
    working: working ?? this.working,
    notice: clearMessage ? null : notice ?? this.notice,
    error: clearMessage ? null : error ?? this.error,
  );
}

final animalListControllerProvider =
    NotifierProvider.autoDispose<AnimalListController, AnimalListState>(
      AnimalListController.new,
    );

/// Controller of the Animals tab. It owns what the user chose (search, filters, selection) and runs the
/// bulk actions; the animals themselves come live from the cache.
class AnimalListController extends Notifier<AnimalListState> {
  @override
  AnimalListState build() {
    Future.microtask(refresh);
    return const AnimalListState();
  }

  /// Refreshes every cached module; the list updates itself when the cache changes.
  Future<void> refresh() async {
    if (!ref.mounted) return;
    state = state.copyWith(refreshing: true, clearMessage: true);
    try {
      await ref.read(dataRefresherProvider).refreshAll();
      if (ref.mounted) state = state.copyWith(refreshing: false);
    } on AppException catch (e) {
      if (ref.mounted) {
        state = state.copyWith(refreshing: false, error: e.error);
      }
    }
  }

  void setQuery(String value) =>
      state = state.copyWith(filters: state.filters.copyWith(query: value));

  /// Choosing another farm drops a corral filter that belongs to the previous one.
  void setHerd(int? herdId) => state = state.copyWith(
    filters: state.filters.copyWith(
      herdId: herdId,
      clearHerd: herdId == null,
      clearCorral: true,
    ),
  );

  void setCorral(int? corralId) => state = state.copyWith(
    filters: state.filters.copyWith(
      corralId: corralId,
      clearCorral: corralId == null,
    ),
  );

  void setSpecies(String? species) => state = state.copyWith(
    filters: state.filters.copyWith(
      species: species,
      clearSpecies: species == null,
    ),
  );

  void setStatus(AnimalStatus? status) => state = state.copyWith(
    filters: state.filters.copyWith(
      status: status,
      clearStatus: status == null,
    ),
  );

  /// Drops the farm, corral, species and status filters, and keeps the search text.
  void clearFilters() => state = state.copyWith(
    filters: AnimalFilters(query: state.filters.query),
  );

  /// Switches between the active animals and the archived ones; a selection made in one does not carry
  /// over to the other.
  void setShowArchived(bool value) =>
      state = state.copyWith(showArchived: value, selectedIds: {});

  /// Animals waiting to sync cannot be changed until the server knows them.
  void toggleSelection(int id) {
    if (id.isPendingSync) return;
    final next = {...state.selectedIds};
    if (!next.remove(id)) next.add(id);
    state = state.copyWith(selectedIds: next);
  }

  void selectAll(Iterable<int> ids) => state = state.copyWith(
    selectedIds: {
      for (final id in ids)
        if (!id.isPendingSync) id,
    },
  );

  void clearSelection() => state = state.copyWith(selectedIds: {});

  void clearMessage() => state = state.copyWith(clearMessage: true);

  Future<void> changeStatus(AnimalStatus status) => _bulk((ids) async {
    await ref
        .read(livestockRepositoryProvider)
        .updateAnimalsStatus(ids, status.apiValue);
    return status.isArchived
        ? AnimalListNotice.archived
        : state.showArchived
        ? AnimalListNotice.restored
        : AnimalListNotice.saved;
  });

  Future<void> archiveSelected() => changeStatus(AnimalStatus.archived);

  Future<void> deleteSelected() => _bulk((ids) async {
    await ref.read(livestockRepositoryProvider).deleteAnimals(ids);
    return AnimalListNotice.deleted;
  });

  Future<void> _bulk(
    Future<AnimalListNotice> Function(List<int> ids) action,
  ) async {
    final ids = state.selectedIds.toList();
    if (ids.isEmpty || state.working) return;
    state = state.copyWith(working: true, clearMessage: true);
    try {
      final notice = await action(ids);
      if (ref.mounted) {
        state = state.copyWith(working: false, selectedIds: {}, notice: notice);
      }
    } on AppException catch (e) {
      if (ref.mounted) state = state.copyWith(working: false, error: e.error);
    }
  }
}
