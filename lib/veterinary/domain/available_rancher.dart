// Feature context: ranchers a veterinarian can still ask for access.

/// A rancher the veterinarian could still add as a client.
class AvailableRancher {
  const AvailableRancher({
    required this.id,
    required this.username,
    this.fullName = '',
    this.herds = 0,
    this.animals = 0,
  });

  final int id;
  final String username;
  final String fullName;

  /// Totals of the rancher, as the server counts them.
  final int herds;
  final int animals;

  /// Name shown in lists; falls back to the username when the profile has no full name.
  String get displayName => fullName.trim().isEmpty ? username : fullName;
}

/// Case-insensitive substring match over the name and the username of the ranchers.
List<AvailableRancher> searchRanchers(
  List<AvailableRancher> ranchers,
  String query,
) {
  final term = query.trim().toLowerCase();
  if (term.isEmpty) return ranchers;
  return ranchers
      .where(
        (rancher) =>
            rancher.displayName.toLowerCase().contains(term) ||
            rancher.username.toLowerCase().contains(term),
      )
      .toList();
}

/// Up to two initials of a person's name, for avatars.
String initialsOf(String name) {
  final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
  final initials = words.take(2).map((w) => w.substring(0, 1).toUpperCase());
  final text = initials.join();
  return text.isEmpty ? '?' : text;
}
