// Feature context: conversions of financial records between the API, the local database and the domain.

import 'package:drift/drift.dart';

import '../../core/database/app_database.dart';
import '../../core/network/json_reader.dart';
import '../domain/financial_record.dart';

/// Reads a record of the `financial-records` endpoint.
FinancialRecord financialRecordFromJson(Map<String, dynamic> json) =>
    FinancialRecord(
      id: json.intOf('id'),
      ownerId: json.intOf('ownerId'),
      type: json.stringOf('type'),
      category: json.stringOf('category'),
      amount: json.doubleOrNull('amount') ?? 0,
      date: json.stringOf('date'),
      description: json.stringOf('description'),
      version: json.intOrNull('version') ?? 1,
    );

extension FinancialRecordRowMapper on FinancialRecordRow {
  FinancialRecord toDomain() => FinancialRecord(
    id: id,
    ownerId: ownerId,
    type: type,
    category: category,
    amount: amount,
    date: date,
    description: description,
    version: version,
  );
}

extension FinancialRecordMapper on FinancialRecord {
  FinancialRecordsCompanion toCompanion() => FinancialRecordsCompanion.insert(
    id: Value(id),
    ownerId: ownerId,
    type: Value(type),
    category: Value(category),
    amount: Value(amount),
    date: Value(date),
    description: Value(description),
    version: Value(version),
  );
}
