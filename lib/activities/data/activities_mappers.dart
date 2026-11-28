// Feature context: conversions of activities between the API, the local database and the domain.

import 'package:drift/drift.dart';

import '../../core/database/app_database.dart';
import '../../core/network/json_reader.dart';
import '../domain/activity.dart';

/// Builds an [Activity] from one item of the `farm-events` response.
Activity activityFromJson(Map<String, dynamic> json) => Activity(
  id: json.intOf('id'),
  ownerId: json.intOrNull('ownerId'),
  veterinarianId: json.intOrNull('veterinarianId'),
  title: json.stringOf('title'),
  type: json.stringOf('type'),
  date: json.stringOf('date'),
  priority: json.stringOf('priority'),
  status: json.stringOf('status'),
  version: json.intOrNull('version') ?? 1,
);

extension ActivityRowMapper on ActivityRow {
  Activity toDomain() => Activity(
    id: id,
    ownerId: ownerId,
    veterinarianId: veterinarianId,
    title: title,
    type: type,
    date: date,
    priority: priority,
    status: status,
    version: version,
  );
}

extension ActivityMapper on Activity {
  ActivitiesCompanion toCompanion() => ActivitiesCompanion.insert(
    id: Value(id),
    ownerId: Value(ownerId),
    veterinarianId: Value(veterinarianId),
    title: Value(title),
    type: Value(type),
    date: Value(date),
    priority: Value(priority),
    status: Value(status),
    version: Value(version),
  );
}
