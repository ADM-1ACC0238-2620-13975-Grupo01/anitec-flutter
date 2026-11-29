// Feature context: corrals of the rancher's farms, list and form (US-045).

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/designsystem/components.dart';
import '../../core/i18n/error_messages.dart';
import '../../core/session/session_controller.dart';
import '../../core/session/user_session.dart';
import '../../l10n/app_localizations.dart';
import '../domain/livestock.dart';
import '../livestock_providers.dart';
import '../livestock_routes.dart';
import 'herd_corral_controllers.dart';
import 'livestock_widgets.dart';

/// Corrals of the signed-in user's farms, opened from More. Only a rancher adds, edits or deletes them,
/// and those changes need a connection.
class CorralListScreen extends ConsumerStatefulWidget {
  const CorralListScreen({super.key});

  @override
  ConsumerState<CorralListScreen> createState() => _CorralListScreenState();
}

class _CorralListScreenState extends ConsumerState<CorralListScreen> {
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
    final theme = Theme.of(context);
    final corrals = ref.watch(corralsProvider).value;
    final herds = ref.watch(herdsProvider).value ?? const <Herd>[];
    final animals = ref.watch(animalsProvider).value ?? const <Animal>[];
    final canEdit = switch (ref.watch(sessionControllerProvider)) {
      SignedIn(:final session) => session.role == UserRole.rancher,
      _ => false,
    };
    final herdNames = {for (final herd in herds) herd.id: herd.name};

    return Scaffold(
      appBar: AppBar(title: Text(l10n.livestockCorralsTitle)),
      floatingActionButton: canEdit
          ? FloatingActionButton.extended(
              onPressed: () => context.push(corralNewLocation),
              icon: const Icon(Icons.add),
              label: Text(l10n.livestockCorralsNew),
            )
          : null,
      body: RefreshIndicator(
        onRefresh: () => refreshLivestock(context, ref),
        child: corrals == null
            ? ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  Padding(
                    padding: EdgeInsets.all(48),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                ],
              )
            : corrals.isEmpty
            ? ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  SizedBox(
                    height: 240,
                    child: EmptyState(l10n.livestockCorralsEmpty),
                  ),
                ],
              )
            : ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                itemCount: corrals.length + 1,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return Text(
                      l10n.livestockCorralsSubtitle,
                      style: theme.textTheme.bodyMedium,
                    );
                  }
                  final corral = corrals[index - 1];
                  return _CorralCard(
                    corral: corral,
                    herdName: herdNames[corral.herdId] ?? '',
                    animalCount: animals
                        .where((a) => a.corralId == corral.id && !a.isArchived)
                        .length,
                    canEdit: canEdit,
                  );
                },
              ),
      ),
    );
  }
}

class _CorralCard extends ConsumerWidget {
  const _CorralCard({
    required this.corral,
    required this.herdName,
    required this.animalCount,
    required this.canEdit,
  });

  final Corral corral;
  final String herdName;
  final int animalCount;
  final bool canEdit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return AniTecPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 6,
        children: [
          Text(corral.name, style: theme.textTheme.titleSmall),
          Text(
            herdName,
            style: theme.textTheme.bodySmall?.copyWith(color: muted),
          ),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '${l10n.navAnimals}: ',
                  style: theme.textTheme.bodySmall?.copyWith(color: muted),
                ),
                TextSpan(
                  text: l10n.livestockCountAnimals(animalCount),
                  style: theme.textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          if (canEdit)
            Row(
              spacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: () => context.push(corralEditLocation(corral.id)),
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
    final confirmed = await confirmAction(
      context,
      title: l10n.livestockConfirmDeleteTitle,
      message: animalCount > 0
          ? l10n.livestockCorralConfirmDeleteWithAnimals(
              corral.name,
              animalCount,
            )
          : l10n.livestockCorralConfirmDelete(corral.name),
      confirmLabel: l10n.livestockDelete,
      destructive: true,
    );
    if (!confirmed || !context.mounted) return;
    await runWrite(
      context,
      () => ref.read(livestockRepositoryProvider).deleteCorral(corral.id),
      success: l10n.livestockDeleted,
    );
  }
}

/// Form that adds a corral, or edits [corralId].
class CorralFormScreen extends ConsumerWidget {
  const CorralFormScreen({super.key, this.corralId});

  final int? corralId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = corralFormControllerProvider(corralId);
    final state = ref.watch(provider);

    ref.listen(provider, (previous, next) {
      if (next.done && !(previous?.done ?? false)) {
        // A corral that is gone closes without a message; a saved one says so.
        if (next.name.isNotEmpty) showMessage(context, l10n.livestockSaved);
        Navigator.of(context).maybePop();
        return;
      }
      if (next.error != null) {
        showMessage(context, appErrorMessage(l10n, next.error!));
        ref.read(provider.notifier).clearError();
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: Text(
          state.isEdit
              ? l10n.livestockCorralFormEdit
              : l10n.livestockCorralFormNew,
        ),
      ),
      body: SafeArea(
        child: state.loaded
            ? _CorralFields(corralId: corralId)
            : const Center(child: CircularProgressIndicator()),
      ),
    );
  }
}

class _CorralFields extends ConsumerStatefulWidget {
  const _CorralFields({required this.corralId});

  final int? corralId;

  @override
  ConsumerState<_CorralFields> createState() => _CorralFieldsState();
}

class _CorralFieldsState extends ConsumerState<_CorralFields> {
  late final TextEditingController _name;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(
      text: ref.read(corralFormControllerProvider(widget.corralId)).name,
    );
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final provider = corralFormControllerProvider(widget.corralId);
    final state = ref.watch(provider);
    final controller = ref.read(provider.notifier);
    final required = l10n.errorFieldRequired;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Text(
              l10n.livestockCorralFormSubtitle,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            if (state.herds.isEmpty)
              Text(
                l10n.livestockCorralNoHerds,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            TextField(
              controller: _name,
              onChanged: controller.setName,
              decoration: InputDecoration(
                labelText: l10n.livestockCorralName,
                errorText: state.nameMissing ? required : null,
              ),
            ),
            DropdownButtonFormField<int>(
              key: ValueKey('herd-${state.herds.length}'),
              initialValue: state.herdId,
              isExpanded: true,
              hint: Text(l10n.livestockSelect),
              decoration: InputDecoration(
                labelText: l10n.livestockCorralHerd,
                errorText: state.herdMissing ? required : null,
              ),
              items: [
                for (final herd in state.herds)
                  DropdownMenuItem(value: herd.id, child: Text(herd.name)),
              ],
              onChanged: (value) {
                if (value != null) controller.setHerd(value);
              },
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
