// Feature context: form that registers, edits or batch-registers animals (US-009, US-010, US-011).

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/i18n/error_messages.dart';
import '../../core/sync/conflict_dialog.dart';
import '../../l10n/app_localizations.dart';
import '../data/animal_photo_picker.dart';
import '../domain/animal_options.dart';
import '../livestock_routes.dart';
import 'animal_form_controller.dart';
import 'livestock_labels.dart';
import 'livestock_widgets.dart';

/// Form of an animal. With [animalId] it edits that animal; without it, it registers one animal or a
/// batch. Registering works offline; editing needs a connection.
class AnimalFormScreen extends ConsumerWidget {
  const AnimalFormScreen({super.key, this.animalId});

  final int? animalId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = animalFormControllerProvider(animalId);
    final state = ref.watch(provider);
    final controller = ref.read(provider.notifier);

    ref.listen(provider, (previous, next) async {
      final outcome = next.outcome;
      if (outcome != null && previous?.outcome == null) {
        final text = switch (outcome) {
          AnimalFormOutcome.saved => l10n.livestockSaved,
          AnimalFormOutcome.queued => l10n.livestockSavedOffline,
          AnimalFormOutcome.batchCreated => l10n.livestockBatchCreated(
            next.batchCount,
          ),
          AnimalFormOutcome.useServer => null,
        };
        if (text != null) showMessage(context, text);
        Navigator.of(context).maybePop();
        return;
      }
      final conflict = next.conflict;
      if (conflict != null && previous?.conflict == null) {
        final choice = await showSaveConflictDialog(context, conflict);
        switch (choice) {
          case ConflictChoice.keepMine:
            await controller.keepMine();
          case ConflictChoice.useServer:
            controller.keepServer();
          case null:
            controller.dismissConflict();
        }
        return;
      }
      final text = next.error != null
          ? appErrorMessage(l10n, next.error!)
          : switch (next.notice) {
              AnimalFormNotice.photoUploadFailed => l10n.livestockPhotoError,
              AnimalFormNotice.cameraDenied => l10n.livestockPhotoCameraDenied,
              AnimalFormNotice.cameraUnavailable =>
                l10n.livestockPhotoCameraUnavailable,
              AnimalFormNotice.invalidPlacement => l10n.livestockErrorPlacement,
              null => null,
            };
      if (text != null) {
        showMessage(context, text);
        controller.clearMessages();
      }
    });

    final title = state.isEdit ? l10n.livestockFormEdit : l10n.livestockFormNew;
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: state.loaded
            ? _FormBody(animalId: animalId)
            : const Center(child: CircularProgressIndicator()),
      ),
    );
  }
}

class _FormBody extends ConsumerStatefulWidget {
  const _FormBody({required this.animalId});

  final int? animalId;

  @override
  ConsumerState<_FormBody> createState() => _FormBodyState();
}

class _FormBodyState extends ConsumerState<_FormBody> {
  late final TextEditingController _tag;
  late final TextEditingController _name;
  late final TextEditingController _breed;
  late final TextEditingController _weight;
  late final TextEditingController _quantity;

  @override
  void initState() {
    super.initState();
    final state = ref.read(animalFormControllerProvider(widget.animalId));
    _tag = TextEditingController(text: state.tag);
    _name = TextEditingController(text: state.name);
    _breed = TextEditingController(text: state.breed);
    _weight = TextEditingController(text: state.weight);
    _quantity = TextEditingController(text: state.quantity);
  }

  @override
  void dispose() {
    _tag.dispose();
    _name.dispose();
    _breed.dispose();
    _weight.dispose();
    _quantity.dispose();
    super.dispose();
  }

