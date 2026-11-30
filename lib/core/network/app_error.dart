import 'package:dio/dio.dart';

/// Failures the UI can react to.
///
/// Decided from the HTTP status (or the transport failure), never by parsing server text.
/// Keeping variants typed lets screens localize errors without depending on backend wording.
sealed class AppError {
  const AppError();
}

/// No connection, timeout or DNS failure.
final class NetworkError extends AppError {
  const NetworkError();
}

/// HTTP 401: missing, invalid or expired token.
final class UnauthorizedError extends AppError {
  const UnauthorizedError();
}

/// HTTP 403.
final class ForbiddenError extends AppError {
  const ForbiddenError();
}

/// HTTP 404.
final class NotFoundError extends AppError {
  const NotFoundError();
}

/// HTTP 409: duplicate resource.
final class ConflictError extends AppError {
  const ConflictError();
}

/// HTTP 409 on sign-up, because the email belongs to another account.
final class EmailTakenError extends AppError {
  const EmailTakenError();
}

/// HTTP 409 on sign-up, because the username belongs to another account.
final class UsernameTakenError extends AppError {
  const UsernameTakenError();
}

/// HTTP 412: the record changed on the server after the user opened it (US-032). Nothing was saved.
final class OutOfDateError extends AppError {
  const OutOfDateError({
    this.currentVersion,
    this.serverCopy,
    this.differences = const [],
  });

  /// Version the server holds now.
  final int? currentVersion;

  /// Copy of the record the server holds now, as the API sends it.
  final Map<String, dynamic>? serverCopy;

  /// Labelled fields that differ between the user's edit and [serverCopy].
  final List<FieldDifference> differences;

  OutOfDateError withDifferences(List<FieldDifference> differences) =>
      OutOfDateError(
        currentVersion: currentVersion,
        serverCopy: serverCopy,
        differences: differences,
      );
}

/// One field that differs between the edit the user made and the copy the server holds now.
class FieldDifference {
  const FieldDifference(this.key, this.mine, this.server);

  /// API name of the field, for example `weight`; the screen maps it to a localized label.
  final String key;
  final String mine;
  final String server;
}

/// HTTP 400: the server rejected the input. The sign-in endpoint also answers wrong credentials this way.
final class ValidationError extends AppError {
  const ValidationError();
}

/// HTTP 5xx.
final class ServerError extends AppError {
  const ServerError(this.code);

  /// HTTP status code returned by the server.
  final int code;
}

/// Unexpected client-side or unmapped failure.
final class UnknownError extends AppError {
  const UnknownError([this.message]);

  /// Technical detail for logs; never shown to the user.
  final String? message;
}

/// Carries an [AppError] across layer boundaries.
class AppException implements Exception {
  const AppException(this.error);

  final AppError error;

  @override
  String toString() => 'AppException($error)';
}

/// Runs an API call and converts every failure into an [AppException].
Future<T> guardApi<T>(Future<T> Function() block) async {
  try {
    return await block();
  } on AppException {
    rethrow;
  } on DioException catch (e) {
    throw AppException(_fromDio(e));
  } catch (e) {
    throw AppException(UnknownError(e.toString()));
  }
}

/// Reads the 412 body `{message, currentVersion, current}`; a body of another shape still gives the error.
AppError _outOfDate(Object? body) {
  if (body is! Map) return const OutOfDateError();
  final current = body['current'];
  return OutOfDateError(
    currentVersion: (body['currentVersion'] as num?)?.toInt(),
    serverCopy: current is Map ? current.cast<String, dynamic>() : null,
  );
}

/// Maps a Dio failure to an [AppError]: transport problems first, then the HTTP status.
AppError _fromDio(DioException e) {
  final status = e.response?.statusCode;
  if (status == null) {
    return switch (e.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.connectionError => const NetworkError(),
      _ => UnknownError(e.message),
    };
  }
  return switch (status) {
    400 => const ValidationError(),
    401 => const UnauthorizedError(),
    403 => const ForbiddenError(),
    404 => const NotFoundError(),
    409 => const ConflictError(),
    412 => _outOfDate(e.response?.data),
    >= 500 && <= 599 => ServerError(status),
    _ => UnknownError('HTTP $status'),
  };
}
