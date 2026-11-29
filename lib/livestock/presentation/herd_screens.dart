// Feature context: farms of the rancher, list and form (US-013).

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/designsystem/components.dart';
import '../../core/i18n/error_messages.dart';
import '../../l10n/app_localizations.dart';
import '../domain/animal_options.dart';
import '../domain/livestock.dart';
import '../livestock_providers.dart';
import '../livestock_routes.dart';
import 'herd_corral_controllers.dart';
import 'livestock_labels.dart';
import 'livestock_widgets.dart';

/// Farms of the signed-in rancher, opened from More. Adding, editing and deleting need a connection.
class HerdListScreen extends ConsumerStatefulWidget {
  const HerdListScreen({super.key});

  @override
  ConsumerState<HerdListScreen> createState() => _HerdListScreenState();
}

class _HerdListScreenState extends ConsumerState<HerdListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => refreshLivestock(context, ref),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final herds = ref.watch(herdsProvider).value;
    final corrals = ref.watch(corralsProvider).value ?? const <Corral>[];
    final animals = ref.watch(animalsProvider).value ?? const <Animal>[];

    return Scaffold(
      appBar: AppBar(title: Text(l10n.livestockHerdsTitle)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(herdNewLocation),
        icon: const Icon(Icons.add),
        label: Text(l10n.livestockHerdsNew),
      ),
      body: RefreshIndicator(
        onRefresh: () => refreshLivestock(context, ref),
        child: herds == null
            ? ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  Padding(
                    padding: EdgeInsets.all(48),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                ],
              )
            : herds.isEmpty
            ? ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  SizedBox(
                    height: 240,
                    child: EmptyState(l10n.livestockHerdsEmpty),
                  ),
                ],
              )
            : ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                itemCount: herds.length + 1,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return Text(
                      l10n.livestockHerdsSubtitle,
                      style: Theme.of(context).textTheme.bodyMedium,
                    );
                  }
                  final herd = herds[index - 1];
                  final herdCorrals = corrals
                      .where((c) => c.herdId == herd.id)
                      .length;
                  final herdAnimals = animals.where((a) => a.herdId == herd.id);
                  return _HerdCard(
                    herd: herd,
                    corralCount: herdCorrals,
                    activeAnimalCount: herdAnimals
                        .where((a) => !a.isArchived)
                        .length,
                    // The API refuses to delete a farm that still has corrals or animals.
                    deletable: herdCorrals == 0 && herdAnimals.isEmpty,
                  );
                },
              ),
      ),
    );
  }
}

class _HerdCard extends ConsumerWidget {
  const _HerdCard({
    required this.herd,
    required this.corralCount,
    required this.activeAnimalCount,
    required this.deletable,
  });

  final Herd herd;
  final int corralCount;
  final int activeAnimalCount;
  final bool deletable;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;

    Widget detail(String label, String value) => Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: '$label: ',
            style: theme.textTheme.bodySmall?.copyWith(color: muted),
          ),
          TextSpan(text: value, style: theme.textTheme.bodyMedium),
        ],
      ),
    );

    return AniTecPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 6,
        children: [
          Text(herd.name, style: theme.textTheme.titleSmall),
          Text(
            herdTypeLabel(l10n, herd.mainType),
            style: theme.textTheme.bodySmall?.copyWith(color: muted),
          ),
          detail(l10n.livestockHerdLocation, herd.location),
          detail(l10n.livestockHerdOwner, herd.owner),
          detail(
            l10n.livestockCorralsTitle,
            l10n.livestockCountCorrals(corralCount),
          ),
          detail(
            l10n.navAnimals,
            l10n.livestockCountAnimals(activeAnimalCount),
          ),
          Row(
            spacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: () => context.push(herdEditLocation(herd.id)),
                icon: const Icon(Icons.edit_outlined),
                label: Text(l10n.livestockEdit),
              ),
              TextButton.icon(
                style: TextButton.styleFrom(
                  foregroundColor: theme.colorScheme.error,
                ),
                onPressed: () => _delete(context, ref),
                icon: const Icon(Icons.delete_outline),
                label: Text(l10n.livestockDelete),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    if (!deletable) {
      showMessage(context, l10n.livestockHerdDeleteBlocked);
      return;
    }
    final confirmed = await confirmAction(
      context,
      title: l10n.livestockConfirmDeleteTitle,
      message: l10n.livestockHerdConfirmDelete(herd.name),
      confirmLabel: l10n.livestockDelete,
      destructive: true,
    );
    if (!confirmed || !context.mounted) return;
    await runWrite(
      context,
      () => ref.read(livestockRepositoryProvider).deleteHerd(herd.id),
      success: l10n.livestockDeleted,
    );
  }
}

