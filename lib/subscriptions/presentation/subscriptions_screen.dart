// Feature context: plans, current subscription and payment history, with the start of a Stripe checkout.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/designsystem/components.dart';
import '../../core/designsystem/status_colors.dart';
import '../../core/util/iso_date.dart';
import '../../l10n/app_localizations.dart';
import '../domain/subscriptions.dart';
import '../subscriptions_providers.dart';
import 'subscriptions_controller.dart';
import 'subscriptions_labels.dart';

/// Plans the user can choose, the current plan and the payments. A plan opens the Stripe page in the
/// browser; the app is reopened by the `anitec://` link and shows the result.
class SubscriptionsScreen extends ConsumerStatefulWidget {
  const SubscriptionsScreen({super.key});

  @override
  ConsumerState<SubscriptionsScreen> createState() =>
      _SubscriptionsScreenState();
}

class _SubscriptionsScreenState extends ConsumerState<SubscriptionsScreen>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Read again when the app comes back, which includes the return from the payment page.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(subscriptionsControllerProvider.notifier).refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // The link of the finished checkout opens the result while this screen is shown.
    ref.watch(checkoutReturnNavigationProvider(GoRouter.of(context)));
    ref.listen(
      subscriptionsControllerProvider.select((state) => state.notice),
      (_, notice) {
        if (notice == null) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(noticeMessage(l10n, notice))));
        ref.read(subscriptionsControllerProvider.notifier).noticeShown();
      },
    );
    final state = ref.watch(subscriptionsControllerProvider);
    final controller = ref.read(subscriptionsControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.subscriptionsTitle)),
      body: SafeArea(
        child: state.loading
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: controller.refresh,
                child: _Content(
                  state: state,
                  onSubscribe: controller.subscribe,
                ),
              ),
      ),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.state, required this.onSubscribe});

  final SubscriptionsState state;
  final ValueChanged<Plan> onSubscribe;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final heading = theme.textTheme.titleMedium;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        _CurrentPlanCard(subscription: state.active, plan: state.activePlan),
        const SizedBox(height: 16),
        Semantics(
          header: true,
          child: Text(l10n.subscriptionsPlans, style: heading),
        ),
        const SizedBox(height: 8),
        if (state.plans.isEmpty)
          EmptyState(l10n.subscriptionsPlansEmpty)
        else ...[
          for (final plan in state.plans) ...[
            _PlanCard(
              plan: plan,
              isCurrent: state.hasActive && state.active!.planId == plan.id,
              hasActive: state.hasActive,
              busy: state.startingPlanId == plan.id,
              enabled: state.startingPlanId == null,
              onSubscribe: () => onSubscribe(plan),
            ),
            const SizedBox(height: 10),
          ],
          Text(
            l10n.subscriptionsCheckoutNote,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
        const SizedBox(height: 16),
        Semantics(
          header: true,
          child: Text(l10n.subscriptionsPayments, style: heading),
        ),
        const SizedBox(height: 8),
        if (state.payments.isEmpty)
          EmptyState(l10n.subscriptionsPaymentsEmpty)
        else
          for (final payment in state.payments) ...[
            _PaymentRow(payment: payment),
            const SizedBox(height: 10),
          ],
      ],
    );
  }
}

String _planSummary(BuildContext context, AppLocalizations l10n, Plan plan) =>
    '${l10n.subscriptionsPriceMonth(formatPrice(context, plan.price))}'
    ' · ${l10n.subscriptionsAnimalsLimit(plan.maxAnimals)}';

class _CurrentPlanCard extends StatelessWidget {
  const _CurrentPlanCard({required this.subscription, required this.plan});

  final Subscription? subscription;
  final Plan? plan;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final current = subscription;
    final selected = plan;
    return SizedBox(
      width: double.infinity,
      child: AniTecPanel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 4,
          children: [
            Text(
              l10n.subscriptionsCurrent,
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.secondary,
              ),
            ),
            if (current == null || !current.isActive)
              Text(l10n.subscriptionsNone, style: theme.textTheme.bodyMedium)
            else ...[
              Row(
                spacing: 8,
                children: [
                  Expanded(
                    child: Text(
                      selected?.name ?? l10n.subscriptionsUnknownPlan,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: theme.colorScheme.tertiary,
                      ),
                    ),
                  ),
                  StatusTag(l10n.subscriptionsStatusActive, Severity.success),
                ],
              ),
              if (selected != null)
                Text(
                  _planSummary(context, l10n, selected),
                  style: theme.textTheme.bodyMedium,
                ),
              Text(
                l10n.subscriptionsSince(displayApiDay(current.startedAt)),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.plan,
    required this.isCurrent,
    required this.hasActive,
    required this.busy,
    required this.enabled,
    required this.onSubscribe,
  });

  final Plan plan;
  final bool isCurrent;
  final bool hasActive;
  final bool busy;
  final bool enabled;
  final VoidCallback onSubscribe;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return AniTecPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          MergeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(plan.name, style: theme.textTheme.titleMedium),
                Text(
                  _planSummary(context, l10n, plan),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (isCurrent)
            StatusTag(l10n.subscriptionsCurrentPlanTag, Severity.success)
          else
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: enabled ? onSubscribe : null,
                child: busy
                    ? const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(
                        hasActive
                            ? l10n.subscriptionsSwitch
                            : l10n.subscriptionsSubscribe,
                      ),
              ),
            ),
        ],
      ),
    );
  }
}

class _PaymentRow extends StatelessWidget {
  const _PaymentRow({required this.payment});

  final Payment payment;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final status = payment.paymentStatus;
    return MergeSemantics(
      child: AniTecPanel(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          spacing: 12,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    formatPrice(context, payment.amount, payment.currency),
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.tertiary,
                    ),
                  ),
                  Text(
                    formatPaidAt(payment.paidAt),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            StatusTag(
              paymentStatusLabel(l10n, status),
              paymentStatusSeverity(status),
            ),
          ],
        ),
      ),
    );
  }
}
