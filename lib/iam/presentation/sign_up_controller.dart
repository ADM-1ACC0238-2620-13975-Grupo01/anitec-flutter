// Feature context: sign-up form state and account creation (US-004).

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/app_error.dart';
import '../../core/session/session_controller.dart';
import '../../core/session/user_session.dart';
import '../iam_providers.dart';

/// Sign-up form state. Field errors show only after a submit attempt.
class SignUpState {
  const SignUpState({
    this.role = UserRole.rancher,
    this.fullName = '',
    this.username = '',
    this.email = '',
    this.password = '',
    this.confirmPassword = '',
    this.termsAccepted = false,
    this.showFieldErrors = false,
    this.loading = false,
    this.error,
  });

  final UserRole role;
  final String fullName;
  final String username;
  final String email;
  final String password;
  final String confirmPassword;
  final bool termsAccepted;
  final bool showFieldErrors;
  final bool loading;

  /// Why the last attempt failed; cleared when the user edits a field.
  final AppError? error;

  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  bool get fullNameMissing => showFieldErrors && fullName.trim().isEmpty;
  bool get usernameMissing => showFieldErrors && username.trim().isEmpty;
  bool get passwordMissing => showFieldErrors && password.isEmpty;

  /// The email is optional, but when given it must look like one.
  bool get emailInvalid =>
      showFieldErrors &&
      email.trim().isNotEmpty &&
      !_emailPattern.hasMatch(email.trim());
  bool get passwordsDiffer => showFieldErrors && confirmPassword != password;
  bool get termsMissing => showFieldErrors && !termsAccepted;

  /// True when every rule passes, whether or not the errors are shown yet.
  bool get isValid =>
      fullName.trim().isNotEmpty &&
      username.trim().isNotEmpty &&
      password.isNotEmpty &&
      confirmPassword == password &&
      termsAccepted &&
      (email.trim().isEmpty || _emailPattern.hasMatch(email.trim()));

  SignUpState copyWith({
    UserRole? role,
    String? fullName,
    String? username,
    String? email,
    String? password,
    String? confirmPassword,
    bool? termsAccepted,
    bool? showFieldErrors,
    bool? loading,
    AppError? error,
    bool clearError = false,
  }) => SignUpState(
    role: role ?? this.role,
    fullName: fullName ?? this.fullName,
    username: username ?? this.username,
    email: email ?? this.email,
    password: password ?? this.password,
    confirmPassword: confirmPassword ?? this.confirmPassword,
    termsAccepted: termsAccepted ?? this.termsAccepted,
    showFieldErrors: showFieldErrors ?? this.showFieldErrors,
    loading: loading ?? this.loading,
    error: clearError ? null : error ?? this.error,
  );
}

/// Sign-up form controller; disposed when the screen closes.
final signUpControllerProvider =
    NotifierProvider.autoDispose<SignUpController, SignUpState>(
      SignUpController.new,
    );

/// Holds the sign-up form, creates the account and signs the new user in.
class SignUpController extends Notifier<SignUpState> {
  @override
  SignUpState build() => const SignUpState();

  void onRoleChange(UserRole value) =>
      state = state.copyWith(role: value, clearError: true);
  void onFullNameChange(String value) =>
      state = state.copyWith(fullName: value, clearError: true);
  void onUsernameChange(String value) =>
      state = state.copyWith(username: value, clearError: true);
  void onEmailChange(String value) =>
      state = state.copyWith(email: value, clearError: true);
  void onPasswordChange(String value) =>
      state = state.copyWith(password: value, clearError: true);
  void onConfirmPasswordChange(String value) =>
      state = state.copyWith(confirmPassword: value, clearError: true);
  void onTermsChange(bool value) =>
      state = state.copyWith(termsAccepted: value, clearError: true);

  /// Validates the form, creates the account and signs in with it. The router leaves the screen when
  /// the session starts.
  Future<void> submit() async {
    final current = state;
    if (current.loading) return;
    if (!current.isValid) {
      state = current.copyWith(showFieldErrors: true);
      return;
    }
    state = current.copyWith(loading: true, clearError: true);
    try {
      final auth = ref.read(authRepositoryProvider);
      final username = current.username.trim();
      final email = current.email.trim();
      await auth.signUp(
        username: username,
        password: current.password,
        fullName: current.fullName.trim(),
        role: current.role,
        email: email.isEmpty ? null : email,
      );
      final session = await auth.signIn(username, current.password);
      if (!ref.mounted) return;
      await ref.read(sessionControllerProvider.notifier).start(session);
      if (ref.mounted) state = state.copyWith(loading: false);
    } on AppException catch (e) {
      if (!ref.mounted) return;
      state = state.copyWith(loading: false, error: e.error);
    }
  }
}
