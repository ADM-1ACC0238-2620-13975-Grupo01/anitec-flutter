// Feature context: list of the clients of the veterinarian with their consent state.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router_paths.dart';
import '../../core/designsystem/components.dart';
import '../../core/i18n/error_messages.dart';
import '../../l10n/app_localizations.dart';
import '../domain/vet_scope.dart';
import '../veterinary_paths.dart';
import 'client_card.dart';
import 'vet_controllers.dart';
import 'vet_data_view.dart';

/// Every request and link of the veterinarian, whatever its state: pending, accepted, rejected or
/// revoked. A request can be withdrawn and a client removed; both need a connection.
class ClientsScreen extends ConsumerWidget {
  const ClientsScreen({super.key});

  Future<void> _confirmRemove(
    BuildContext context,
    WidgetRef ref,
    ClientSummary summary,
  ) async {
    final l10n = AppLocalizations.of(context);
    final client = summary.client;
    final action = client.isPending
        ? l10n.veterinaryWithdrawRequest
        : l10n.veterinaryRemoveClient;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(action),
        content: Text(
          client.isPending
              ? l10n.veterinaryConfirmWithdraw(client.rancherName)
              : l10n.veterinaryConfirmRemove(client.rancherName),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.commonCancel),
          ),
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: Text(action),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final failure = await ref
        .read(vetSyncProvider.notifier)
        .removeClient(client.rancherId);
    if (failure != null && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(appErrorMessage(l10n, failure))));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.veterinaryClientsTitle)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(addClientPath),
        icon: const Icon(Icons.person_add_alt),
        label: Text(l10n.veterinaryRequestAccess),
      ),
      body: SafeArea(
        child: VetDataView(
          builder: (context, data) {
            final summaries = VetScope.summaries(data);
            if (summaries.isEmpty) {
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  SizedBox(
                    height: 320,
                    child: EmptyState(l10n.veterinaryClientsEmpty),
                  ),
                ],
              );
            }
            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
              children: [
                Text(
                  l10n.veterinaryClientsTitle,
                  style: theme.textTheme.titleLarge,
                ),
                Text(
                  l10n.veterinaryClientsSubtitle,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 12),
                for (final summary in summaries) ...[
                  ClientCard(
                    summary: summary,
                    onViewPatients: () {
                      ref
                          .read(patientsFilterProvider.notifier)
                          .showClient(summary.client.rancherId);
                      context.go(Routes.animals);
                    },
                    onRemove: () => _confirmRemove(context, ref, summary),
                  ),
                  const SizedBox(height: 10),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}
