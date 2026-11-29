// Feature context: veterinarian clients data access contract.

import 'available_rancher.dart';
import 'vet_client.dart';

/// Clients of the signed-in veterinarian, read from the local cache. Asking for access and removing a
/// client need a connection: the rancher decides on the server, so these never wait in the outbox.
abstract interface class VeterinaryRepository {
  /// Cached clients with the state of each access request.
  Stream<List<VetClient>> watchClients();

  /// Replaces the cached clients. Ranchers have none. This runs before every other refresh, because
  /// what a veterinarian sees depends on who accepted them. Failures surface as `AppException`.
  Future<void> refresh();

  /// Ranchers the veterinarian can still ask for access (no pending request, no active access).
  /// Failures surface as `AppException`.
  Future<List<AvailableRancher>> availableRanchers();

  /// Asks the rancher for access. The link starts as pending, so no data of the rancher is visible yet.
  /// The cached clients are refreshed with the new request. Failures surface as `AppException`.
  Future<void> addClient(int rancherId);

  /// Withdraws the request or the link with the rancher, whatever its state, and drops it from the
  /// cache. The caller refreshes the other modules, because the rancher's data leaves the scope.
  Future<void> removeClient(int rancherId);
}
