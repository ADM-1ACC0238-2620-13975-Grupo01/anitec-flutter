// Feature context: screen where the veterinarian asks a rancher for access.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/designsystem/components.dart';
import '../../core/i18n/error_messages.dart';
import '../../core/network/app_error.dart';
import '../../l10n/app_localizations.dart';
import '../domain/available_rancher.dart';
import 'initials_avatar.dart';
import 'vet_controllers.dart';

/// Ranchers the veterinarian can still ask, found by name or username. The rancher decides whether to
/// accept, so a request starts as pending; nothing of theirs is visible until they accept. It needs a
/// connection.
class AddClientScreen extends ConsumerWidget {
  const AddClientScreen({super.key});

  Future<void> _add(
    BuildContext context,
    WidgetRef ref,
    AvailableRancher rancher,
  ) async {
    final l10n = AppLocalizations.of(context);
    final failure = await ref
        .read(addClientControllerProvider.notifier)
        .add(rancher);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          failure == null
              ? l10n.veterinaryRequestSent
              : appErrorMessage(l10n, failure),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final state = ref.watch(addClientControllerProvider);
    final controller = ref.read(addClientControllerProvider.notifier);
    final visible = state.visible;
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.veterinaryRequestAccess)),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 8,
                children: [
                  Text(
                    l10n.veterinaryAddClientSubtitle,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  TextField(
                    onChanged: controller.search,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      labelText: l10n.veterinarySearchRanchers,
                      prefixIcon: const Icon(Icons.search),
                    ),
                  ),
                  if (!state.loading && state.error == null)
                    Text(
                      l10n.veterinaryRanchersFound(visible.length),
                      style: muted,
                    ),
                ],
              ),
            ),
            Expanded(
              child: state.loading
                  ? const Center(child: CircularProgressIndicator())
                  : state.error != null
                  ? _LoadError(error: state.error!, onRetry: controller.load)
                  : visible.isEmpty
                  ? EmptyState(l10n.veterinaryNoRanchers)
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                      itemCount: visible.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final rancher = visible[index];
                        return AniTecPanel(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 12,
                            children: [
                              Row(
                                spacing: 12,
                                children: [
                                  InitialsAvatar(rancher.displayName),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          rancher.displayName,
                                          style: theme.textTheme.titleSmall,
                                        ),
                                        Text(
                                          '${l10n.veterinaryFarmsCount(rancher.herds)} · ${l10n.veterinaryAnimalsCount(rancher.animals)}',
                                          style: muted,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(
                                width: double.infinity,
                                child: FilledButton.icon(
                                  onPressed: state.addingId == null
                                      ? () => _add(context, ref, rancher)
                                      : null,
                                  icon: state.addingId == rancher.id
                                      ? const SizedBox.square(
                                          dimension: 18,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : const Icon(Icons.add),
                                  label: Text(l10n.veterinaryRequestAccess),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.error, required this.onRetry});

  final AppError error;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 16,
        children: [
          Icon(
            error is NetworkError ? Icons.wifi_off : Icons.error_outline,
            size: 40,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          Text(appErrorMessage(l10n, error), textAlign: TextAlign.center),
          FilledButton(onPressed: onRetry, child: Text(l10n.commonRetry)),
        ],
      ),
    );
  }
}
