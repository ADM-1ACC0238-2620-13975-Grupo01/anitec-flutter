// Feature context: card of one financial record.

import 'package:flutter/material.dart';

import '../../core/designsystem/components.dart';
import '../../core/designsystem/status_colors.dart';
import '../../core/outbox/pending_sync.dart';
import '../../core/util/iso_date.dart';
import '../../l10n/app_localizations.dart';
import '../domain/financial_record.dart';
import 'financial_labels.dart';

/// Card of one record with its actions. A record still waiting to be sent has no server id yet, so it
/// can only be seen: it gets the "pending sync" tag and no actions.
class FinancialRecordCard extends StatelessWidget {
  const FinancialRecordCard({
    super.key,
    required this.record,
    required this.onDetail,
    required this.onEdit,
    required this.onDelete,
  });

  final FinancialRecord record;
  final VoidCallback onDetail;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final pending = record.id.isPendingSync;
    final description = record.description.trim();
    return AniTecPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      financialCategoryLabel(l10n, record.category),
                      style: theme.textTheme.titleSmall,
                    ),
                    Text(
                      displayApiDay(record.date),
                      style: theme.textTheme.bodySmall?.copyWith(color: muted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              StatusTag(
                financialTypeLabel(l10n, record.type),
                financialTypeSeverity(record),
              ),
            ],
          ),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '${l10n.financialAmount}: ',
                  style: theme.textTheme.bodySmall?.copyWith(color: muted),
                ),
                TextSpan(
                  text: formatSoles(l10n, record.amount),
                  style: theme.textTheme.titleMedium,
                ),
              ],
            ),
          ),
          if (description.isNotEmpty)
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '${l10n.financialDescription}: ',
                    style: theme.textTheme.bodySmall?.copyWith(color: muted),
                  ),
                  TextSpan(
                    text: description,
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          if (pending)
            StatusTag(l10n.recordPendingSync, Severity.warn)
          else
            Wrap(
              spacing: 4,
              children: [
                TextButton.icon(
                  onPressed: onDetail,
                  icon: const Icon(Icons.info_outline),
                  label: Text(l10n.financialDetail),
                ),
                TextButton.icon(
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined),
                  label: Text(l10n.financialEdit),
                ),
                TextButton.icon(
                  onPressed: onDelete,
                  style: TextButton.styleFrom(
                    foregroundColor: theme.colorScheme.error,
                  ),
                  icon: const Icon(Icons.delete_outline),
                  label: Text(l10n.financialDelete),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
