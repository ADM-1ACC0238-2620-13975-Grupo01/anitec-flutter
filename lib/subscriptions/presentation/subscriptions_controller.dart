// Feature context: state of the plans screen (plans, current subscription, payments, start checkout).

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/app_error.dart';
import '../../core/session/session_controller.dart';
import '../domain/subscriptions.dart';
import '../subscriptions_providers.dart';

/// A message to show once, as a snack bar.
sealed class SubscriptionsNotice {
  const SubscriptionsNotice();
}

/// A call failed.
final class SubscriptionsFailure extends SubscriptionsNotice {
  const SubscriptionsFailure(this.error);

  final AppError error;
}

/// The device has no browser that can show the checkout.
final class NoBrowserNotice extends SubscriptionsNotice {
  const NoBrowserNotice();
}

class SubscriptionsState {
  const SubscriptionsState({
    this.plans = const [],
    this.active,
    this.activePlan,
    this.payments = const [],
    this.loading = true,
    this.refreshing = false,
    this.startingPlanId,
    this.notice,
  });

  /// The plans this user can choose, cheapest first.
  final List<Plan> plans;
  final Subscription? active;

  /// The plan of [active], even when it is no longer offered.
  final Plan? activePlan;
  final List<Payment> payments;
  final bool loading;
  final bool refreshing;

  /// The plan whose checkout is being created.
  final int? startingPlanId;
  final SubscriptionsNotice? notice;

  bool get hasActive => active?.isActive ?? false;

  SubscriptionsState copyWith({
    List<Plan>? plans,
    Subscription? Function()? active,
    Plan? Function()? activePlan,
    List<Payment>? payments,
    bool? loading,
    bool? refreshing,
    int? Function()? startingPlanId,
    SubscriptionsNotice? Function()? notice,
  }) => SubscriptionsState(
    plans: plans ?? this.plans,
    active: active != null ? active() : this.active,
    activePlan: activePlan != null ? activePlan() : this.activePlan,
    payments: payments ?? this.payments,
    loading: loading ?? this.loading,
    refreshing: refreshing ?? this.refreshing,
    startingPlanId: startingPlanId != null
        ? startingPlanId()
        : this.startingPlanId,
    notice: notice != null ? notice() : this.notice,
  );
}

/// Reads plans, subscription and payments, and starts a checkout. It loads when created, so
/// invalidating it after a confirmed payment reads everything again.
final subscriptionsControllerProvider =
    NotifierProvider.autoDispose<SubscriptionsController, SubscriptionsState>(
      SubscriptionsController.new,
    );

class SubscriptionsController extends Notifier<SubscriptionsState> {
  @override
  SubscriptionsState build() {
    Future.microtask(refresh);
    return const SubscriptionsState();
  }

  /// Reads everything again. A call that fails keeps what was shown and reports the first failure.
  Future<void> refresh() async {
    final session = switch (ref.read(sessionControllerProvider)) {
      SignedIn(:final session) => session,
      _ => null,
    };
    if (session == null) return;
    final repository = ref.read(subscriptionsRepositoryProvider);
    state = state.copyWith(refreshing: true);
    final (plans, active, payments) = await (
      _attempt(repository.plans),
      _attempt(() => repository.activeSubscription(session.userId)),
      _attempt(() => repository.payments(session.userId)),
    ).wait;
    if (!ref.mounted) return;
    final failure = [
      plans.error,
      active.error,
      payments.error,
    ].nonNulls.firstOrNull;
    final allPlans = plans.value ?? const <Plan>[];
    // "No subscription" (null) is a real answer; a failed read keeps the one shown before.
    final subscription = active.error == null ? active.value : state.active;
    state = state.copyWith(
      plans: plans.error == null
          ? PlanAudience.forRole(allPlans, session.role)
          : null,
      active: () => subscription,
      activePlan: () => plans.error == null
          ? allPlans
                .where((plan) => plan.id == subscription?.planId)
                .firstOrNull
          : state.activePlan,
      payments: payments.value,
      loading: false,
      refreshing: false,
      notice: () => failure == null ? null : SubscriptionsFailure(failure),
    );
  }

  static Future<({T? value, AppError? error})> _attempt<T>(
    Future<T> Function() call,
  ) async {
    try {
      return (value: await call(), error: null);
    } on AppException catch (e) {
      return (value: null, error: e.error);
    }
  }

  /// Creates the checkout and opens its page in the browser.
  Future<void> subscribe(Plan plan) async {
    if (state.startingPlanId != null) return;
    state = state.copyWith(startingPlanId: () => plan.id);
    try {
      final session = await ref
          .read(subscriptionsRepositoryProvider)
          .startCheckout(plan.id);
      final uri = session.secureUri;
      if (uri == null) {
        _report(const SubscriptionsFailure(UnknownError('insecure checkout')));
        return;
      }
      final opened = await ref.read(checkoutLauncherProvider).open(uri);
      _report(opened ? null : const NoBrowserNotice());
    } on AppException catch (e) {
      _report(SubscriptionsFailure(e.error));
    }
  }

  void _report(SubscriptionsNotice? notice) {
    if (!ref.mounted) return;
    state = state.copyWith(startingPlanId: () => null, notice: () => notice);
  }

  void noticeShown() => state = state.copyWith(notice: () => null);
}
