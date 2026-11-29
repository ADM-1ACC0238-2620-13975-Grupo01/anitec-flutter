// Feature context: livestock data access contract.

import '../../core/outbox/offline_create.dart';
import 'livestock.dart';
import 'livestock_drafts.dart';

/// Livestock the signed-in user may see, read from the local cache and kept fresh from the API.
///
/// Writes other than creating an animal need a connection: without one they fail with
/// `AppException(NetworkError)`. After each success the answer is written into the cache, so the streams
/// update by themselves.
abstract interface class LivestockRepository {
  /// Cached farms, updated after every refresh or change.
  Stream<List<Herd>> watchHerds();

  /// Cached corrals.
  Stream<List<Corral>> watchCorrals();

  /// Cached animals, including the ones created offline (negative ids).
  Stream<List<Animal>> watchAnimals();

  /// Replaces the cached farms, corrals and animals with the ones the user may see. A veterinarian's
  /// clients must be refreshed first. Failures surface as `AppException`.
  Future<void> refresh();

  // --- farms ---

  Future<Herd> createHerd(HerdDraft draft);
  Future<Herd> updateHerd(int id, HerdDraft draft);
  Future<void> deleteHerd(int id);

  // --- corrals ---

  Future<Corral> createCorral(CorralDraft draft);
  Future<Corral> updateCorral(int id, CorralDraft draft);

  /// Deletes the corral; its cached animals are left without a corral.
  Future<void> deleteCorral(int id);

  // --- animals ---

  /// Creates an animal. Without a connection it is queued and cached under a negative id.
  Future<CreateResult<Animal>> createAnimal(AnimalDraft draft);

  /// Updates an animal that was at [baseVersion] when the edit started (`If-Match`). A 412 comes back as
  /// an `OutOfDateError` with the differences, and the server's copy is cached.
  Future<Animal> updateAnimal(int id, AnimalDraft draft, int baseVersion);

  /// Deletes an animal that was at [version]; a 412 comes back as an `OutOfDateError`.
  Future<void> deleteAnimal(int id, int version);

  /// Registers several identical animals in one request.
  Future<List<Animal>> createAnimalBatch(AnimalBatchDraft draft);

  /// Sets the status of one animal that was at [version].
  Future<Animal> updateAnimalStatus(int id, String status, int version);

  /// Sets the same status on several animals.
  Future<List<Animal>> updateAnimalsStatus(List<int> ids, String status);

  Future<void> deleteAnimals(List<int> ids);

  /// Uploads a photo (already resized) and returns its path, relative to the server root.
  Future<String> uploadAnimalImage(
    List<int> bytes, {
    String filename = 'animal.jpg',
  });
}
