// Feature context: state and saving of the animal form: one animal, an edit, or a batch (US-009, US-010, US-011).

import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/app_error.dart';
import '../../core/outbox/offline_create.dart';
import '../data/animal_photo_picker.dart';
import '../domain/animal_options.dart';
import '../domain/animal_policies.dart';
import '../domain/animal_status.dart';
import '../domain/batch_naming.dart';
import '../domain/livestock.dart';
import '../domain/livestock_drafts.dart';
import '../livestock_providers.dart';

enum RegistrationMode { individual, bulk }

/// Messages of the form that are not a failure of the server.
enum AnimalFormNotice {
  photoUploadFailed,
  cameraDenied,
  cameraUnavailable,
  invalidPlacement,
}

/// How a save ended, so the screen can say it and close.
enum AnimalFormOutcome {
  /// The server has the animal (or the change).
  saved,

  /// There was no connection: the animal waits in the queue.
  queued,

  /// A batch was registered; see [AnimalFormState.batchCount].
  batchCreated,

  /// The user took the server's version: nothing more to save.
  useServer,
}

class AnimalFormState {
  const AnimalFormState({
    this.isEdit = false,
    this.loaded = true,
    this.mode = RegistrationMode.individual,
    this.tag = '',
    this.name = '',
    this.species = LivestockOptions.defaultSpecies,
    this.breed = '',
    this.gender = LivestockOptions.defaultGender,
    this.birthDate = '',
    this.weight = '0',
    this.status = 'Saludable',
    this.herdId,
    this.corralId,
    this.source,
    this.ageRange,
    this.quantity = '1',
    this.imageUrl,
    this.photo,
    this.uploading = false,
    this.herds = const [],
    this.corrals = const [],
    this.showErrors = false,
    this.saving = false,
    this.outcome,
    this.batchCount = 0,
    this.notice,
    this.error,
    this.conflict,
  });

  /// Editing an existing animal.
  final bool isEdit;

  /// False while the animal to edit is being read from the cache.
  final bool loaded;
  final RegistrationMode mode;
  final String tag;
  final String name;
  final String species;
  final String breed;
  final String gender;

  /// ISO day or empty.
  final String birthDate;
  final String weight;
  final String status;
  final int? herdId;
  final int? corralId;
  final String? source;
  final String? ageRange;
  final String quantity;

  /// Path the upload endpoint returned.
  final String? imageUrl;

  /// The photo just chosen, for the preview.
  final Uint8List? photo;
  final bool uploading;
  final List<Herd> herds;
  final List<Corral> corrals;
  final bool showErrors;
  final bool saving;
  final AnimalFormOutcome? outcome;
  final int batchCount;
  final AnimalFormNotice? notice;
  final AppError? error;

  /// Set when the server refused the save because the animal changed after the form opened.
  final OutOfDateError? conflict;

  bool get bulk => !isEdit && mode == RegistrationMode.bulk;

  List<Corral> get corralsOfHerd => [
    for (final corral in corrals)
      if (corral.herdId == herdId) corral,
  ];

  double? get weightValue {
    final value = double.tryParse(weight.trim().replaceAll(',', '.'));
    return value == null || value < 0 || value.isNaN || value.isInfinite
        ? null
        : value;
  }

  int? get quantityValue => int.tryParse(quantity.trim());

  bool get quantityValid =>
      quantityValue != null &&
      AnimalPlacementPolicy.isValidBatchSize(quantityValue!);

  /// First and last name a batch will get, such as `polloComercio-001` and `polloComercio-010`; null
  /// without a base name or a valid quantity.
  (String, String)? get batchNamePreview {
    final base = name.trim();
    if (!bulk || base.isEmpty || !quantityValid) return null;
    return (
      BatchNaming.nameFor(base, 1),
      BatchNaming.nameFor(base, quantityValue!),
    );
  }

  bool get tagMissing => showErrors && !bulk && tag.trim().isEmpty;
  bool get nameMissing => showErrors && !bulk && name.trim().isEmpty;
  bool get breedMissing => showErrors && breed.trim().isEmpty;
  bool get herdMissing => showErrors && herdId == null;
  bool get corralMissing => showErrors && corralId == null;
  bool get weightInvalid => showErrors && weightValue == null;
  bool get quantityInvalid => showErrors && bulk && !quantityValid;

  bool get isValid =>
      (bulk || (tag.trim().isNotEmpty && name.trim().isNotEmpty)) &&
      breed.trim().isNotEmpty &&
      herdId != null &&
      corralId != null &&
      weightValue != null &&
      (!bulk || quantityValid);

