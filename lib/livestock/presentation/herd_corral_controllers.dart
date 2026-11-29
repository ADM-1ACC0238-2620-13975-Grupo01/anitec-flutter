// Feature context: state and saving of the farm and corral forms (US-013, US-045).

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/app_error.dart';
import '../../core/session/session_controller.dart';
import '../domain/livestock.dart';
import '../domain/livestock_drafts.dart';
import '../domain/animal_options.dart';
import '../livestock_providers.dart';

/// State of the farm form.
class HerdFormState {
  const HerdFormState({
    this.isEdit = false,
    this.loaded = true,
    this.name = '',
    this.location = '',
    this.mainType = LivestockOptions.defaultHerdType,
    this.owner = '',
    this.showErrors = false,
    this.saving = false,
    this.done = false,
    this.error,
  });

  final bool isEdit;

  /// False while the farm to edit is being read from the cache.
  final bool loaded;
  final String name;
  final String location;
  final String mainType;
  final String owner;
  final bool showErrors;
  final bool saving;

  /// Saved, or the farm to edit does not exist: the screen closes.
  final bool done;
  final AppError? error;

  bool get nameMissing => showErrors && name.trim().isEmpty;
  bool get locationMissing => showErrors && location.trim().isEmpty;
  bool get ownerMissing => showErrors && owner.trim().isEmpty;
  bool get isValid =>
      name.trim().isNotEmpty &&
      location.trim().isNotEmpty &&
      owner.trim().isNotEmpty;

  HerdFormState copyWith({
    bool? loaded,
    String? name,
    String? location,
    String? mainType,
    String? owner,
    bool? showErrors,
    bool? saving,
    bool? done,
    AppError? error,
    bool clearError = false,
  }) => HerdFormState(
    isEdit: isEdit,
    loaded: loaded ?? this.loaded,
    name: name ?? this.name,
    location: location ?? this.location,
    mainType: mainType ?? this.mainType,
    owner: owner ?? this.owner,
    showErrors: showErrors ?? this.showErrors,
    saving: saving ?? this.saving,
    done: done ?? this.done,
    error: clearError ? null : error ?? this.error,
  );
}

/// Form of a farm. The argument is the id of the farm to edit, or null to add one.
final herdFormControllerProvider = NotifierProvider.autoDispose
    .family<HerdFormController, HerdFormState, int?>(HerdFormController.new);

class HerdFormController extends Notifier<HerdFormState> {
  HerdFormController(this.herdId);

  final int? herdId;

  // Editing keeps the owner and the veterinarian the farm already has.
  Herd? _existing;

  SignedIn? get _signedIn {
    final session = ref.read(sessionControllerProvider);
    return session is SignedIn ? session : null;
  }

  @override
  HerdFormState build() {
    Future.microtask(_load);
    return HerdFormState(
      isEdit: herdId != null,
      loaded: herdId == null,
      owner: _signedIn?.session.fullName ?? '',
    );
  }

  Future<void> _load() async {
    final id = herdId;
    if (id == null) return;
    final herds = await ref
        .read(livestockRepositoryProvider)
        .watchHerds()
        .first;
    if (!ref.mounted) return;
    final herd = herds.where((h) => h.id == id).firstOrNull;
    if (herd == null) {
      state = state.copyWith(loaded: true, done: true);
      return;
    }
    _existing = herd;
    state = state.copyWith(
      loaded: true,
      name: herd.name,
      location: herd.location,
      mainType: herd.mainType,
      owner: herd.owner,
    );
  }

  void setName(String value) => state = state.copyWith(name: value);
  void setLocation(String value) => state = state.copyWith(location: value);
  void setMainType(String value) => state = state.copyWith(mainType: value);
  void setOwner(String value) => state = state.copyWith(owner: value);
  void clearError() => state = state.copyWith(clearError: true);

