// Normalizes raw codes, deep links, and tag query parameters before searching the local animal cache.

import '../../core/session/user_session.dart';
import '../../livestock/domain/livestock.dart';

/// Turns the text read from a QR code or barcode into one of the user's animals, by its tag.
abstract final class TagResolver {
  /// Texts worth matching against the tags: the whole code, and the part after the last `/` or `:` so
  /// that a code such as `https://host/animals/AN-001` or `anitec:animal:AN-001` still finds `AN-001`,
  /// and the value of a `tag=` parameter.
  static List<String> candidates(String raw) {
    final code = raw.trim();
    if (code.isEmpty) return const [];
    final tagIndex = code.indexOf('tag=');
    final fromQuery = tagIndex < 0
        ? ''
        : code.substring(tagIndex + 4).split('&').first;
    return <String>{
      for (final text in [
        code,
        code.substring(code.lastIndexOf('/') + 1),
        code.substring(code.lastIndexOf(':') + 1),
        fromQuery,
      ])
        if (text.trim().isNotEmpty) text.trim(),
    }.toList();
  }

  /// The animal whose tag matches [raw], ignoring case; the whole code wins over its parts.
  static Animal? resolve(String raw, List<Animal> animals) {
    for (final candidate in candidates(raw)) {
      for (final animal in animals) {
        if (animal.tag.toLowerCase() == candidate.toLowerCase()) return animal;
      }
    }
    return null;
  }
}

/// Where a found animal opens: the animal record for a rancher, the patient history for a veterinarian.
/// The screens belong to other modules, so these are their literal paths.
String scanDestination(UserRole role, int animalId) => switch (role) {
  UserRole.rancher => '/animal-detail/$animalId',
  UserRole.veterinarian => '/patient-history/$animalId',
};
