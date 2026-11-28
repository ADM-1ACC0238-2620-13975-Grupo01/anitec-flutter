// Feature context: conversions of livestock data between the API, the local database and the domain.

import 'package:drift/drift.dart';

import '../../core/database/app_database.dart';
import '../../core/network/json_reader.dart';
import '../domain/livestock.dart';

/// Reads a herd of the `herds` endpoint.
Herd herdFromJson(Map<String, dynamic> json) => Herd(
  id: json.intOf('id'),
  name: json.stringOf('name'),
  location: json.stringOf('location'),
  owner: json.stringOf('owner'),
  ownerId: json.intOf('ownerId'),
  veterinarianId: json.intOrNull('veterinarianId'),
  mainType: json.stringOf('mainType'),
);

/// Reads a corral of the `corrals` endpoint.
Corral corralFromJson(Map<String, dynamic> json) => Corral(
  id: json.intOf('id'),
  name: json.stringOf('name'),
  herdId: json.intOf('herdId'),
);

/// Reads an animal of the `animals` endpoint, with the `version` the server holds.
Animal animalFromJson(Map<String, dynamic> json) => Animal(
  id: json.intOf('id'),
  tag: json.stringOf('tag'),
  name: json.stringOf('name'),
  species: json.stringOf('species'),
  breed: json.stringOf('breed'),
  gender: json.stringOf('gender'),
  birthDate: json.stringOrNull('birthDate'),
  weight: json.doubleOrNull('weight') ?? 0,
  status: json.stringOf('status'),
  herdId: json.intOf('herdId'),
  corralId: json.intOrNull('corralId'),
  source: json.stringOrNull('source'),
  ageRange: json.stringOrNull('ageRange'),
  imageUrl: json.stringOrNull('imageUrl'),
  version: json.intOrNull('version') ?? 1,
);

extension HerdRowMapper on HerdRow {
  Herd toDomain() => Herd(
    id: id,
    name: name,
    location: location,
    owner: owner,
    ownerId: ownerId,
    veterinarianId: veterinarianId,
    mainType: mainType,
  );
}

extension HerdMapper on Herd {
  HerdsCompanion toCompanion() => HerdsCompanion.insert(
    id: Value(id),
    name: name,
    location: Value(location),
    owner: Value(owner),
    ownerId: ownerId,
    veterinarianId: Value(veterinarianId),
    mainType: Value(mainType),
  );
}

extension CorralRowMapper on CorralRow {
  Corral toDomain() => Corral(id: id, name: name, herdId: herdId);
}

extension CorralMapper on Corral {
  CorralsCompanion toCompanion() =>
      CorralsCompanion.insert(id: Value(id), name: name, herdId: herdId);
}

extension AnimalRowMapper on AnimalRow {
  Animal toDomain() => Animal(
    id: id,
    tag: tag,
    name: name,
    species: species,
    breed: breed,
    gender: gender,
    birthDate: birthDate,
    weight: weight,
    status: status,
    herdId: herdId,
    corralId: corralId,
    source: source,
    ageRange: ageRange,
    imageUrl: imageUrl,
    version: version,
  );
}

extension AnimalMapper on Animal {
  AnimalsCompanion toCompanion() => AnimalsCompanion.insert(
    id: Value(id),
    tag: Value(tag),
    name: name,
    species: Value(species),
    breed: Value(breed),
    gender: Value(gender),
    birthDate: Value(birthDate),
    weight: Value(weight),
    status: Value(status),
    herdId: herdId,
    corralId: Value(corralId),
    source: Value(source),
    ageRange: Value(ageRange),
    imageUrl: Value(imageUrl),
    version: Value(version),
  );
}