  AnimalFormState copyWith({
    bool? loaded,
    RegistrationMode? mode,
    String? tag,
    String? name,
    String? species,
    String? breed,
    String? gender,
    String? birthDate,
    String? weight,
    String? status,
    int? herdId,
    Object? corralId = _keep,
    Object? source = _keep,
    Object? ageRange = _keep,
    String? quantity,
    Object? imageUrl = _keep,
    Object? photo = _keep,
    bool? uploading,
    List<Herd>? herds,
    List<Corral>? corrals,
    bool? showErrors,
    bool? saving,
    AnimalFormOutcome? outcome,
    int? batchCount,
    bool clearMessages = false,
    AnimalFormNotice? notice,
    AppError? error,
    Object? conflict = _keep,
  }) => AnimalFormState(
    isEdit: isEdit,
    loaded: loaded ?? this.loaded,
    mode: mode ?? this.mode,
    tag: tag ?? this.tag,
    name: name ?? this.name,
    species: species ?? this.species,
    breed: breed ?? this.breed,
    gender: gender ?? this.gender,
    birthDate: birthDate ?? this.birthDate,
    weight: weight ?? this.weight,
    status: status ?? this.status,
    herdId: herdId ?? this.herdId,
    corralId: identical(corralId, _keep) ? this.corralId : corralId as int?,
    source: identical(source, _keep) ? this.source : source as String?,
    ageRange: identical(ageRange, _keep) ? this.ageRange : ageRange as String?,
    quantity: quantity ?? this.quantity,
    imageUrl: identical(imageUrl, _keep) ? this.imageUrl : imageUrl as String?,
    photo: identical(photo, _keep) ? this.photo : photo as Uint8List?,
    uploading: uploading ?? this.uploading,
    herds: herds ?? this.herds,
    corrals: corrals ?? this.corrals,
    showErrors: showErrors ?? this.showErrors,
    saving: saving ?? this.saving,
    outcome: outcome ?? this.outcome,
    batchCount: batchCount ?? this.batchCount,
    notice: clearMessages ? null : notice ?? this.notice,
    error: clearMessages ? null : error ?? this.error,
    conflict: identical(conflict, _keep)
        ? this.conflict
        : conflict as OutOfDateError?,
  );
}

const Object _keep = Object();

/// Form of one animal. The argument is the id of the animal to edit, or null to register a new one.
final animalFormControllerProvider = NotifierProvider.autoDispose
    .family<AnimalFormController, AnimalFormState, int?>(
      AnimalFormController.new,
    );

class AnimalFormController extends Notifier<AnimalFormState> {
  AnimalFormController(this.animalId);

  final int? animalId;

  /// Version of the animal when the form opened; an edit is sent against it.
  int _baseVersion = 1;

  @override
  AnimalFormState build() {
    ref.listen(herdsProvider, (_, _) => _syncLists());
    ref.listen(corralsProvider, (_, _) => _syncLists());
    Future.microtask(() {
      _syncLists();
      if (animalId != null) _loadAnimal(animalId!);
    });
    return AnimalFormState(isEdit: animalId != null, loaded: animalId == null);
  }

  /// Keeps the farm and corral choices in step with the cache, and picks the first farm and corral of a
  /// new animal, as the web does.
  void _syncLists() {
    if (!ref.mounted) return;
    final herds = ref.read(herdsProvider).value ?? state.herds;
    final corrals = ref.read(corralsProvider).value ?? state.corrals;
    var next = state.copyWith(herds: herds, corrals: corrals);
    if (!state.isEdit) {
      final herdId = next.herdId ?? herds.firstOrNull?.id;
      final corralId =
          next.corralId ??
          corrals.where((c) => c.herdId == herdId).firstOrNull?.id;
      next = next.copyWith(herdId: herdId, corralId: corralId);
    }
    state = next;
  }

  Future<void> _loadAnimal(int id) async {
    final animals = await ref
        .read(livestockRepositoryProvider)
        .watchAnimals()
        .first;
    if (!ref.mounted) return;
    final animal = animals.where((a) => a.id == id).firstOrNull;
    if (animal == null) {
      state = state.copyWith(
        loaded: true,
        outcome: AnimalFormOutcome.useServer,
      );
      return;
    }
    _baseVersion = animal.version;
    state = state.copyWith(
      loaded: true,
      tag: animal.tag,
      name: animal.name,
      species: animal.species,
      breed: animal.breed,
      gender: animal.gender,
      birthDate: animal.birthDate ?? '',
      weight: '${animal.weight}',
      status: animal.status,
      herdId: animal.herdId,
      corralId: animal.corralId,
      source: animal.source,
      ageRange: animal.ageRange,
      imageUrl: animal.imageUrl,
    );
  }

  void setMode(RegistrationMode value) => state = state.copyWith(mode: value);
  void setTag(String value) => state = state.copyWith(tag: value);
  void setName(String value) => state = state.copyWith(name: value);
  void setSpecies(String value) => state = state.copyWith(species: value);
  void setBreed(String value) => state = state.copyWith(breed: value);
  void setGender(String value) => state = state.copyWith(gender: value);
  void setBirthDate(String value) => state = state.copyWith(birthDate: value);
  void setWeight(String value) => state = state.copyWith(weight: value);
  void setStatus(String value) => state = state.copyWith(status: value);
  void setCorral(int? value) => state = state.copyWith(corralId: value);
  void setSource(String? value) => state = state.copyWith(source: value);
  void setAgeRange(String? value) => state = state.copyWith(ageRange: value);
  void setQuantity(String value) => state = state.copyWith(quantity: value);

