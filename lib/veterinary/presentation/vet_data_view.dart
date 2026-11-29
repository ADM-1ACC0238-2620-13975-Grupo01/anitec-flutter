// Feature context: loading, refresh and error frame shared by the veterinarian screens.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/designsystem/components.dart';
import '../../core/designsystem/status_colors.dart';
import '../../core/i18n/error_messages.dart';
import '../../core/network/app_error.dart';
import '../../l10n/app_localizations.dart';
import '../domain/vet_scope.dart';
import '../veterinary_data_providers.dart';
import 'vet_controllers.dart';

/// Reads the cache of the veterinarian and frames it with pull-to-refresh. Until something is cached
/// it shows a spinner, or the error with a retry when the first refresh failed; afterwards a failed
/// refresh is a banner over the last data. [builder] returns a scrollable.
class VetDataView extends ConsumerWidget {
  const VetDataView({super.key, required this.builder});

  final Widget Function(BuildContext context, VetData data) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(vetDataProvider).value;
    final sync = ref.watch(vetSyncProvider);
    final controller = ref.read(vetSyncProvider.notifier);
    final waiting = data == null || (data.isEmpty && !sync.refreshedOnce);

    return RefreshIndicator(
      onRefresh: controller.refresh,
      child: waiting
          ? _Placeholder(error: sync.error, onRetry: controller.refresh)
          : Column(
              children: [
                if (sync.error != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                    child: RefreshFailedBanner(
                      error: sync.error!,
                      onRetry: controller.refresh,
                    ),
                  ),
                Expanded(child: builder(context, data)),
              ],
            ),
    );
  }
}

/// Banner for a refresh that failed while there is data to show.
class RefreshFailedBanner extends StatelessWidget {
  const RefreshFailedBanner({
    super.key,
    required this.error,
    required this.onRetry,
  });

  final AppError error;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return StatusBanner(
      message: error is NetworkError
          ? l10n.homeOfflineBanner
          : l10n.homeRefreshFailedBanner,
      severity: Severity.warn,
      icon: error is NetworkError ? Icons.wifi_off : Icons.error_outline,
      actionLabel: l10n.commonRetry,
      onAction: onRetry,
    );
  }
}

/// First load: a spinner, or the error with a retry when it failed.
class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.error, required this.onRetry});

  final AppError? error;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final failure = error;
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 16,
              children: [
                if (failure == null) ...[
                  const CircularProgressIndicator(),
                  Text(
                    l10n.homeLoadingHint,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ] else ...[
                  Icon(
                    failure is NetworkError
                        ? Icons.wifi_off
                        : Icons.error_outline,
                    size: 40,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  Text(
                    appErrorMessage(l10n, failure),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium,
                  ),
                  FilledButton(
                    onPressed: onRetry,
                    child: Text(l10n.commonRetry),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
