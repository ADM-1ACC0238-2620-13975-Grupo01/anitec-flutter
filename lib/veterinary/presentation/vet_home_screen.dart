// Feature context: home tab of the veterinarian.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../activities/presentation/activity_card.dart';
import '../../app/router_paths.dart';
import '../../core/designsystem/components.dart';
import '../../core/designsystem/status_colors.dart';
import '../../core/session/session_controller.dart';
import '../../l10n/app_localizations.dart';
import '../../sanitary/presentation/health_record_card.dart';
import '../domain/vet_scope.dart';
import '../veterinary_paths.dart';
import 'client_card.dart';
import 'vet_controllers.dart';
import 'vet_data_view.dart';

/// Dashboard of the veterinarian: totals over all clients or one, a card per client, the next
/// activities and the latest health records. Everything comes from the cache; it refreshes by
/// pulling down.
class VetHomeScreen extends ConsumerWidget {
  const VetHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(vetHomeClientProvider);
    return Scaffold(
      body: SafeArea(
        child: VetDataView(
          builder: (context, data) => _Dashboard(
            data: data,
            dashboard: VetScope.dashboard(data, selectedClientId: selected),
          ),
        ),
      ),
    );
  }
}

class _Dashboard extends ConsumerWidget {
  const _Dashboard({required this.data, required this.dashboard});

  final VetData data;
  final VetDashboard dashboard;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final session = switch (ref.watch(sessionControllerProvider)) {
      SignedIn(:final session) => session,
      _ => null,
    };
    final accepted = VetScope.acceptedClients(data);

    Widget metrics(Widget left, Widget right) => IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          Expanded(child: left),
          Expanded(child: right),
        ],
      ),
    );

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      children: [
        if (session != null) ...[
          SizedBox(
            width: double.infinity,
            child: AniTecPanel(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 8,
                children: [
                  SectionChip(l10n.appName),
                  Text(
                    l10n.homeGreeting(session.fullName),
                    style: theme.textTheme.headlineMedium,
                  ),
                  Text(
                    l10n.veterinaryHomeSubtitle,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  StatusTag(l10n.roleVeterinarian, Severity.success),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
        ],
        Row(
          spacing: 10,
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: () => context.push(addClientPath),
                icon: const Icon(Icons.person_add_alt),
                label: Text(l10n.veterinaryRequestAccess),
              ),
            ),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => context.go(Routes.health),
                icon: const Icon(Icons.favorite_border),
                label: Text(l10n.veterinaryReviewRecords),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        if (accepted.isNotEmpty) ...[
          DropdownMenu<int?>(
            // The menu keeps the text of its choice, so it is rebuilt when the client or the language changes.
            key: ValueKey((
              dashboard.selectedClientId,
              Localizations.localeOf(context).languageCode,
            )),
            expandedInsets: EdgeInsets.zero,
            label: Text(l10n.veterinarySelectClient),
            leadingIcon: const Icon(Icons.people_outline),
            initialSelection: dashboard.selectedClientId,
            onSelected: ref.read(vetHomeClientProvider.notifier).select,
            dropdownMenuEntries: [
              DropdownMenuEntry<int?>(
                value: null,
                label: l10n.veterinaryAllClients,
              ),
              for (final client in accepted)
                DropdownMenuEntry<int?>(
                  value: client.rancherId,
                  label: client.rancherName,
                ),
            ],
          ),
          const SizedBox(height: 14),
        ],
        metrics(
          MetricCard(
            label: l10n.veterinaryMetricClients,
            value: '${dashboard.clientCount}',
            icon: Icons.groups_outlined,
          ),
          MetricCard(
            label: l10n.veterinaryMetricAttention,
            value: '${dashboard.attentionCount}',
            icon: Icons.warning_amber_rounded,
            valueColor: dashboard.attentionCount > 0
                ? theme.colorScheme.error
                : null,
          ),
        ),
        const SizedBox(height: 10),
        metrics(
          MetricCard(
            label: l10n.veterinaryMetricRecords,
            value: '${dashboard.recordCount}',
            icon: Icons.favorite_border,
          ),
          MetricCard(
            label: l10n.veterinaryMetricFollowUps,
            value: '${dashboard.followUpCount}',
            icon: Icons.event_repeat,
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: MetricCard(
            label: l10n.veterinaryMetricUpcoming,
            value: '${dashboard.upcomingCount}',
            icon: Icons.event,
          ),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.veterinaryOverviewTitle,
                style: theme.textTheme.titleMedium,
              ),
            ),
            TextButton(
              onPressed: () => context.push(clientsPath),
              child: Text(l10n.veterinaryViewAll),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (dashboard.summaries.isEmpty)
          EmptyState(l10n.veterinaryClientsEmpty)
        else
          for (final summary in dashboard.summaries) ...[
            ClientCard(
              summary: summary,
              onViewPatients: () {
                ref
                    .read(patientsFilterProvider.notifier)
                    .showClient(summary.client.rancherId);
                context.go(Routes.animals);
              },
            ),
            const SizedBox(height: 10),
          ],
        const SizedBox(height: 10),
        Text(l10n.homeUpcomingTitle, style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        if (dashboard.upcoming.isEmpty)
          EmptyState(l10n.homeUpcomingEmpty)
        else
          for (final activity in dashboard.upcoming) ...[
            ActivityCard(activity: activity, today: data.today),
            const SizedBox(height: 10),
          ],
        const SizedBox(height: 10),
        Text(l10n.homeRecentTitle, style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        if (dashboard.recent.isEmpty)
          EmptyState(l10n.homeRecentEmpty)
        else
          for (final record in dashboard.recent) ...[
            HealthRecordCard(
              event: record.event,
              animalName: record.animalName,
            ),
            const SizedBox(height: 10),
          ],
      ],
    );
  }
}
