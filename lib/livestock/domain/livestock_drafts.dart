// Feature context: what a form sends to create or update livestock records.

/// Data to create or update a farm; the server assigns the id.
class HerdDraft {
  const HerdDraft({
    required this.name,
    required this.location,
    required this.owner,
    required this.ownerId,
    required this.mainType,
    this.veterinarianId,
  });

  final String name;
  final String location;
  final String owner;
  final int ownerId;
  final int? veterinarianId;
  final String mainType;

  /// Request body: every field, as the API requires.
  Map<String, dynamic> toJson() => {
    'name': name,
    'location': location,
    'owner': owner,
    'ownerId': ownerId,
    'veterinarianId': veterinarianId,
    'mainType': mainType,
  };
}

/// Data to create or update a corral.
class CorralDraft {
  const CorralDraft({required this.name, required this.herdId});

  final String name;
  final int herdId;

  Map<String, dynamic> toJson() => {'name': name, 'herdId': herdId};
}

/// Data to create or update an animal. [imageUrl] is the path the upload endpoint returned.
class AnimalDraft {
  const AnimalDraft({
    required this.tag,
    required this.name,
    required this.species,
    required this.breed,
    required this.gender,
    required this.weight,
    required this.status,
    required this.herdId,
    this.birthDate,
    this.corralId,
    this.source,
    this.ageRange,
    this.imageUrl,
  });

  final String tag;
  final String name;
  final String species;
  final String breed;
  final String gender;

  /// ISO day (`yyyy-MM-dd`), or null.
  final String? birthDate;
  final double weight;
  final String status;
  final int herdId;
  final int? corralId;
  final String? source;
  final String? ageRange;
  final String? imageUrl;

  /// Request body: every field, as the API requires. The same map is queued when the device is offline.
  Map<String, dynamic> toJson() => {
    'tag': tag,
    'name': name,
    'species': species,
    'breed': breed,
    'gender': gender,
    'birthDate': birthDate,
    'weight': weight,
    'status': status,
    'herdId': herdId,
    'corralId': corralId,
    'source': source,
    'ageRange': ageRange,
    'imageUrl': imageUrl,
  };
}

/// Registers [quantity] identical animals inside one corral; the server generates their codes. With a
/// [name] each animal is called `name-001`, `name-002`...; without one they take their code as name.
class AnimalBatchDraft {
  const AnimalBatchDraft({
    required this.species,
    required this.breed,
    required this.gender,
    required this.weight,
    required this.status,
    required this.herdId,
    required this.corralId,
    required this.quantity,
    this.birthDate,
    this.source,
    this.ageRange,
    this.imageUrl,
    this.name,
  });

  final String species;
  final String breed;
  final String gender;
  final String? birthDate;
  final double weight;
  final String status;
  final int herdId;
  final int corralId;
  final int quantity;
  final String? source;
  final String? ageRange;
  final String? imageUrl;
  final String? name;

  Map<String, dynamic> toJson() => {
    'species': species,
    'breed': breed,
    'gender': gender,
    'birthDate': birthDate,
    'weight': weight,
    'status': status,
    'herdId': herdId,
    'corralId': corralId,
    'quantity': quantity,
    'source': source,
    'ageRange': ageRange,
    'imageUrl': imageUrl,
    'name': name,
  };
}
