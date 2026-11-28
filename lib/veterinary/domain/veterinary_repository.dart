// Feature context: veterinarian clients data access contract.

import 'vet_client.dart';

/// Clients of the signed-in veterinarian, read from the local cache.
abstract interface class VeterinaryRepository {
  /// Cached clients with the state of each access request.
  Stream<List<VetClient>> watchClients();

  /// Replaces the cached clients. Ranchers have none. This runs before every other refresh, because
  /// what a veterinarian sees depends on who accepted them. Failures surface as `AppException`.
  Future<void> refresh();
}
