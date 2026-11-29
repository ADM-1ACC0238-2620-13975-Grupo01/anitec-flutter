// Feature context: consent data access contract of the rancher.

import 'consent.dart';

/// The rancher's side of the consent flow. Access is decided on the server, so nothing here is cached:
/// the screen always shows the server's answer and an action without a connection fails with a
/// `NetworkError`. Every failure surfaces as `AppException`.
abstract interface class ConsentRepository {
  /// Every request and link addressed to the signed-in rancher.
  Future<List<VeterinarianLink>> links();

  /// Grants the veterinarian access. A request that was already answered is a `ConflictError`.
  Future<void> accept(int linkId);

  /// Closes the request without granting access. A request that was already answered is a `ConflictError`.
  Future<void> reject(int linkId);

  /// Withdraws an active access. A veterinarian without active access is a `NotFoundError`.
  Future<void> revoke(int linkId);
}
