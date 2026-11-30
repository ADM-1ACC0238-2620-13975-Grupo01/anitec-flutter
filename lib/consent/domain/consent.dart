// Consent state machine: only accepted veterinarian links grant access; unknown states remain closed by default.

/// State of a veterinarian's request, as the API names it. Only [accepted] gives access.
/// A request starts as [pending]; the rancher accepts or rejects it, and can later revoke an accepted one.
enum LinkStatus {
  pending('Pending'),
  accepted('Accepted'),
  rejected('Rejected'),
  revoked('Revoked'),

  /// A state this version of the app does not know; it is shown as closed, never as access.
  unknown('');

  const LinkStatus(this.apiValue);

  /// Text the API sends and expects.
  final String apiValue;

  /// State for an API value, ignoring case.
  static LinkStatus parse(String value) {
    for (final status in values) {
      if (status != unknown &&
          status.apiValue.toLowerCase() == value.trim().toLowerCase()) {
        return status;
      }
    }
    return unknown;
  }
}

/// A veterinarian who asked a rancher for access, or has it. [requestedAt] is the server's ISO date-time.
class VeterinarianLink {
  const VeterinarianLink({
    required this.id,
    required this.veterinarianId,
    required this.status,
    this.veterinarianName = '',
    this.veterinarianUsername = '',
    this.requestedAt = '',
  });

  final int id;
  final int veterinarianId;
  final String veterinarianName;
  final String veterinarianUsername;
  final LinkStatus status;
  final String requestedAt;

  /// Name shown in lists; falls back to the username when the profile has no full name.
  String get displayName =>
      veterinarianName.trim().isEmpty ? veterinarianUsername : veterinarianName;

  /// The day of the request (`yyyy-MM-dd`).
  String get requestedDay =>
      requestedAt.length < 10 ? requestedAt : requestedAt.substring(0, 10);
}

/// The three groups of the consent screen.
extension VeterinarianLinks on List<VeterinarianLink> {
  /// Requests waiting for an answer, newest first.
  List<VeterinarianLink> get pending =>
      where((link) => link.status == LinkStatus.pending).toList()
        ..sort((a, b) => b.requestedAt.compareTo(a.requestedAt));

  /// Veterinarians who have access now, by name.
  List<VeterinarianLink> get withAccess =>
      where((link) => link.status == LinkStatus.accepted).toList()..sort(
        (a, b) =>
            a.displayName.toLowerCase().compareTo(b.displayName.toLowerCase()),
      );

  /// Requests that were rejected and accesses that were revoked, newest first.
  List<VeterinarianLink> get closed => where(
    (link) =>
        link.status != LinkStatus.pending && link.status != LinkStatus.accepted,
  ).toList()..sort((a, b) => b.requestedAt.compareTo(a.requestedAt));
}
