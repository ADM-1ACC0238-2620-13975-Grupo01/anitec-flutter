// Feature context: marks of the records that only exist on the device.

/// Records created without a connection get a negative local id until the server assigns the real one,
/// so "pending sync" needs no extra column: a cached record whose id is below zero still waits to be sent.
extension PendingSyncId on int {
  bool get isPendingSync => this < 0;
}