  Future<void> _pickDate(String current) async {
    final controller = ref.read(
      animalFormControllerProvider(widget.animalId).notifier,
    );
    final now = DateTime.now();
    final initial = DateTime.tryParse(current) ?? now;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial.isAfter(now) ? now : initial,
      firstDate: DateTime(1990),
      lastDate: now,
    );
    if (picked == null) return;
    controller.setBirthDate(
      '${picked.year.toString().padLeft(4, '0')}-'
      '${picked.month.toString().padLeft(2, '0')}-'
      '${picked.day.toString().padLeft(2, '0')}',
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final provider = animalFormControllerProvider(widget.animalId);
    final state = ref.watch(provider);
    final controller = ref.read(provider.notifier);
    final required = l10n.errorFieldRequired;
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final preview = state.batchNamePreview;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Text(l10n.livestockFormSubtitle, style: muted),
            if (!state.isEdit)
              SegmentedButton<RegistrationMode>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: RegistrationMode.individual,
                    label: Text(l10n.livestockModeIndividual),
                  ),
                  ButtonSegment(
                    value: RegistrationMode.bulk,
                    label: Text(l10n.livestockModeBulk),
                  ),
                ],
                selected: {state.mode},
                onSelectionChanged: (value) => controller.setMode(value.single),
              ),
            if (!state.bulk) ...[
              TextField(
                controller: _tag,
                onChanged: controller.setTag,
                decoration: InputDecoration(
                  labelText: l10n.livestockFieldTag,
                  errorText: state.tagMissing ? required : null,
                ),
              ),
              TextField(
                controller: _name,
                onChanged: controller.setName,
                decoration: InputDecoration(
                  labelText: l10n.livestockFieldName,
                  errorText: state.nameMissing ? required : null,
                ),
              ),
            ] else ...[
              // In a batch the name is optional and becomes the base of the numbered names.
              TextField(
                controller: _name,
                onChanged: controller.setName,
                decoration: InputDecoration(
                  labelText: l10n.livestockBatchName,
                  hintText: l10n.livestockBatchNamePlaceholder,
                ),
              ),
              Text(
                preview == null
                    ? l10n.livestockBatchNameHint
                    : preview.$1 == preview.$2
                    ? l10n.livestockBatchNamePreviewOne(preview.$1)
                    : l10n.livestockBatchNamePreview(preview.$1, preview.$2),
                style: muted,
              ),
            ],
            _Choice<int>(
              fieldKey: const ValueKey('herd'),
              label: l10n.livestockFieldHerd,
              value: state.herdId,
              options: [for (final herd in state.herds) herd.id],
              optionLabel: (id) =>
                  state.herds.where((h) => h.id == id).firstOrNull?.name ?? '',
              error: state.herdMissing ? required : null,
              onChanged: (id) {
                if (id != null) controller.setHerd(id);
              },
            ),
            _Choice<int>(
              fieldKey: ValueKey('corral-${state.herdId}-${state.corralId}'),
              label: l10n.livestockFieldCorral,
              value: state.corralId,
              hint: l10n.livestockSelect,
              options: [for (final c in state.corralsOfHerd) c.id],
              optionLabel: (id) =>
                  state.corrals.where((c) => c.id == id).firstOrNull?.name ??
                  '',
              error: state.corralMissing ? required : null,
              onChanged: controller.setCorral,
            ),
            if (state.corralsOfHerd.isEmpty)
              // A Wrap so that, with large text, the button moves under the message.
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(l10n.livestockNoCorralsForHerd, style: muted),
                  TextButton(
                    onPressed: () => context.push(corralNewLocation),
                    child: Text(l10n.livestockCreateCorral),
                  ),
                ],
              ),
            _Choice<String>(
              fieldKey: const ValueKey('species'),
              label: l10n.livestockFieldSpecies,
              value: state.species,
              options: LivestockOptions.withCurrent(
                LivestockOptions.species,
                state.species,
              ),
              optionLabel: (v) => speciesLabel(l10n, v),
              onChanged: (v) {
                if (v != null) controller.setSpecies(v);
              },
            ),
            TextField(
              controller: _breed,
              onChanged: controller.setBreed,
              decoration: InputDecoration(
                labelText: l10n.livestockFieldBreed,
                errorText: state.breedMissing ? required : null,
              ),
            ),
            _Choice<String>(
              fieldKey: const ValueKey('gender'),
              label: l10n.livestockFieldGender,
              value: state.gender,
              options: LivestockOptions.withCurrent(
                LivestockOptions.gender,
                state.gender,
              ),
              optionLabel: (v) => genderLabel(l10n, v),
              onChanged: (v) {
                if (v != null) controller.setGender(v);
              },
            ),
            _Choice<String>(
              fieldKey: const ValueKey('status'),
              label: l10n.livestockFieldStatus,
              value: state.status,
              options: statusChoices(state.status),
              optionLabel: (v) => statusLabel(l10n, v),
              onChanged: (v) {
                if (v != null) controller.setStatus(v);
              },
            ),
            InkWell(
              onTap: () => _pickDate(state.birthDate),
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: l10n.livestockFieldBirthDate,
                  suffixIcon: state.birthDate.isEmpty
                      ? const Icon(Icons.calendar_today_outlined)
                      : IconButton(
                          tooltip: l10n.livestockClearDate,
                          icon: const Icon(Icons.close),
                          onPressed: () => controller.setBirthDate(''),
                        ),
                ),
                child: Text(
                  state.birthDate.isEmpty
                      ? l10n.livestockChooseDate
                      : state.birthDate,
                  style: state.birthDate.isEmpty ? muted : null,
                ),
              ),
            ),
            TextField(
              controller: _weight,
              onChanged: controller.setWeight,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: l10n.livestockFieldWeight,
                errorText: state.weightInvalid
                    ? l10n.livestockInvalidWeight
                    : null,
              ),
            ),
            if (state.bulk) ...[
              TextField(
                controller: _quantity,
                onChanged: controller.setQuantity,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  labelText: l10n.livestockQuantity,
                  errorText: state.quantityInvalid
                      ? l10n.livestockErrorBatchSize
                      : null,
                ),
              ),
              Text(l10n.livestockBulkHint, style: muted),
            ],
            _Choice<String?>(
              fieldKey: const ValueKey('source'),
              label: l10n.livestockFieldSource,
              value: state.source,
              hint: l10n.livestockSelect,
              options: [
                null,
                ...LivestockOptions.withCurrent(
                  LivestockOptions.source,
                  state.source,
                ),
              ],
              optionLabel: (v) =>
                  v == null ? l10n.livestockSelect : sourceLabel(l10n, v),
              onChanged: controller.setSource,
            ),
            _Choice<String?>(
              fieldKey: const ValueKey('ageRange'),
              label: l10n.livestockFieldAgeRange,
              value: state.ageRange,
              hint: l10n.livestockSelect,
              options: [
                null,
                ...LivestockOptions.withCurrent(
                  LivestockOptions.ageRange,
                  state.ageRange,
                ),
              ],
              optionLabel: (v) =>
                  v == null ? l10n.livestockSelect : ageRangeLabel(l10n, v),
              onChanged: controller.setAgeRange,
            ),
            _PhotoSection(animalId: widget.animalId),
            if (state.bulk) Text(l10n.livestockBulkPhotoHint, style: muted),
            FilledButton(
              onPressed: state.saving || state.uploading
                  ? null
                  : controller.save,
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

/// A dropdown over a fixed list of values.
class _Choice<T> extends StatelessWidget {
  const _Choice({
    required this.fieldKey,
    required this.label,
    required this.value,
    required this.options,
    required this.optionLabel,
    required this.onChanged,
    this.hint,
    this.error,
  });

  final Key fieldKey;
  final String label;
  final T? value;
  final List<T> options;
  final String Function(T option) optionLabel;
  final ValueChanged<T?> onChanged;
  final String? hint;
  final String? error;

  @override
  Widget build(BuildContext context) => DropdownButtonFormField<T>(
    key: fieldKey,
    initialValue: value,
    isExpanded: true,
    hint: hint == null ? null : Text(hint!),
    decoration: InputDecoration(labelText: label, errorText: error),
    items: [
      for (final option in options)
        DropdownMenuItem<T>(value: option, child: Text(optionLabel(option))),
    ],
    onChanged: onChanged,
  );
}

class _PhotoSection extends ConsumerWidget {
  const _PhotoSection({required this.animalId});

  final int? animalId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final provider = animalFormControllerProvider(animalId);
    final state = ref.watch(provider);
    final controller = ref.read(provider.notifier);
    final hasPhoto =
        state.photo != null || (state.imageUrl?.isNotEmpty ?? false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Text(l10n.livestockFieldPhoto, style: theme.textTheme.labelLarge),
        if (hasPhoto)
          AspectRatio(
            aspectRatio: 16 / 10,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: state.photo != null
                      ? Image.memory(state.photo!, fit: BoxFit.cover)
                      : AnimalPhoto(
                          imagePath: state.imageUrl,
                          aspectRatio: 16 / 10,
                        ),
                ),
                if (state.uploading)
                  Center(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surface.withValues(
                          alpha: 0.85,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          spacing: 8,
                          children: [
                            const SizedBox.square(
                              dimension: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                            Text(l10n.livestockPhotoUploading),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        // A Wrap, not a Row: with large text the two buttons go one under the other instead of
        // overflowing.
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton.icon(
              onPressed: state.uploading
                  ? null
                  : () => controller.pickPhoto(PhotoSource.camera),
              icon: const Icon(Icons.add_a_photo_outlined),
              label: Text(l10n.livestockPhotoTake),
            ),
            OutlinedButton.icon(
              onPressed: state.uploading
                  ? null
                  : () => controller.pickPhoto(PhotoSource.gallery),
              icon: const Icon(Icons.photo_library_outlined),
              label: Text(l10n.livestockPhotoChoose),
            ),
          ],
        ),
        if (hasPhoto && !state.uploading)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: controller.removePhoto,
              icon: const Icon(Icons.delete_outline),
              label: Text(l10n.livestockPhotoRemove),
            ),
          ),
      ],
    );
  }
}
