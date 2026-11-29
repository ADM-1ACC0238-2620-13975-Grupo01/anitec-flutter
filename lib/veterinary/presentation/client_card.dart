// Feature context: card of a client of the veterinarian, with the state of their consent.

import 'package:flutter/material.dart';

import '../../consent/domain/consent.dart';
import '../../consent/presentation/link_status_labels.dart';
import '../../core/designsystem/components.dart';
import '../../core/designsystem/status_colors.dart';
import '../../l10n/app_localizations.dart';
import '../domain/vet_scope.dart';
import 'initials_avatar.dart';

/// Card of one client: avatar, alerts or consent state, farms and counters, with optional actions.
/// Figures show only once the rancher accepted: before that there is nothing to count.
class ClientCard extends StatelessWidget {
  const ClientCard({
    super.key,
    required this.summary,
    required this.onViewPatients,
    this.onRemove,
  });

  final ClientSummary summary;
  final VoidCallback onViewPatients;

  /// Withdraws the request or removes the client; the action is not offered when null.
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final client = summary.client;
    final active = client.isAccepted;
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final status = LinkStatus.parse(client.status);

    return AniTecPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 10,
        children: [
          Row(
            spacing: 12,
            children: [
              InitialsAvatar(client.rancherName),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      client.rancherName,
                      style: theme.textTheme.titleMedium,
                    ),
                    if (active)
                      Text(
                        '${l10n.veterinaryFarmsCount(client.herds)} · ${l10n.veterinaryAnimalsCount(client.animals)}',
                        style: muted,
                      ),
                  ],
                ),
              ),
              if (!active)
                StatusTag(
                  linkStatusLabel(l10n, status),
                  linkStatusSeverity(status),
                )
              else if (summary.attentionCount > 0)
                StatusTag(
                  l10n.veterinaryAlertsCount(summary.attentionCount),
                  Severity.warn,
                )
              else
                StatusTag(l10n.veterinaryNoAlerts, Severity.success),
            ],
          ),
          if (!active)
            Text(
              client.isPending
                  ? l10n.veterinaryWaitingAcceptance
                  : l10n.veterinaryRequestClosed,
              style: muted,
            )
          else if (summary.farmNames.isEmpty)
            Text(l10n.veterinaryNoFarms, style: muted)
          else
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final name in summary.farmNames)
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      child: Text(
                        name,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.onPrimaryContainer,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          if (active)
            Text(
              [
                l10n.veterinarySpeciesCount(summary.speciesCount),
                l10n.veterinaryRecordsCount(summary.recordCount),
                l10n.veterinaryFollowUpsCount(summary.followUpCount),
              ].join(' · '),
              style: muted,
            ),
          Wrap(
            spacing: 8,
            children: [
              if (active)
                OutlinedButton.icon(
                  onPressed: onViewPatients,
                  icon: const Icon(Icons.badge_outlined),
                  label: Text(l10n.veterinaryViewPatients),
                ),
              if (onRemove != null)
                TextButton.icon(
                  style: TextButton.styleFrom(
                    foregroundColor: theme.colorScheme.error,
                  ),
                  onPressed: onRemove,
                  icon: const Icon(Icons.person_remove_outlined),
                  label: Text(
                    client.isPending
                        ? l10n.veterinaryWithdrawRequest
                        : l10n.veterinaryRemoveClient,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
