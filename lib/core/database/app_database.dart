// Disposable local source of truth: screens observe SQLite while refresh and sync reconcile server state.

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'tables.dart';

part 'app_database.g.dart';

/// SQLite cache of what the signed-in user may see, plus the queue of changes made offline.
///
/// The screens read from here and a refresh replaces the cached copy of the server data, keeping the
/// records created offline (negative ids) until they are sent. The cache is disposable: it is
/// deleted on sign-out and rebuilt from the API.
@DriftDatabase(
  tables: [
    Herds,
    Corrals,
    Animals,
    HealthEvents,
    Activities,
    FinancialRecords,
    Clients,
    Devices,
    PendingOperations,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// Opens the database file of the app.
  ///
  /// Two isolates use this file: the app and the background sync that WorkManager starts while the app
  /// is closed or opening. Two connections to one SQLite file fail with "database is locked" as soon
  /// as both write (the first start after an update did), and waiting does not help, so the isolates
  /// share one connection instead.
  factory AppDatabase.open() => AppDatabase(
    driftDatabase(
      name: 'anitec',
      native: const DriftNativeOptions(shareAcrossIsolates: true),
    ),
  );

  @override
  int get schemaVersion => 1;

  /// Deletes every cached row and the queue. Used when the session ends: nothing of one user may
  /// remain for the next one.
  Future<void> clearAll() => transaction(() async {
    for (final table in allTables) {
      await delete(table).go();
    }
  });
}

/// The app database. Tests replace it with an in-memory one.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase.open();
  ref.onDispose(database.close);
  return database;
});
