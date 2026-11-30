// Online-first creation boundary that reuses one idempotency key when a network failure falls back to the outbox.

import 'package:dio/dio.dart';

import '../network/api_headers.dart';
import '../network/app_error.dart';
import 'outbox.dart';

/// Result of [createOrQueue].
sealed class CreateResult<T> {
  const CreateResult();
}

/// The server created the record.
final class Created<T> extends CreateResult<T> {
  const Created(this.value);

  final T value;
}

/// There was no connection: the change waits in the outbox and the local copy has [localId] (negative).
final class Queued<T> extends CreateResult<T> {
  const Queued(this.localId);

  final int localId;
}

/// Creates a record with `POST [path]`, sending a fresh `Idempotency-Key`.
///
/// On success [parse] reads the answer and [cacheCreated] stores it. If the failure is a missing
/// connection, the same key is queued (so a try that did reach the server is not repeated), and
/// [cacheLocal] stores the local copy under the negative id returned by the queue. Any other failure
/// is rethrown as an `AppException`.
Future<CreateResult<T>> createOrQueue<T>({
  required Dio dio,
  required OutboxQueue queue,
  required String kind,
  required String path,
  required Map<String, dynamic> body,
  required T Function(Map<String, dynamic> json) parse,
  required Future<void> Function(T created) cacheCreated,
  required Future<void> Function(int localId, Map<String, dynamic> body)
  cacheLocal,
}) async {
  final key = newIdempotencyKey();
  try {
    final created = await guardApi(() async {
      final response = await dio.post<Map<String, dynamic>>(
        path,
        data: body,
        options: ApiHeaders.idempotent(key),
      );
      return parse(response.data!);
    });
    await cacheCreated(created);
    return Created(created);
  } on AppException catch (e) {
    if (e.error is! NetworkError) rethrow;
    final localId = await queue.enqueue(
      kind: kind,
      body: body,
      idempotencyKey: key,
    );
    await cacheLocal(localId, body);
    return Queued(localId);
  }
}
