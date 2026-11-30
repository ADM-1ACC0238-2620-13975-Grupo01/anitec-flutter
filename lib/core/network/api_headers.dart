// Sync contract headers: stable idempotency keys prevent duplicate creates and If-Match protects edits.

import 'package:dio/dio.dart';
import 'package:uuid/uuid.dart';

/// A new value for the `Idempotency-Key` header. It is made once for each operation, before its first
/// try, and sent again unchanged on every retry, so the server can tell a repeated request from a
/// new one (TS-007).
String newIdempotencyKey() => const Uuid().v4();

/// The value of `If-Match` for an edit based on [version], or null when the version is not known.
String? ifMatchOf(int? version) => version == null ? null : '"$version"';

/// Dio options for the headers of the sync contract.
abstract final class ApiHeaders {
  /// Options that send [key] as `Idempotency-Key`.
  static Options idempotent(String key) =>
      Options(headers: {'Idempotency-Key': key});

  /// Options that send `If-Match` for an edit or delete based on [version]; plain options when the
  /// version is unknown (last write wins, as before).
  static Options ifMatch(int? version) {
    final value = ifMatchOf(version);
    return Options(headers: {'If-Match': ?value});
  }
}
