// Feature context: sign-up form (US-004).

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/designsystem/components.dart';
import '../../core/i18n/error_messages.dart';
import '../../core/i18n/language_menu.dart';
import '../../core/session/user_session.dart';
import '../../l10n/app_localizations.dart';
import 'sign_up_controller.dart';

/// Account creation for ranchers and veterinarians, with the language menu.
class SignUpScreen extends ConsumerStatefulWidget {
  const SignUpScreen({super.key});

  @override
  ConsumerState<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends ConsumerState<SignUpScreen> {
  bool _passwordVisible = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final state = ref.watch(signUpControllerProvider);
    final controller = ref.read(signUpControllerProvider.notifier);
    final required = l10n.errorFieldRequired;
    final error = state.error;

    return Scaffold(
      appBar: AppBar(actions: const [LanguageMenu()]),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: AniTecPanel(
                padding: const EdgeInsets.all(20),
                child: AutofillGroup(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 14,
                    children: [
                      Text(
                        l10n.authSignUpTitle,
                        style: theme.textTheme.titleLarge,
                      ),
                      Text(
                        l10n.authSignUpSubtitle,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        l10n.authRoleLabel,
                        style: theme.textTheme.labelLarge,
                      ),
                      SegmentedButton<UserRole>(
                        key: const Key('role'),
                        showSelectedIcon: false,
                        segments: [
                          ButtonSegment(
                            value: UserRole.rancher,
                            label: Text(l10n.roleRancher),
                          ),
                          ButtonSegment(
                            value: UserRole.veterinarian,
                            label: Text(l10n.roleVeterinarian),
                          ),
                        ],
                        selected: {state.role},
                        onSelectionChanged: state.loading
                            ? null
                            : (roles) => controller.onRoleChange(roles.single),
                      ),
                      TextField(
                        key: const Key('fullName'),
                        onChanged: controller.onFullNameChange,
                        enabled: !state.loading,
                        autofillHints: const [AutofillHints.name],
                        textInputAction: TextInputAction.next,
                        decoration: InputDecoration(
                          labelText: l10n.authFullName,
                          errorText: state.fullNameMissing ? required : null,
                        ),
                      ),
                      TextField(
                        key: const Key('username'),
                        onChanged: controller.onUsernameChange,
                        enabled: !state.loading,
                        autofillHints: const [AutofillHints.newUsername],
                        textInputAction: TextInputAction.next,
                        decoration: InputDecoration(
                          labelText: l10n.authUsername,
                          errorText: state.usernameMissing ? required : null,
                        ),
                      ),
                      TextField(
                        key: const Key('email'),
                        onChanged: controller.onEmailChange,
                        enabled: !state.loading,
                        keyboardType: TextInputType.emailAddress,
                        autofillHints: const [AutofillHints.email],
                        textInputAction: TextInputAction.next,
                        decoration: InputDecoration(
                          labelText: l10n.authEmailOptional,
                          errorText: state.emailInvalid
                              ? l10n.authEmailInvalid
                              : null,
                        ),
                      ),
                      TextField(
                        key: const Key('password'),
                        onChanged: controller.onPasswordChange,
                        enabled: !state.loading,
                        obscureText: !_passwordVisible,
                        autofillHints: const [AutofillHints.newPassword],
                        textInputAction: TextInputAction.next,
                        decoration: InputDecoration(
                          labelText: l10n.authPassword,
                          errorText: state.passwordMissing ? required : null,
                          suffixIcon: IconButton(
                            tooltip: _passwordVisible
                                ? l10n.commonHidePassword
                                : l10n.commonShowPassword,
                            icon: Icon(
                              _passwordVisible
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                            ),
                            onPressed: () => setState(
                              () => _passwordVisible = !_passwordVisible,
                            ),
                          ),
                        ),
                      ),
                      TextField(
                        key: const Key('confirmPassword'),
                        onChanged: controller.onConfirmPasswordChange,
                        enabled: !state.loading,
                        obscureText: !_passwordVisible,
                        textInputAction: TextInputAction.done,
                        decoration: InputDecoration(
                          labelText: l10n.authConfirmPassword,
                          errorText: state.passwordsDiffer
                              ? l10n.authPasswordsDontMatch
                              : null,
                        ),
                      ),
                      Row(
                        children: [
                          Checkbox(
                            key: const Key('terms'),
                            semanticLabel: l10n.authAcceptTerms,
                            value: state.termsAccepted,
                            onChanged: state.loading
                                ? null
                                : (value) =>
                                      controller.onTermsChange(value ?? false),
                          ),
                          Expanded(
                            child: TextButton(
                              onPressed: () => context.push('/terms'),
                              style: TextButton.styleFrom(
                                alignment: Alignment.centerLeft,
                              ),
                              child: Text(l10n.authAcceptTerms),
                            ),
                          ),
                        ],
                      ),
                      if (state.termsMissing)
                        ErrorMessage(l10n.authTermsRequired),
                      if (error != null)
                        ErrorMessage(appErrorMessage(l10n, error)),
                      FilledButton.icon(
                        onPressed: state.loading ? null : controller.submit,
                        icon: state.loading
                            ? const SizedBox.square(
                                dimension: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.person_add),
                        label: Text(l10n.authSignUpAction),
                      ),
                      TextButton(
                        onPressed: state.loading
                            ? null
                            : () => context.go('/sign-in'),
                        child: Text(l10n.authHaveAccount),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
