// Feature context: core livestock domain entities.

import '../../core/session/user_session.dart';
import 'animal_status.dart';

/// A farm (the web UI calls it "Finca"). It groups corrals and animals.
class Herd {
  const Herd({
    required this.id,
    required this.name,
    required this.ownerId,
    this.location = '',
    this.owner = '',
    this.veterinarianId,
    this.mainType = '',
  });

  final int id;
  final String name;
  final String location;

  /// Display name of the owner, as the server stores it.
  final String owner;
  final int ownerId;

  /// Veterinarian the farm names, if any.
  final int? veterinarianId;
  final String mainType;
}

/// A corral of a farm; every animal lives in one.
class Corral {
  const Corral({required this.id, required this.name, required this.herdId});

  final int id;
  final String name;
  final int herdId;
}

/// An animal of a herd, with its health status.
class Animal {
  const Animal({
    required this.id,
    required this.name,
    required this.status,
    required this.herdId,
    this.tag = '',
    this.species = '',
    this.breed = '',
    this.gender = '',
    this.birthDate,
    this.weight = 0,
    this.corralId,
    this.source,
    this.ageRange,
    this.imageUrl,
    this.version = 1,
  });

  final int id;

  /// Ear tag or code printed in the QR; the scanner finds the animal by it.
  final String tag;
  final String name;
  final String species;
  final String breed;
  final String gender;

  /// ISO day (`yyyy-MM-dd`), if known.
  final String? birthDate;
  final double weight;

  /// Raw API text: the backend stores free text in mixed languages.
  final String status;
  final int herdId;
  final int? corralId;
  final String? source;
  final String? ageRange;

  /// Path of the uploaded photo, relative to the server root.
  final String? imageUrl;

  /// Version on the server; an edit sends it as `If-Match`.
  final int version;

  /// Status translated from the API text.
  AnimalStatus get healthStatus => AnimalStatus.fromApi(status);

  /// Archived animals are kept on the server but left out of the herd counters.
  bool get isArchived => healthStatus.isArchived;
}

/// Client-side visibility rules for livestock data.
///
/// The API returns every herd, corral and animal, so the client decides, as the Android app does:
/// a rancher sees the herds they own; a veterinarian sees the herds of the clients that accepted them
/// plus the herds that name them. Corrals and animals are then restricted to those herds.
abstract final class LivestockScope {
  /// Herds the signed-in user may see. [clientRancherIds] are the ranchers who accepted the veterinarian.
  static List<Herd> visibleHerds(
    UserRole role,
    int userId,
    Set<int> clientRancherIds,
    List<Herd> herds,
  ) => switch (role) {
    UserRole.rancher => herds.where((h) => h.ownerId == userId).toList(),
    UserRole.veterinarian =>
      herds
          .where(
            (h) =>
                clientRancherIds.contains(h.ownerId) ||
                h.veterinarianId == userId,
          )
          .toList(),
  };

  /// Corrals of the already filtered [herds].
  static List<Corral> visibleCorrals(List<Corral> corrals, List<Herd> herds) {
    final herdIds = {for (final herd in herds) herd.id};
    return corrals.where((corral) => herdIds.contains(corral.herdId)).toList();
  }

  /// Animals of the already filtered [herds].
  static List<Animal> visibleAnimals(List<Animal> animals, List<Herd> herds) {
    final herdIds = {for (final herd in herds) herd.id};
    return animals.where((animal) => herdIds.contains(animal.herdId)).toList();
  }
}
