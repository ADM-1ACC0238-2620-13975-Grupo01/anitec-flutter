// Feature context: what the user sees after coming back from the Stripe checkout.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/i18n/error_messages.dart';
import '../../l10n/app_localizations.dart';
import '../domain/subscriptions.dart';
import '../subscriptions_paths.dart';
import 'checkout_result_controller.dart';

/// Shown when the browser sends the user back from the Stripe checkout: confirms the payment with the
/// server, or says that it was cancelled.
class CheckoutResultScreen extends ConsumerWidget {
  const CheckoutResultScreen({super.key, required this.checkout});

  final CheckoutReturn checkout;

  /// Back to the plan list, replacing the result so the back arrow does not return to it.
  void _done(BuildContext context) {
    final router = GoRouter.of(context);
    final matches = router.routerDelegate.currentConfiguration.matches;
    final below = matches.length >= 2 ? matches[matches.length - 2] : null;
    if (below?.matchedLocation == SubscriptionsPaths.subscriptions) {
      router.pop();
    } else {
      router.pushReplacement(SubscriptionsPaths.subscriptions);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final phase = ref.watch(checkoutResultControllerProvider(checkout));
    final controller = ref.read(
      checkoutResultControllerProvider(checkout).notifier,
    );
    void done() => _done(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.subscriptionsResultTitle)),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: switch (phase) {
              CheckoutConfirming() => Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 16,
                children: [
                  const CircularProgressIndicator(),
                  Text(
                    l10n.subscriptionsResultConfirming,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
              CheckoutConfirmed(:final planName) => _Message(
                icon: Icons.check_circle,
                title: l10n.subscriptionsResultSuccess,
                body: planName == null
                    ? l10n.subscriptionsResultSuccessBodyGeneric
                    : l10n.subscriptionsResultSuccessBody(planName),
                actionLabel: l10n.subscriptionsResultDone,
                onAction: done,
              ),
              CheckoutNotPaid() => _Message(
                icon: Icons.info,
                title: l10n.subscriptionsResultCancelled,
                body: l10n.subscriptionsResultCancelledBody,
                actionLabel: l10n.subscriptionsResultDone,
                onAction: done,
              ),
              CheckoutUnidentified() => _Failure(
                message: l10n.subscriptionsResultMissing,
                onDone: done,
              ),
              CheckoutPending() => _Failure(
                message: l10n.subscriptionsResultNotCompleted,
                onRetry: controller.retry,
                onDone: done,
              ),
              CheckoutFailed(:final error) => _Failure(
                message: appErrorMessage(l10n, error),
                onRetry: controller.retry,
                onDone: done,
              ),
            },
          ),
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({
    required this.icon,
    required this.title,
    required this.body,
    required this.actionLabel,
    required this.onAction,
  });

  final IconData icon;
  final String title;
  final String body;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 12,
      children: [
        Icon(icon, size: 40, color: theme.colorScheme.primary),
        MergeSemantics(
          child: Column(
            children: [
              Text(
                title,
                style: theme.textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              Text(
                body,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        FilledButton(onPressed: onAction, child: Text(actionLabel)),
      ],
    );
  }
}

class _Failure extends StatelessWidget {
  const _Failure({required this.message, required this.onDone, this.onRetry});

  final String message;
  final VoidCallback onDone;

  /// Null when trying again cannot help, as when the link had no payment id.
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 12,
      children: [
        Text(
          message,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.error,
          ),
        ),
        if (onRetry != null)
          FilledButton(
            onPressed: onRetry,
            child: Text(l10n.subscriptionsResultRetry),
          ),
        OutlinedButton(
          onPressed: onDone,
          child: Text(l10n.subscriptionsResultDone),
        ),
      ],
    );
  }
}
