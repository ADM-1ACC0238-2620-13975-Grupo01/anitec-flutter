// Feature context: conversions of veterinarian clients between the API, the local database and the domain.

import 'package:drift/drift.dart';

import '../../core/database/app_database.dart';
import '../../core/network/json_reader.dart';
import '../domain/available_rancher.dart';
import '../domain/vet_client.dart';

/// Reads a client of `veterinarian/{id}/clients`.
VetClient vetClientFromJson(Map<String, dynamic> json) => VetClient(
  rancherId: json.intOf('rancherId'),
  rancherName: json.stringOf('rancherName'),
  status: json.stringOf('status'),
  herds: json.intOrNull('herds') ?? 0,
  animals: json.intOrNull('animals') ?? 0,
);

/// Reads a rancher of `veterinarian/{id}/available-ranchers`.
AvailableRancher availableRancherFromJson(Map<String, dynamic> json) =>
    AvailableRancher(
      id: json.intOf('id'),
      username: json.stringOf('username'),
      fullName: json.stringOf('fullName'),
      herds: json.intOrNull('herds') ?? 0,
      animals: json.intOrNull('animals') ?? 0,
    );

extension ClientRowMapper on ClientRow {
  VetClient toDomain() => VetClient(
    rancherId: rancherId,
    rancherName: rancherName,
    status: status,
    herds: herds,
    animals: animals,
  );
}

extension VetClientMapper on VetClient {
  ClientsCompanion toCompanion() => ClientsCompanion.insert(
    rancherId: Value(rancherId),
    rancherName: Value(rancherName),
    status: Value(status),
    herds: Value(herds),
    animals: Value(animals),
  );
}
