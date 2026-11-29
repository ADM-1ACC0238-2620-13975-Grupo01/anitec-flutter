// Feature context: record of one animal (US-008, US-011, US-012).

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/designsystem/components.dart';
import '../../core/designsystem/status_colors.dart';
import '../../core/outbox/pending_sync.dart';
import '../../core/session/session_controller.dart';
import '../../core/session/user_session.dart';
import '../../core/util/iso_date.dart';
import '../../l10n/app_localizations.dart';
import '../domain/animal_search.dart';
import '../domain/animal_status.dart';
import '../livestock_providers.dart';
import '../livestock_routes.dart';
import 'livestock_labels.dart';
import 'livestock_widgets.dart';

/// The record of an animal, read from the cache. A rancher can edit, archive or restore, and delete it
/// while it is known to the server; a veterinarian only reads it.
class AnimalDetailScreen extends ConsumerWidget {
  const AnimalDetailScreen({super.key, required this.animalId});

  final int animalId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final animals = ref.watch(animalsProvider).value;
    final herds = ref.watch(herdsProvider).value;
    final corrals = ref.watch(corralsProvider).value;
    final canEditRole = switch (ref.watch(sessionControllerProvider)) {
      SignedIn(:final session) => session.role == UserRole.rancher,
      _ => false,
    };

    final Widget body;
    if (animals == null || herds == null || corrals == null) {
      body = const Center(child: CircularProgressIndicator());
    } else {
      final matches = viewsOf(
        animals,
        herds,
        corrals,
      ).where((v) => v.animal.id == animalId);
      body = matches.isEmpty
          ? EmptyState(l10n.livestockNotFound)
          : _Record(
              view: matches.first,
              canEdit: canEditRole && !animalId.isPendingSync,
            );
    }
    return Scaffold(
      appBar: AppBar(title: Text(l10n.livestockDetailTitle)),
      body: SafeArea(child: body),
    );
  }
}

class _Record extends ConsumerWidget {
  const _Record({required this.view, required this.canEdit});

  final AnimalView view;
  final bool canEdit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final animal = view.animal;
    final dash = '-';

    Widget row(String label, Widget value) => Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Expanded(
                flex: 4,
                child: Text(
                  label,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              Expanded(
                flex: 6,
                child: Align(alignment: Alignment.centerLeft, child: value),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
      ],
    );

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (animal.id.isPendingSync)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Align(
              alignment: Alignment.centerLeft,
              child: StatusTag(l10n.recordPendingSync, Severity.info),
            ),
          ),
        AnimalPhoto(
          imagePath: animal.imageUrl,
          aspectRatio: 16 / 10,
          description: animal.name,
        ),
        if (animal.imageUrl == null || animal.imageUrl!.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              l10n.livestockNoPhoto,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        const SizedBox(height: 8),
        row(l10n.livestockFieldTag, Text(animal.tag)),
        row(l10n.livestockFieldName, Text(animal.name)),
        row(
          l10n.livestockFieldSpecies,
          Text(speciesLabel(l10n, animal.species)),
        ),
        row(l10n.livestockFieldBreed, Text(animal.breed)),
        row(l10n.livestockFieldGender, Text(genderLabel(l10n, animal.gender))),
        row(
          l10n.livestockFieldBirthDate,
          Text(
            animal.birthDate == null
                ? l10n.livestockNoBirthDate
                : displayApiDay(animal.birthDate!),
          ),
        ),
        row(l10n.livestockFieldWeight, Text('${animal.weight} kg')),
        row(
          l10n.livestockFieldStatus,
          StatusTag(
            statusLabel(l10n, animal.status),
            severityOf(animal.healthStatus),
          ),
        ),
        row(l10n.livestockFieldHerd, Text(view.herdName)),
        row(
          l10n.livestockFieldCorral,
          Text(view.corralName ?? l10n.livestockNoCorral),
        ),
        row(
          l10n.livestockFieldSource,
          Text(
            animal.source == null ? dash : sourceLabel(l10n, animal.source!),
          ),
        ),
        row(
          l10n.livestockFieldAgeRange,
          Text(
            animal.ageRange == null
                ? dash
                : ageRangeLabel(l10n, animal.ageRange!),
          ),
        ),
        if (canEdit) ...[
          const SizedBox(height: 16),
          Row(
            spacing: 12,
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => context.push(animalEditLocation(animal.id)),
                  icon: const Icon(Icons.edit_outlined),
                  label: Text(l10n.livestockEdit),
                ),
              ),
              Expanded(
                child: TextButton.icon(
                  style: TextButton.styleFrom(
                    foregroundColor: theme.colorScheme.error,
                  ),
                  onPressed: () => _delete(context, ref),
                  icon: const Icon(Icons.delete_outline),
                  label: Text(l10n.livestockDelete),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (animal.isArchived)
            OutlinedButton.icon(
              onPressed: () => _restore(context, ref),
              icon: const Icon(Icons.unarchive_outlined),
              label: Text(l10n.livestockRestore),
            )
          else
            OutlinedButton.icon(
              onPressed: () => _archive(context, ref),
              icon: const Icon(Icons.archive_outlined),
              label: Text(l10n.livestockArchive),
            ),
        ],
      ],
    );
  }

  Future<void> _archive(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final animal = view.animal;
    final confirmed = await confirmAction(
      context,
      title: l10n.livestockArchive,
      message: l10n.livestockConfirmArchiveOne(animal.name),
      confirmLabel: l10n.livestockArchive,
    );
    if (!confirmed || !context.mounted) return;
    await runWrite(
      context,
      () => ref
          .read(livestockRepositoryProvider)
          .updateAnimalStatus(
            animal.id,
            AnimalStatus.archived.apiValue,
            animal.version,
          ),
      success: l10n.livestockArchived,
    );
  }

  /// Brings an archived animal back as healthy, without asking: nothing is lost.
  Future<void> _restore(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final animal = view.animal;
    await runWrite(
      context,
      () => ref
          .read(livestockRepositoryProvider)
          .updateAnimalStatus(
            animal.id,
            AnimalStatus.healthy.apiValue,
            animal.version,
          ),
      success: l10n.livestockRestored,
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final animal = view.animal;
    final confirmed = await confirmAction(
      context,
      title: l10n.livestockConfirmDeleteTitle,
      message: l10n.livestockConfirmDeleteOne(animal.name),
      confirmLabel: l10n.livestockDelete,
      destructive: true,
    );
    if (!confirmed || !context.mounted) return;
    final router = GoRouter.of(context);
    final deleted = await runWrite(
      context,
      () => ref
          .read(livestockRepositoryProvider)
          .deleteAnimal(animal.id, animal.version),
      success: l10n.livestockDeleted,
    );
    if (deleted && router.canPop()) router.pop();
  }
}
