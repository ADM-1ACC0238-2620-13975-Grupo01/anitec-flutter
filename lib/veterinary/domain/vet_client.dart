// Feature context: clients of a veterinarian and the state of their consent.

/// States of the access a rancher gives a veterinarian, as the API names them.
abstract final class ClientStatuses {
  static const pending = 'Pending';
  static const accepted = 'Accepted';
  static const rejected = 'Rejected';
  static const revoked = 'Revoked';
}

/// A rancher who is, or asked to be, a client of the signed-in veterinarian.
class VetClient {
  const VetClient({
    required this.rancherId,
    required this.rancherName,
    required this.status,
    this.herds = 0,
    this.animals = 0,
  });

  final int rancherId;
  final String rancherName;

  /// Raw API text; see [ClientStatuses].
  final String status;

  /// Totals of the rancher; the server sends 0 until the rancher accepts.
  final int herds;
  final int animals;

  /// Only an accepted client lets the veterinarian see their data.
  bool get isAccepted =>
      status.toLowerCase() == ClientStatuses.accepted.toLowerCase();

  bool get isPending =>
      status.toLowerCase() == ClientStatuses.pending.toLowerCase();
}

/// Rancher ids that gave access to the veterinarian; the scope of every other module starts here.
Set<int> acceptedRancherIds(Iterable<VetClient> clients) => {
  for (final client in clients)
    if (client.isAccepted) client.rancherId,
};
