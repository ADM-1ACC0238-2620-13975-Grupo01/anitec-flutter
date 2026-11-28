// Feature context: conversions of health records between the API, the local database and the domain.

import 'package:drift/drift.dart';

import '../../core/database/app_database.dart';
import '../../core/network/json_reader.dart';
import '../domain/health_event.dart';

/// Reads a health event; [HealthEvent.nextDueDate] stays null when the API omits it.
HealthEvent healthEventFromJson(Map<String, dynamic> json) => HealthEvent(
  id: json.intOf('id'),
  animalId: json.intOf('animalId'),
  type: json.stringOf('type'),
  date: json.stringOf('date'),
  description: json.stringOf('description'),
  veterinarian: json.stringOf('veterinarian'),
  diagnosis: json.stringOf('diagnosis'),
  treatment: json.stringOf('treatment'),
  prescription: json.stringOf('prescription'),
  followUp: json.stringOf('followUp'),
  nextDueDate: json.stringOrNull('nextDueDate'),
  version: json.intOrNull('version') ?? 1,
);

extension HealthEventRowMapper on HealthEventRow {
  HealthEvent toDomain() => HealthEvent(
    id: id,
    animalId: animalId,
    type: type,
    date: date,
    description: description,
    veterinarian: veterinarian,
    diagnosis: diagnosis,
    treatment: treatment,
    prescription: prescription,
    followUp: followUp,
    nextDueDate: nextDueDate,
    version: version,
  );
}

extension HealthEventMapper on HealthEvent {
  HealthEventsCompanion toCompanion() => HealthEventsCompanion.insert(
    id: Value(id),
    animalId: animalId,
    type: Value(type),
    date: Value(date),
    description: Value(description),
    veterinarian: Value(veterinarian),
    diagnosis: Value(diagnosis),
    treatment: Value(treatment),
    prescription: Value(prescription),
    followUp: Value(followUp),
    nextDueDate: Value(nextDueDate),
    version: Value(version),
  );
}