  /// Changing the farm resets the corral to the first one of that farm.
  void setHerd(int herdId) => state = state.copyWith(
    herdId: herdId,
    corralId: state.corrals.where((c) => c.herdId == herdId).firstOrNull?.id,
  );

  void removePhoto() => state = state.copyWith(imageUrl: null, photo: null);

  void clearMessages() => state = state.copyWith(clearMessages: true);

  /// Gets a photo and uploads it at once; the server path is kept for the save.
  Future<void> pickPhoto(PhotoSource source) async {
    final pick = await ref.read(animalPhotoPickerProvider).pick(source);
    if (!ref.mounted) return;
    final bytes = pick.bytes;
    if (bytes == null) {
      state = switch (pick.failure) {
        PhotoPickFailure.cameraDenied => state.copyWith(
          notice: AnimalFormNotice.cameraDenied,
        ),
        PhotoPickFailure.cameraUnavailable => state.copyWith(
          notice: AnimalFormNotice.cameraUnavailable,
        ),
        _ => state,
      };
      return;
    }
    state = state.copyWith(photo: bytes, uploading: true);
    try {
      final url = await ref
          .read(livestockRepositoryProvider)
          .uploadAnimalImage(bytes);
      if (ref.mounted) state = state.copyWith(uploading: false, imageUrl: url);
    } on AppException {
      if (ref.mounted) {
        state = state.copyWith(
          uploading: false,
          photo: null,
          notice: AnimalFormNotice.photoUploadFailed,
        );
      }
    }
  }

  /// The user keeps their change over the version that appeared meanwhile: it is sent again against it.
  Future<void> keepMine() {
    final conflict = state.conflict;
    if (conflict == null) return Future.value();
    _baseVersion = conflict.currentVersion ?? _baseVersion;
    state = state.copyWith(conflict: null);
    return save();
  }

  /// The user takes the server's version: the cache already holds it, so the form just closes.
  void keepServer() => state = state.copyWith(
    conflict: null,
    outcome: AnimalFormOutcome.useServer,
  );

  /// The user goes back to the form with their change.
  void dismissConflict() => state = state.copyWith(conflict: null);

  Future<void> save() async {
    final current = state;
    if (current.saving || current.uploading) return;
    if (!current.isValid) {
      state = current.copyWith(showErrors: true);
      return;
    }
    if (!AnimalPlacementPolicy.isValidPlacement(
      current.herdId!,
      current.corralId,
      current.corrals,
    )) {
      state = current.copyWith(notice: AnimalFormNotice.invalidPlacement);
      return;
    }
    state = current.copyWith(saving: true, clearMessages: true);
    final repository = ref.read(livestockRepositoryProvider);
    try {
      if (current.bulk) {
        final created = await repository.createAnimalBatch(
          _batchDraft(current),
        );
        _finish(AnimalFormOutcome.batchCreated, count: created.length);
      } else if (animalId == null) {
        final result = await repository.createAnimal(_draft(current));
        _finish(
          result is Queued<Animal>
              ? AnimalFormOutcome.queued
              : AnimalFormOutcome.saved,
        );
      } else {
        await repository.updateAnimal(animalId!, _draft(current), _baseVersion);
        _finish(AnimalFormOutcome.saved);
      }
    } on AppException catch (e) {
      if (!ref.mounted) return;
      final error = e.error;
      state = state.copyWith(
        saving: false,
        error: error is OutOfDateError ? null : error,
        conflict: error is OutOfDateError ? error : null,
      );
    }
  }

  void _finish(AnimalFormOutcome outcome, {int count = 0}) {
    if (ref.mounted) {
      state = state.copyWith(
        saving: false,
        outcome: outcome,
        batchCount: count,
      );
    }
  }

  AnimalDraft _draft(AnimalFormState s) => AnimalDraft(
    tag: s.tag.trim(),
    name: s.name.trim(),
    species: s.species,
    breed: s.breed.trim(),
    gender: s.gender,
    birthDate: s.birthDate.isEmpty ? null : s.birthDate,
    weight: s.weightValue ?? 0,
    status: s.status,
    herdId: s.herdId!,
    corralId: s.corralId,
    source: s.source,
    ageRange: s.ageRange,
    imageUrl: s.imageUrl,
  );

  AnimalBatchDraft _batchDraft(AnimalFormState s) => AnimalBatchDraft(
    species: s.species,
    breed: s.breed.trim(),
    gender: s.gender,
    birthDate: s.birthDate.isEmpty ? null : s.birthDate,
    weight: s.weightValue ?? 0,
    status: s.status,
    herdId: s.herdId!,
    corralId: s.corralId!,
    quantity: s.quantityValue ?? 1,
    source: s.source,
    ageRange: s.ageRange,
    imageUrl: s.imageUrl,
    name: s.name.trim().isEmpty ? null : s.name.trim(),
  );
}

/// The statuses offered in the form: the four of the web, plus the stored one when it is something else
/// (an unknown or archived value stays selectable and survives the save).
List<String> statusChoices(String current) {
  final choices = [for (final s in AnimalStatus.selectable) s.apiValue];
  return LivestockOptions.withCurrent(choices, current);
}
