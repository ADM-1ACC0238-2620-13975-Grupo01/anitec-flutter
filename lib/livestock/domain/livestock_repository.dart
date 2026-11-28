// Feature context: livestock data access contract.

import 'livestock.dart';

/// Livestock the signed-in user may see, read from the local cache and kept fresh from the API.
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
}
