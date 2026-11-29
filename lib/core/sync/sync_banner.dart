// Feature context: strip that shows the changes made offline (US-031).

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_localizations.dart';
import 'sync_controller.dart';

/// Shows how many changes wait to be sent and lets the user retry or discard the ones the server
/// refused. It takes no space when everything is synced.
class SyncBanner extends ConsumerWidget {
  const SyncBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(syncControllerProvider);
    if (state.unsynced == 0) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final controller = ref.read(syncControllerProvider.notifier);
    final hasFailed = state.failed > 0;
    final background = hasFailed
        ? scheme.errorContainer
        : scheme.secondaryContainer;
    final foreground = hasFailed
        ? scheme.onErrorContainer
        : scheme.onSecondaryContainer;
    return Material(
      color: background,
      child: Semantics(
        liveRegion: true,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            spacing: 8,
            children: [
              if (state.syncing && !hasFailed)
                SizedBox.square(
                  dimension: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: foreground,
                  ),
                )
              else
                Icon(
                  hasFailed ? Icons.sync_problem : Icons.cloud_upload_outlined,
                  size: 18,
                  color: foreground,
                ),
              Expanded(
                child: Text(
                  hasFailed
                      ? l10n.syncFailed(state.failed)
                      : l10n.syncPending(state.pending),
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: foreground),
                ),
              ),
              if (hasFailed) ...[
                TextButton(
                  onPressed: controller.retryFailed,
                  child: Text(l10n.syncRetry),
                ),
                TextButton(
                  onPressed: controller.discardFailed,
                  child: Text(l10n.syncDiscard),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
