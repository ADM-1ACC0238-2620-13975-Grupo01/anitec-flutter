import 'package:dio/dio.dart';

import '../../core/network/app_error.dart';
import '../../core/session/user_session.dart';
import '../domain/auth_repository.dart';

/// [AuthRepository] backed by the `authentication` endpoints of the API.
class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._dio);

  final Dio _dio;

  @override
  Future<void> signUp({
    required String username,
    required String password,
    required String fullName,
    required UserRole role,
    String? email,
  }) => guardApi(() async {
    try {
      await _dio.post<Object?>(
        'authentication/sign-up',
        data: {
          'username': username,
          'password': password,
          'fullName': fullName,
          'role': role.apiValue,
          'email': ?email,
        },
      );
    } on DioException catch (e) {
      // The server tells which field is taken only in its message, so this is the one place that reads it.
      if (e.response?.statusCode == 409) {
        final data = e.response?.data;
        final text = (data is Map ? data['message'] : data)
            .toString()
            .toLowerCase();
        throw AppException(
          text.contains('mail') || text.contains('correo')
              ? const EmailTakenError()
              : const UsernameTakenError(),
        );
      }
      rethrow;
    }
  });

  /// Signs in and builds the [UserSession]. Fails with [UnknownError] for a role the app does not know,
  /// and falls back to the username when the account has no full name.
  @override
  Future<UserSession> signIn(String username, String password) =>
      guardApi(() async {
        final response = await _dio.post<Map<String, dynamic>>(
          'authentication/sign-in',
          data: {'username': username, 'password': password},
        );
        final json = response.data!;
        final role = UserRole.fromApi(json['role'] as String?);
        if (role == null) {
          throw AppException(UnknownError('Unsupported role: ${json['role']}'));
        }
        final fullName = (json['fullName'] as String?) ?? '';
        return UserSession(
          userId: (json['id'] as num).toInt(),
          username: json['username'] as String,
          fullName: fullName.isEmpty ? json['username'] as String : fullName,
          role: role,
          token: json['token'] as String,
          email: json['email'] as String?,
        );
      });
}
