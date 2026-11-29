// Feature context: clinical history of one patient.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../activities/presentation/activity_card.dart';
import '../../core/designsystem/components.dart';
import '../../l10n/app_localizations.dart';
import '../../sanitary/presentation/health_record_card.dart';
import '../domain/vet_scope.dart';
import '../veterinary_data_providers.dart';
import '../veterinary_paths.dart';
import 'animal_avatar.dart';
import 'animal_labels.dart';
import 'vet_controllers.dart';

/// Everything recorded about one animal, newest first: its header, its health records and the
/// activities scheduled for its owner, with shortcuts to add a record or an activity. It reads the
/// cache, so it opens at once and offline; pulling down refreshes it.
class PatientHistoryScreen extends ConsumerWidget {
  const PatientHistoryScreen({super.key, required this.animalId});

  /// Null when the path did not carry a number.
  final int? animalId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final data = ref.watch(vetDataProvider).value;
    final sync = ref.watch(vetSyncProvider);
    final id = animalId;
    final history = data == null || id == null
        ? null
        : VetScope.history(data, id);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.veterinaryHistoryTitle)),
      body: SafeArea(
        // Until the first refresh, a missing animal may only be one that is not cached yet.
        child:
            data == null ||
                (history == null && !sync.refreshedOnce && sync.error == null)
            ? const Center(child: CircularProgressIndicator())
            : history == null
            ? EmptyState(l10n.veterinaryHistoryNotFound)
            : RefreshIndicator(
                onRefresh: ref.read(vetSyncProvider.notifier).refresh,
                child: _History(history: history, today: data.today),
              ),
      ),
    );
  }
}

class _History extends StatelessWidget {
  const _History({required this.history, required this.today});

  final PatientHistory history;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final animal = history.patient.animal;
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final details = [
      animal.species,
      animal.breed,
      history.patient.herdName,
      if (animal.weight > 0)
        l10n.veterinaryWeightKg(
          animal.weight == animal.weight.roundToDouble()
              ? '${animal.weight.round()}'
              : '${animal.weight}',
        ),
    ].where((text) => text.isNotEmpty).join(' · ');

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      children: [
        AniTecPanel(
          child: Row(
            spacing: 12,
            children: [
              const AnimalAvatar(),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(animal.name, style: theme.textTheme.titleMedium),
                    if (animal.tag.isNotEmpty) Text(animal.tag, style: muted),
                    if (details.isNotEmpty) Text(details, style: muted),
                    if (history.patient.ownerName.isNotEmpty)
                      Text(history.patient.ownerName, style: muted),
                  ],
                ),
              ),
              StatusTag(
                animalStatusLabel(l10n, animal),
                animalStatusSeverity(animal),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          spacing: 10,
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: () => context.push(healthFormLocation(animal.id)),
                icon: const Icon(Icons.add),
                label: Text(l10n.veterinaryHistoryNewRecord),
              ),
            ),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => context.push(activityFormLocation),
                icon: const Icon(Icons.event_available_outlined),
                label: Text(l10n.veterinaryHistoryNewActivity),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Text(
          l10n.veterinaryHistoryRecordsTitle,
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        if (history.events.isEmpty)
          EmptyState(l10n.veterinaryHistoryEmpty)
        else
          for (final event in history.events) ...[
            HealthRecordCard(event: event, animalName: animal.name),
            const SizedBox(height: 10),
          ],
        const SizedBox(height: 10),
        Text(
          l10n.veterinaryHistoryActivitiesTitle,
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        if (history.activities.isEmpty)
          EmptyState(l10n.veterinaryHistoryActivitiesEmpty)
        else
          for (final activity in history.activities) ...[
            ActivityCard(activity: activity, today: today),
            const SizedBox(height: 10),
          ],
      ],
    );
  }
}
