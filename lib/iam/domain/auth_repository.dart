import '../../core/session/user_session.dart';

abstract interface class AuthRepository {
  /// Signs in with `authentication/sign-in`. Nothing is persisted here: the caller decides whether the
  /// session may be used. Failures surface as `AppException`; wrong credentials are a `ValidationError`.
  Future<UserSession> signIn(String username, String password);

  /// Creates an account with `authentication/sign-up`. A 409 becomes an `EmailTakenError` or a
  /// `UsernameTakenError` depending on what the server says; any other failure surfaces as
  /// `AppException`.
  Future<void> signUp({
    required String username,
    required String password,
    required String fullName,
    required UserRole role,
    String? email,
  });
}
