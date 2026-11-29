// Feature context: state of the veterinarian screens (refresh, selections and the add-client search).

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/app_error.dart';
import '../../core/session/session_controller.dart';
import '../../core/sync/sync_providers.dart';
import '../domain/available_rancher.dart';
import '../veterinary_providers.dart';

/// Whether the cache is being refreshed from the API, and why the last refresh failed.
class VetSyncState {
  const VetSyncState({
    this.refreshing = false,
    this.refreshedOnce = false,
    this.error,
  });

  final bool refreshing;

  /// True after a refresh succeeded: an empty cache says nothing before that, a failed first refresh must
  /// show the error, not a dashboard of zeros.
  final bool refreshedOnce;

  /// Why the last refresh failed; cleared when the next one starts.
  final AppError? error;
}

/// Refresh of everything a veterinarian sees. The home, patients and clients screens share it.
final vetSyncProvider = NotifierProvider<VetSyncController, VetSyncState>(
  VetSyncController.new,
);

/// Refreshes the cache from the API in dependency order (the clients first) and removes clients.
/// It starts a refresh when it is first read and again for each new session.
class VetSyncController extends Notifier<VetSyncState> {
  @override
  VetSyncState build() {
    // Another user must not inherit the state of the last one.
    ref.watch(sessionControllerProvider);
    Future.microtask(refresh);
    return const VetSyncState(refreshing: true);
  }

  /// A refresh that is already running is joined, not started again; the screens update by themselves
  /// when the cache changes.
  Future<void> refresh() async {
    if (!ref.mounted) return;
    state = VetSyncState(refreshedOnce: state.refreshedOnce, refreshing: true);
    try {
      await ref.read(dataRefresherProvider).refreshAll();
      if (!ref.mounted) return;
      state = const VetSyncState(refreshedOnce: true);
    } on AppException catch (e) {
      if (!ref.mounted) return;
      state = VetSyncState(refreshedOnce: state.refreshedOnce, error: e.error);
    }
  }

  /// Withdraws the request or removes the client. Returns null on success, or why it failed. The farms,
  /// animals and records of the client leave the scope, so everything is refreshed afterwards.
  Future<AppError?> removeClient(int rancherId) async {
    try {
      await ref.read(veterinaryRepositoryProvider).removeClient(rancherId);
    } on AppException catch (e) {
      return e.error;
    }
    await refresh();
    return null;
  }
}

/// Client chosen on the dashboard; null shows all of them.
final vetHomeClientProvider = NotifierProvider<VetHomeClient, int?>(
  VetHomeClient.new,
);

class VetHomeClient extends Notifier<int?> {
  @override
  int? build() {
    ref.watch(sessionControllerProvider);
    return null;
  }

  void select(int? rancherId) => state = rancherId;
}

/// What the patients tab shows: a client and a farm of that client, and a search text.
class PatientsFilter {
  const PatientsFilter({this.clientId, this.herdId, this.query = ''});

  /// Null shows the patients of all the clients.
  final int? clientId;

  /// Null shows all the farms of the client; only meaningful with a [clientId].
  final int? herdId;
  final String query;

  PatientsFilter copyWith({
    int? clientId,
    bool clearClient = false,
    int? herdId,
    bool clearHerd = false,
    String? query,
  }) => PatientsFilter(
    clientId: clearClient ? null : clientId ?? this.clientId,
    herdId: clearHerd ? null : herdId ?? this.herdId,
    query: query ?? this.query,
  );
}

/// Filter of the patients tab. It outlives the tab, so "View patients" of a client card can set it
/// before the tab is first built.
final patientsFilterProvider =
    NotifierProvider<PatientsFilterController, PatientsFilter>(
      PatientsFilterController.new,
    );

class PatientsFilterController extends Notifier<PatientsFilter> {
  @override
  PatientsFilter build() {
    ref.watch(sessionControllerProvider);
    return const PatientsFilter();
  }

  /// Changing the client resets the farm to "all farms".
  void selectClient(int? rancherId) =>
      state = PatientsFilter(clientId: rancherId, query: state.query);

  void selectHerd(int? herdId) =>
      state = state.copyWith(herdId: herdId, clearHerd: herdId == null);

  void search(String query) => state = state.copyWith(query: query);

  /// Shows the patients of one client with no other filter.
  void showClient(int rancherId) => state = PatientsFilter(clientId: rancherId);
}

/// Ranchers the veterinarian can still ask, with the search text and the request in flight.
class AddClientState {
  const AddClientState({
    this.ranchers = const [],
    this.query = '',
    this.loading = true,
    this.addingId,
    this.error,
  });

  final List<AvailableRancher> ranchers;
  final String query;
  final bool loading;

  /// Rancher whose request is being sent; every button waits for it.
  final int? addingId;

  /// Why the list could not be loaded.
  final AppError? error;

  List<AvailableRancher> get visible => searchRanchers(ranchers, query);

  AddClientState copyWith({
    List<AvailableRancher>? ranchers,
    String? query,
    bool? loading,
    int? addingId,
    bool clearAdding = false,
    AppError? error,
    bool clearError = false,
  }) => AddClientState(
    ranchers: ranchers ?? this.ranchers,
    query: query ?? this.query,
    loading: loading ?? this.loading,
    addingId: clearAdding ? null : addingId ?? this.addingId,
    error: clearError ? null : error ?? this.error,
  );
}

final addClientControllerProvider =
    NotifierProvider.autoDispose<AddClientController, AddClientState>(
      AddClientController.new,
    );

/// The list of ranchers to ask for access. Online-only: the rancher decides on the server.
class AddClientController extends Notifier<AddClientState> {
  @override
  AddClientState build() {
    Future.microtask(load);
    return const AddClientState();
  }

  Future<void> load() async {
    state = state.copyWith(loading: true, clearError: true);
    try {
      final ranchers = await ref
          .read(veterinaryRepositoryProvider)
          .availableRanchers();
      if (!ref.mounted) return;
      state = state.copyWith(ranchers: ranchers, loading: false);
    } on AppException catch (e) {
      if (!ref.mounted) return;
      state = state.copyWith(loading: false, error: e.error);
    }
  }

  void search(String query) => state = state.copyWith(query: query);

  /// Asks the rancher for access. Returns null on success, or why it failed. The request is pending until
  /// the rancher accepts, so nothing of theirs is visible yet; the rancher leaves the list.
  Future<AppError?> add(AvailableRancher rancher) async {
    if (state.addingId != null) return null;
    state = state.copyWith(addingId: rancher.id);
    try {
      await ref.read(veterinaryRepositoryProvider).addClient(rancher.id);
    } on AppException catch (e) {
      if (ref.mounted) state = state.copyWith(clearAdding: true);
      return e.error;
    }
    if (ref.mounted) {
      state = state.copyWith(
        clearAdding: true,
        ranchers: [
          for (final r in state.ranchers)
            if (r.id != rancher.id) r,
        ],
      );
    }
    return null;
  }
}
