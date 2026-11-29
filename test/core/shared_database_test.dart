// Two isolates use the same database file: the app and the background sync (TS-007). Two separate
// connections fail with "database is locked" when both write, as the first start after an update did;
// `AppDatabase.open` makes them share one connection.

import 'dart:io';

import 'package:anitec_flutter/core/database/app_database.dart';
import 'package:drift/native.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory directory;

  setUp(() {
    directory = Directory.systemTemp.createTempSync('anitec_db');
    // Registered first, so it runs after the databases are closed; Windows refuses to delete open files.
    addTearDown(() {
      try {
        directory.deleteSync(recursive: true);
      } on FileSystemException {
        // A leftover temporary folder is harmless.
      }
    });
  });

  Future<void> writeFromBoth(AppDatabase app, AppDatabase background) async {
    await Future.wait([
      for (var i = 0; i < 20; i++)
        (i.isEven ? app : background).customStatement(
          "INSERT INTO herds (id, name, owner_id) VALUES ($i, 'h$i', 1)",
        ),
    ]);
  }

  test('separate connections to one file lock each other', () async {
    final file = File('${directory.path}/separate.sqlite');
    final app = AppDatabase(NativeDatabase.createInBackground(file));
    final background = AppDatabase(NativeDatabase.createInBackground(file));
    addTearDown(app.close);
    addTearDown(background.close);

    await expectLater(
      writeFromBoth(app, background),
      throwsA(isA<Exception>()),
    );
  });

  test('connections that share one do not lock each other', () async {
    final path = '${directory.path}/shared.sqlite';
    AppDatabase open() => AppDatabase(
      driftDatabase(
        name: 'shared',
        native: DriftNativeOptions(
          shareAcrossIsolates: true,
          databasePath: () async => path,
          tempDirectoryPath: () async => directory.path,
        ),
      ),
    );
    final app = open();
    final background = open();
    addTearDown(app.close);
    addTearDown(background.close);

    await writeFromBoth(app, background);

    expect((await app.select(app.herds).get()).length, 20);
  });
}
