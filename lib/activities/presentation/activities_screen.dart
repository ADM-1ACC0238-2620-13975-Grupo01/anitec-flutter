// Feature context: activities tab (US-025, US-026, US-028).

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/home/home_controller.dart';
import '../../core/designsystem/components.dart';
import '../../core/designsystem/status_colors.dart';
import '../../core/i18n/error_messages.dart';
import '../../core/network/app_error.dart';
import '../../l10n/app_localizations.dart';
import '../../sanitary/presentation/date_field.dart';
import '../activities_routes.dart';
import '../domain/activity.dart';
import 'activity_card.dart';
import 'activity_list_controller.dart';

/// Activities tab for both roles: the cached activities with a filter by state, pull-to-refresh, a
/// button to add one, and attend, reschedule, edit, cancel and delete on each. It reads the local
/// cache, so it shows data at once and offline; the changes of an existing activity need a connection.
class ActivitiesScreen extends ConsumerWidget {
  const ActivitiesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(activityListControllerProvider);
    final controller = ref.read(activityListControllerProvider.notifier);
    final activities = ref.watch(activitiesListProvider);
    final today = ref.watch(clockProvider)();
    final error = state.error;
    final all = activities.value ?? const <Activity>[];
    final shown = [
      for (final activity in all)
        if (state.filter.matches(activity)) activity,
    ];

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: controller.refresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            children: [
              if (error != null) ...[
                StatusBanner(
                  message: appErrorMessage(l10n, error),
                  severity: Severity.warn,
                  icon: error is NetworkError
                      ? Icons.wifi_off
                      : Icons.error_outline,
                  actionLabel: l10n.commonRetry,
                  onAction: controller.refresh,
                ),
                const SizedBox(height: 12),
              ],
              if (all.isNotEmpty) ...[
                _FilterChips(
                  selected: state.filter,
                  onSelected: controller.onFilterSelected,
                ),
                const SizedBox(height: 12),
              ],
              if (activities.isLoading || (all.isEmpty && state.refreshing))
                const Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (all.isEmpty)
                EmptyState(l10n.activitiesEmpty)
              else if (shown.isEmpty)
                EmptyState(l10n.activitiesNoMatches)
              else
                for (final activity in shown) ...[
                  ActivityCard(
                    key: ValueKey(activity.id),
                    activity: activity,
                    today: today,
                    onAttend: activity.isOpen
                        ? () => _run(
                            context,
                            l10n.activitiesAttendedMessage,
                            controller.markAttended(activity),
                          )
                        : null,
                    onReschedule: activity.isOpen
                        ? () => _reschedule(context, controller, activity)
                        : null,
                    onEdit: () => context.push(
                      activityFormLocation(activityId: activity.id),
                    ),
                    onCancel: activity.isOpen
                        ? () => _confirmCancel(context, controller, activity)
                        : null,
                    onDelete: () =>
                        _confirmDelete(context, controller, activity),
                  ),
                  const SizedBox(height: 10),
                ],
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(activityFormLocation()),
        icon: const Icon(Icons.add),
        label: Text(l10n.activitiesNew),
      ),
    );
  }

  /// Waits for a change and tells the user how it ended: [success], or why it was refused.
  Future<void> _run(
    BuildContext context,
    String success,
    Future<ActivityChange> change,
  ) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final message = switch (await change) {
      ActivityChanged() => success,
      ActivityDateInPast() => l10n.activitiesDatePast,
      ActivityChangeFailed(:final error) => appErrorMessage(l10n, error),
    };
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _reschedule(
    BuildContext context,
    ActivityListController controller,
    Activity activity,
  ) async {
    final l10n = AppLocalizations.of(context);
    final date = await pickApiDay(context, value: activity.date);
    if (date == null || !context.mounted) return;
    await _run(
      context,
      l10n.activitiesRescheduledMessage,
      controller.reschedule(activity, date),
    );
  }

  Future<void> _confirmCancel(
    BuildContext context,
    ActivityListController controller,
    Activity activity,
  ) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await _confirm(
      context,
      title: l10n.activitiesCancelAction,
      message: l10n.activitiesCancelConfirm(activity.title),
      confirmLabel: l10n.activitiesCancelAction,
      dismissLabel: l10n.activitiesKeep,
    );
    if (confirmed != true || !context.mounted) return;
    await _run(
      context,
      l10n.activitiesCancelledMessage,
      controller.cancel(activity),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    ActivityListController controller,
    Activity activity,
  ) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await _confirm(
      context,
      title: l10n.activitiesDeleteTitle,
      message: l10n.activitiesDeleteConfirm(activity.title),
      confirmLabel: l10n.activitiesDelete,
      dismissLabel: l10n.commonCancel,
    );
    if (confirmed != true || !context.mounted) return;
    await _run(
      context,
      l10n.activitiesDeletedMessage,
      controller.delete(activity),
    );
  }

  Future<bool?> _confirm(
    BuildContext context, {
    required String title,
    required String message,
    required String confirmLabel,
    required String dismissLabel,
  }) => showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(dismissLabel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
}

/// Chips of the filter by state.
class _FilterChips extends StatelessWidget {
  const _FilterChips({required this.selected, required this.onSelected});

  final ActivityFilter selected;
  final ValueChanged<ActivityFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    String label(ActivityFilter filter) => switch (filter) {
      ActivityFilter.all => l10n.activitiesFilterAll,
      ActivityFilter.open => l10n.activitiesFilterOpen,
      ActivityFilter.attended => l10n.activitiesFilterAttended,
      ActivityFilter.cancelled => l10n.activitiesFilterCancelled,
    };
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        spacing: 8,
        children: [
          for (final filter in ActivityFilter.values)
            ChoiceChip(
              label: Text(label(filter)),
              selected: selected == filter,
              onSelected: (_) => onSelected(filter),
            ),
        ],
      ),
    );
  }
}
