// Feature context: scheduled activity card presentation.

import 'package:flutter/material.dart';

import '../../core/designsystem/components.dart';
import '../../core/designsystem/status_colors.dart';
import '../../core/outbox/pending_sync.dart';
import '../../core/util/iso_date.dart';
import '../../l10n/app_localizations.dart';
import '../domain/activity.dart';

/// Localized label; unknown values (the API stores free text) are shown as they are.
String activityTypeLabel(AppLocalizations l10n, String type) => switch (type) {
  ActivityTypes.health => l10n.activityTypeHealth,
  ActivityTypes.vetVisit || 'VeterinaryVisit' => l10n.activityTypeVetVisit,
  ActivityTypes.production => l10n.activityTypeProduction,
  ActivityTypes.financial || 'FinancialTask' => l10n.activityTypeFinancial,
  ActivityTypes.reproductive => l10n.activityTypeReproductive,
  'Vaccination' => l10n.activityTypeVaccination,
  'TreatmentFollowUp' => l10n.activityTypeTreatmentFollowUp,
  _ => type,
};

/// Localized priority; unknown values are shown as they are.
String activityPriorityLabel(AppLocalizations l10n, String priority) =>
    switch (priority) {
      ActivityPriorities.high => l10n.activityPriorityHigh,
      ActivityPriorities.medium => l10n.activityPriorityMedium,
      ActivityPriorities.low => l10n.activityPriorityLow,
      _ => priority,
    };

/// Localized status; unknown values are shown as they are.
String activityStatusLabel(AppLocalizations l10n, String status) =>
    switch (status) {
      ActivityStatuses.pending => l10n.activityStatusPending,
      ActivityStatuses.scheduled => l10n.activityStatusScheduled,
      ActivityStatuses.completed => l10n.activityStatusCompleted,
      ActivityStatuses.cancelled => l10n.activitiesStatusCancelled,
      _ => status,
    };

/// High priority is red, medium amber, anything else blue, as in the web.
Severity activityPrioritySeverity(String priority) => switch (priority) {
  ActivityPriorities.high => Severity.danger,
  ActivityPriorities.medium => Severity.warn,
  _ => Severity.info,
};

/// Card of one activity on the dashboard.
class ActivityCard extends StatelessWidget {
  const ActivityCard({
    super.key,
    required this.activity,
    required this.today,
    this.onAttend,
    this.onReschedule,
    this.onEdit,
    this.onCancel,
    this.onDelete,
  });

  final Activity activity;
  final DateTime today;

  /// Actions of the list, offered in the card's menu; a null one is left out. An activity that was not
  /// sent yet (negative id) offers none: it can be changed once it syncs.
  final VoidCallback? onAttend;
  final VoidCallback? onReschedule;
  final VoidCallback? onEdit;
  final VoidCallback? onCancel;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final date = displayApiDay(activity.date);
    final actions = <(String, VoidCallback)>[
      if (onAttend != null) (l10n.activitiesAttend, onAttend!),
      if (onReschedule != null) (l10n.activitiesReschedule, onReschedule!),
      if (onEdit != null) (l10n.activitiesEdit, onEdit!),
      if (onCancel != null) (l10n.activitiesCancelAction, onCancel!),
      if (onDelete != null) (l10n.activitiesDelete, onDelete!),
    ];
    // Construye la tarjeta de registro con los detalles y la etiqueta de prioridad de la actividad.
    return RecordCard(
      title: activity.title,
      kicker: activity.isOverdue(today)
          ? '$date · ${l10n.activityOverdue}'
          : date,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          if (activity.id.isPendingSync)
            StatusTag(l10n.recordPendingSync, Severity.info),
          StatusTag(
            activityPriorityLabel(l10n, activity.priority),
            activityPrioritySeverity(activity.priority),
          ),
          if (!activity.id.isPendingSync && actions.isNotEmpty)
            PopupMenuButton<VoidCallback>(
              tooltip: l10n.activitiesMoreActions,
              onSelected: (action) => action(),
              itemBuilder: (context) => [
                for (final (label, action) in actions)
                  PopupMenuItem(value: action, child: Text(label)),
              ],
            ),
        ],
      ),
      details: [
        (l10n.activityType, activityTypeLabel(l10n, activity.type)),
        (l10n.activityStatus, activityStatusLabel(l10n, activity.status)),
      ],
    );
  }
}
