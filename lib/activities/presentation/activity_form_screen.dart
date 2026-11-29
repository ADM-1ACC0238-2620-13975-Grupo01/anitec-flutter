// Feature context: activity form (US-025, US-026).

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/designsystem/components.dart';
import '../../core/i18n/error_messages.dart';
import '../../core/network/app_error.dart';
import '../../core/sync/conflict_dialog.dart';
import '../../l10n/app_localizations.dart';
import '../../sanitary/presentation/date_field.dart';
import '../../veterinary/domain/vet_client.dart';
import '../domain/activity.dart';
import 'activity_card.dart';
import 'activity_form_controller.dart';

/// Form to schedule an activity or, with [activityId], to edit one. A new activity is saved offline when
/// there is no connection; an edit needs one. A veterinarian also picks the client it is for.
class ActivityFormScreen extends ConsumerWidget {
  const ActivityFormScreen({super.key, this.activityId});

  final int? activityId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = activityFormControllerProvider(activityId);
    final state = ref.watch(provider);
    final controller = ref.read(provider.notifier);
    final clients = state.isVeterinarian && !state.isEdit
        ? [...?ref.watch(activityClientsProvider).value]
        : const <VetClient>[];

    ref.listen(provider.select((s) => s.closed), (_, closed) {
      if (!closed) return;
      final outcome = ref.read(provider).outcome;
      if (outcome != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              outcome == ActivitySaveOutcome.queued
                  ? l10n.activitiesSavedOffline
                  : l10n.activitiesSaved,
            ),
          ),
        );
      }
      Navigator.of(context).maybePop();
    });
    ref.listen(provider.select((s) => s.conflict), (_, conflict) async {
      if (conflict == null) return;
      final choice = await showSaveConflictDialog(context, conflict);
      switch (choice) {
        case ConflictChoice.keepMine:
          await controller.keepMine();
        case ConflictChoice.useServer:
          controller.keepServer();
        case null:
          controller.dismissConflict();
      }
    });

    final theme = Theme.of(context);
    final error = state.error;
    final revision = state.revision;
    final required = l10n.errorFieldRequired;
    final clientValue = clients.any((c) => c.rancherId == state.clientId)
        ? state.clientId
        : null;
    // The API stores free text: a value this form does not know is kept as one more option.
    List<String> options(List<String> known, String current) => [
      ...known,
      if (!known.contains(current)) current,
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          state.isEdit ? l10n.activitiesFormEdit : l10n.activitiesFormNew,
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 16,
              children: [
                SectionChip(l10n.navActivities),
                Text(
                  l10n.activitiesFormSubtitle,
                  style: theme.textTheme.bodyMedium,
                ),
                if (state.isVeterinarian && !state.isEdit) ...[
                  if (clients.isEmpty)
                    Text(
                      l10n.activitiesNoClients,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  DropdownButtonFormField<int>(
                    key: ValueKey('client-$clientValue'),
                    initialValue: clientValue,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: l10n.activitiesClientLabel,
                      hintText: l10n.activitiesSelect,
                      errorText: state.clientMissing ? required : null,
                    ),
                    items: [
                      for (final client in clients)
                        DropdownMenuItem(
                          value: client.rancherId,
                          child: Text(client.rancherName),
                        ),
                    ],
                    onChanged: (value) {
                      if (value != null) controller.onClientChange(value);
                    },
                  ),
                ],
                TextFormField(
                  key: ValueKey('title-$revision'),
                  initialValue: state.title,
                  onChanged: controller.onTitleChange,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    labelText: l10n.activitiesTitleLabel,
                    errorText: state.titleMissing ? required : null,
                  ),
                ),
                DropdownButtonFormField<String>(
                  key: ValueKey('type-${state.type}-$revision'),
                  initialValue: state.type,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: l10n.activityType),
                  items: [
                    for (final type in options(ActivityTypes.all, state.type))
                      DropdownMenuItem(
                        value: type,
                        child: Text(activityTypeLabel(l10n, type)),
                      ),
                  ],
                  onChanged: (value) {
                    if (value != null) controller.onTypeChange(value);
                  },
                ),
                DateField(
                  label: l10n.activitiesDateLabel,
                  value: state.date,
                  onChanged: controller.onDateChange,
                  chooseTooltip: l10n.activitiesChooseDate,
                  errorText: state.dateMissing
                      ? required
                      : state.dateInPast
                      ? l10n.activitiesDatePast
                      : null,
                ),
                DropdownButtonFormField<String>(
                  key: ValueKey('priority-${state.priority}-$revision'),
                  initialValue: state.priority,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: l10n.activitiesPriorityLabel,
                  ),
                  items: [
                    for (final priority in options(
                      ActivityPriorities.all,
                      state.priority,
                    ))
                      DropdownMenuItem(
                        value: priority,
                        child: Text(activityPriorityLabel(l10n, priority)),
                      ),
                  ],
                  onChanged: (value) {
                    if (value != null) controller.onPriorityChange(value);
                  },
                ),
                DropdownButtonFormField<String>(
                  key: ValueKey('status-${state.status}-$revision'),
                  initialValue: state.status,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: l10n.activityStatus),
                  items: [
                    for (final status in options(
                      ActivityStatuses.all,
                      state.status,
                    ))
                      DropdownMenuItem(
                        value: status,
                        child: Text(activityStatusLabel(l10n, status)),
                      ),
                  ],
                  onChanged: (value) {
                    if (value != null) controller.onStatusChange(value);
                  },
                ),
                if (error != null)
                  ErrorMessage(
                    error is ValidationError
                        ? l10n.activitiesSaveError
                        : appErrorMessage(l10n, error),
                  ),
                FilledButton(
                  onPressed: state.saving ? null : controller.save,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                  child: state.saving
                      ? const SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(l10n.activitiesSave),
                ),
                OutlinedButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                  child: Text(l10n.commonCancel),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
