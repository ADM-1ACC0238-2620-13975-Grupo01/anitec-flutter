import 'package:anitec_flutter/core/database/app_database.dart';
import 'package:anitec_flutter/core/network/api_client.dart';
import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

/// An empty in-memory database, closed when the test ends.
AppDatabase memoryDb() {
  final db = AppDatabase(NativeDatabase.memory());
  addTearDown(db.close);
  return db;
}

/// A client that talks to [adapter] instead of the network.
Dio fakeDio(FakeAdapter adapter) => createApiClient(
  baseUrl: 'http://localhost/api/v1/',
  readToken: () => 'token',
  onUnauthorized: () {},
  adapter: adapter,
);
