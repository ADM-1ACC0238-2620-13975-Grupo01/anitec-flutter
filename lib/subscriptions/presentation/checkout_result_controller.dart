// Feature context: confirms a finished Stripe checkout with the server and reports the outcome.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/app_error.dart';
import '../domain/subscriptions.dart';
import '../subscriptions_providers.dart';
import 'subscriptions_controller.dart';

/// What the screen after the checkout shows.
sealed class CheckoutPhase {
  const CheckoutPhase();
}

final class CheckoutConfirming extends CheckoutPhase {
  const CheckoutConfirming();
}

/// The server confirmed the payment; [planName] is null when the plan could not be read.
final class CheckoutConfirmed extends CheckoutPhase {
  const CheckoutConfirmed(this.result, this.planName);

  final CheckoutResult result;
  final String? planName;
}

/// The user left the checkout without paying.
final class CheckoutNotPaid extends CheckoutPhase {
  const CheckoutNotPaid();
}

/// The link carried no usable session id.
final class CheckoutUnidentified extends CheckoutPhase {
  const CheckoutUnidentified();
}

/// The server answered 400: Stripe has not completed that checkout.
final class CheckoutPending extends CheckoutPhase {
  const CheckoutPending();
}

final class CheckoutFailed extends CheckoutPhase {
  const CheckoutFailed(this.error);

  final AppError error;
}

/// Confirms the checkout of one return. After a confirmed payment it reloads the plans screen.
final checkoutResultControllerProvider = NotifierProvider.autoDispose
    .family<CheckoutResultController, CheckoutPhase, CheckoutReturn>(
      CheckoutResultController.new,
    );

class CheckoutResultController extends Notifier<CheckoutPhase> {
  CheckoutResultController(this._checkout);

  final CheckoutReturn _checkout;

  @override
  CheckoutPhase build() {
    switch (_checkout) {
      case CheckoutCancelled():
        return const CheckoutNotPaid();
      case CheckoutSucceeded(sessionId: null):
        return const CheckoutUnidentified();
      case CheckoutSucceeded(:final sessionId?):
        Future.microtask(() => _confirm(sessionId));
        return const CheckoutConfirming();
    }
  }

  /// Tries the confirmation again after a failure.
  void retry() {
    final checkout = _checkout;
    if (checkout is CheckoutSucceeded && checkout.sessionId != null) {
      state = const CheckoutConfirming();
      _confirm(checkout.sessionId!);
    }
  }

  Future<void> _confirm(String sessionId) async {
    final repository = ref.read(subscriptionsRepositoryProvider);
    try {
      final result = await repository.confirmCheckout(sessionId);
      final plans = await _plansOrNull(repository);
      if (!ref.mounted) return;
      state = CheckoutConfirmed(
        result,
        plans
            ?.where((plan) => plan.id == result.subscription.planId)
            .firstOrNull
            ?.name,
      );
      // The plans screen, if it is open below, shows the new subscription.
      ref.invalidate(subscriptionsControllerProvider);
    } on AppException catch (e) {
      if (!ref.mounted) return;
      state = e.error is ValidationError
          ? const CheckoutPending()
          : CheckoutFailed(e.error);
    }
  }

  Future<List<Plan>?> _plansOrNull(SubscriptionsRepository repository) async {
    try {
      return await repository.plans();
    } on AppException {
      return null;
    }
  }
}