  Future<void> save() async {
    final current = state;
    final user = _signedIn?.session;
    if (current.saving || user == null) return;
    if (!current.isValid) {
      state = current.copyWith(showErrors: true);
      return;
    }
    state = current.copyWith(saving: true, clearError: true);
    final draft = HerdDraft(
      name: current.name.trim(),
      location: current.location.trim(),
      owner: current.owner.trim(),
      ownerId: _existing?.ownerId ?? user.userId,
      veterinarianId: _existing?.veterinarianId,
      mainType: current.mainType,
    );
    final repository = ref.read(livestockRepositoryProvider);
    try {
      if (herdId == null) {
        await repository.createHerd(draft);
      } else {
        await repository.updateHerd(herdId!, draft);
      }
      if (ref.mounted) state = state.copyWith(saving: false, done: true);
    } on AppException catch (e) {
      if (ref.mounted) state = state.copyWith(saving: false, error: e.error);
    }
  }
}

/// State of the corral form.
class CorralFormState {
  const CorralFormState({
    this.isEdit = false,
    this.loaded = true,
    this.name = '',
    this.herdId,
    this.herds = const [],
    this.showErrors = false,
    this.saving = false,
    this.done = false,
    this.error,
  });

  final bool isEdit;
  final bool loaded;
  final String name;
  final int? herdId;
  final List<Herd> herds;
  final bool showErrors;
  final bool saving;
  final bool done;
  final AppError? error;

  bool get nameMissing => showErrors && name.trim().isEmpty;
  bool get herdMissing => showErrors && herdId == null;
  bool get isValid => name.trim().isNotEmpty && herdId != null;

  CorralFormState copyWith({
    bool? loaded,
    String? name,
    int? herdId,
    List<Herd>? herds,
    bool? showErrors,
    bool? saving,
    bool? done,
    AppError? error,
    bool clearError = false,
  }) => CorralFormState(
    isEdit: isEdit,
    loaded: loaded ?? this.loaded,
    name: name ?? this.name,
    herdId: herdId ?? this.herdId,
    herds: herds ?? this.herds,
    showErrors: showErrors ?? this.showErrors,
    saving: saving ?? this.saving,
    done: done ?? this.done,
    error: clearError ? null : error ?? this.error,
  );
}

/// Form of a corral. The argument is the id of the corral to edit, or null to add one.
final corralFormControllerProvider = NotifierProvider.autoDispose
    .family<CorralFormController, CorralFormState, int?>(
      CorralFormController.new,
    );

class CorralFormController extends Notifier<CorralFormState> {
  CorralFormController(this.corralId);

  final int? corralId;

  @override
  CorralFormState build() {
    ref.listen(herdsProvider, (_, _) => _syncHerds());
    Future.microtask(() {
      _syncHerds();
      _load();
    });
    return CorralFormState(isEdit: corralId != null, loaded: corralId == null);
  }

  /// Offers the cached farms and, for a new corral, starts on the first one.
  void _syncHerds() {
    if (!ref.mounted) return;
    final herds = ref.read(herdsProvider).value ?? state.herds;
    state = state.copyWith(
      herds: herds,
      herdId: state.herdId ?? (corralId == null ? herds.firstOrNull?.id : null),
    );
  }

  Future<void> _load() async {
    final id = corralId;
    if (id == null) return;
    final corrals = await ref
        .read(livestockRepositoryProvider)
        .watchCorrals()
        .first;
    if (!ref.mounted) return;
    final corral = corrals.where((c) => c.id == id).firstOrNull;
    state = corral == null
        ? state.copyWith(loaded: true, done: true)
        : state.copyWith(
            loaded: true,
            name: corral.name,
            herdId: corral.herdId,
          );
  }

  void setName(String value) => state = state.copyWith(name: value);
  void setHerd(int value) => state = state.copyWith(herdId: value);
  void clearError() => state = state.copyWith(clearError: true);

  Future<void> save() async {
    final current = state;
    if (current.saving) return;
    if (!current.isValid) {
      state = current.copyWith(showErrors: true);
      return;
    }
    state = current.copyWith(saving: true, clearError: true);
    final draft = CorralDraft(
      name: current.name.trim(),
      herdId: current.herdId!,
    );
    final repository = ref.read(livestockRepositoryProvider);
    try {
      if (corralId == null) {
        await repository.createCorral(draft);
      } else {
        await repository.updateCorral(corralId!, draft);
      }
      if (ref.mounted) state = state.copyWith(saving: false, done: true);
    } on AppException catch (e) {
      if (ref.mounted) state = state.copyWith(saving: false, error: e.error);
    }
  }
}