/// Form that adds a farm, or edits [herdId].
class HerdFormScreen extends ConsumerWidget {
  const HerdFormScreen({super.key, this.herdId});

  final int? herdId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = herdFormControllerProvider(herdId);
    final state = ref.watch(provider);
    final controller = ref.read(provider.notifier);

    ref.listen(provider, (previous, next) {
      if (next.done && !(previous?.done ?? false)) {
        // A farm that is gone closes without a message; a saved one says so.
        if (next.name.isNotEmpty) showMessage(context, l10n.livestockSaved);
        Navigator.of(context).maybePop();
        return;
      }
      if (next.error != null) {
        showMessage(context, appErrorMessage(l10n, next.error!));
        controller.clearError();
      }
    });

    final required = l10n.errorFieldRequired;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          state.isEdit ? l10n.livestockHerdFormEdit : l10n.livestockHerdFormNew,
        ),
      ),
      body: SafeArea(
        child: state.loaded
            ? _HerdFields(herdId: herdId, required: required)
            : const Center(child: CircularProgressIndicator()),
      ),
    );
  }
}

class _HerdFields extends ConsumerStatefulWidget {
  const _HerdFields({required this.herdId, required this.required});

  final int? herdId;
  final String required;

  @override
  ConsumerState<_HerdFields> createState() => _HerdFieldsState();
}

class _HerdFieldsState extends ConsumerState<_HerdFields> {
  late final TextEditingController _name;
  late final TextEditingController _location;
  late final TextEditingController _owner;

  @override
  void initState() {
    super.initState();
    final state = ref.read(herdFormControllerProvider(widget.herdId));
    _name = TextEditingController(text: state.name);
    _location = TextEditingController(text: state.location);
    _owner = TextEditingController(text: state.owner);
  }

  @override
  void dispose() {
    _name.dispose();
    _location.dispose();
    _owner.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final provider = herdFormControllerProvider(widget.herdId);
    final state = ref.watch(provider);
    final controller = ref.read(provider.notifier);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Text(
              l10n.livestockHerdFormSubtitle,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            TextField(
              controller: _name,
              onChanged: controller.setName,
              decoration: InputDecoration(
                labelText: l10n.livestockHerdName,
                errorText: state.nameMissing ? widget.required : null,
              ),
            ),
            TextField(
              controller: _location,
              onChanged: controller.setLocation,
              decoration: InputDecoration(
                labelText: l10n.livestockHerdLocation,
                errorText: state.locationMissing ? widget.required : null,
              ),
            ),
            DropdownButtonFormField<String>(
              initialValue: state.mainType,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: l10n.livestockHerdMainType,
              ),
              items: [
                for (final type in LivestockOptions.withCurrent(
                  LivestockOptions.herdType,
                  state.mainType,
                ))
                  DropdownMenuItem(
                    value: type,
                    child: Text(herdTypeLabel(l10n, type)),
                  ),
              ],
              onChanged: (value) {
                if (value != null) controller.setMainType(value);
              },
            ),
            TextField(
              controller: _owner,
              onChanged: controller.setOwner,
              decoration: InputDecoration(
                labelText: l10n.livestockHerdOwner,
                errorText: state.ownerMissing ? widget.required : null,
              ),
            ),
            FilledButton(
              onPressed: state.saving ? null : controller.save,
              child: state.saving
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l10n.livestockSave),
            ),
            OutlinedButton(
              onPressed: () => Navigator.of(context).maybePop(),
              child: Text(l10n.commonCancel),
            ),
          ],
        ),
      ],
    );
  }
}
