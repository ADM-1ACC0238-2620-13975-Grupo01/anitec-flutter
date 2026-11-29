// Feature context: screen where the rancher decides which veterinarians see their data.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/designsystem/components.dart';
import '../../core/i18n/error_messages.dart';
import '../../core/network/app_error.dart';
import '../../l10n/app_localizations.dart';
import '../../veterinary/presentation/initials_avatar.dart';
import '../domain/consent.dart';
import 'consent_controller.dart';
import 'link_status_labels.dart';

/// Requests to answer, veterinarians with access (which can be revoked) and the closed ones, as in the
/// Android app. Every action needs a connection.
class ConsentScreen extends ConsumerWidget {
  const ConsentScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(consentControllerProvider);
    final controller = ref.read(consentControllerProvider.notifier);
    final error = state.error;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.consentMoreTitle)),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: controller.load,
          child: state.loading
              ? const _Scrollable(
                  child: Center(child: CircularProgressIndicator()),
                )
              : state.links.isEmpty
              ? _Scrollable(
                  child: error == null
                      ? EmptyState(l10n.consentEmpty)
                      : _LoadError(error: error, onRetry: controller.load),
                )
              : _LinkList(state: state),
        ),
      ),
    );
  }
}

/// Lets a short or empty body still be pulled to refresh.
class _Scrollable extends StatelessWidget {
  const _Scrollable({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: constraints.maxHeight),
        child: child,
      ),
    ),
  );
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

class _LinkList extends ConsumerWidget {
  const _LinkList({required this.state});

  final ConsentState state;

  void _tell(BuildContext context, String success, AppError? failure) {
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          failure == null ? success : appErrorMessage(l10n, failure),
        ),
      ),
    );
  }

  Future<void> _confirmRevoke(
    BuildContext context,
    ConsentController controller,
    VeterinarianLink link,
  ) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.consentRevoke),
        content: Text(l10n.consentRevokeConfirm(link.displayName)),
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
            child: Text(l10n.consentRevoke),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final failure = await controller.revoke(link);
    if (context.mounted) _tell(context, l10n.consentRevokedMessage, failure);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final controller = ref.read(consentControllerProvider.notifier);
    final acting = state.actingId != null;

    Widget section(
      String title,
      List<VeterinarianLink> links,
      Widget Function(VeterinarianLink link)? actions,
    ) {
      if (links.isEmpty) return const SizedBox.shrink();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 10,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              title,
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          for (final link in links)
            _LinkCard(link: link, actions: actions?.call(link)),
        ],
      );
    }

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      children: [
        Text(l10n.consentTitle, style: theme.textTheme.titleLarge),
        const SizedBox(height: 4),
        Text(
          l10n.consentSubtitle,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        section(
          l10n.consentSectionPending,
          state.links.pending,
          (link) => Row(
            spacing: 8,
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: acting
                      ? null
                      : () async {
                          final failure = await controller.accept(link);
                          if (context.mounted) {
                            _tell(
                              context,
                              l10n.consentAcceptedMessage,
                              failure,
                            );
                          }
                        },
                  icon: state.actingId == link.id
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.check),
                  label: Text(l10n.consentAccept),
                ),
              ),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: acting
                      ? null
                      : () async {
                          final failure = await controller.reject(link);
                          if (context.mounted) {
                            _tell(
                              context,
                              l10n.consentRejectedMessage,
                              failure,
                            );
                          }
                        },
                  icon: const Icon(Icons.close),
                  label: Text(l10n.consentReject),
                ),
              ),
            ],
          ),
        ),
        section(
          l10n.consentSectionActive,
          state.links.withAccess,
          (link) => Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              style: TextButton.styleFrom(
                foregroundColor: theme.colorScheme.error,
              ),
              onPressed: acting
                  ? null
                  : () => _confirmRevoke(context, controller, link),
              icon: const Icon(Icons.person_remove_outlined),
              label: Text(l10n.consentRevoke),
            ),
          ),
        ),
        section(l10n.consentSectionClosed, state.links.closed, null),
      ],
    );
  }
}

/// Card of one veterinarian: avatar, name, username, date of the request and state, with optional actions.
class _LinkCard extends StatelessWidget {
  const _LinkCard({required this.link, this.actions});

  final VeterinarianLink link;
  final Widget? actions;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return AniTecPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Row(
            spacing: 12,
            children: [
              InitialsAvatar(link.displayName),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(link.displayName, style: theme.textTheme.titleMedium),
                    if (link.veterinarianUsername.isNotEmpty &&
                        link.veterinarianName.isNotEmpty)
                      Text('@${link.veterinarianUsername}', style: muted),
                    Text(
                      l10n.consentRequestedOn(link.requestedDay),
                      style: muted,
                    ),
                  ],
                ),
              ),
              StatusTag(
                linkStatusLabel(l10n, link.status),
                linkStatusSeverity(link.status),
              ),
            ],
          ),
          ?actions,
        ],
      ),
    );
  }
}
