// Feature context: health event form (US-014, US-015, US-016, US-019).

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/designsystem/components.dart';
import '../../core/i18n/error_messages.dart';
import '../../core/network/app_error.dart';
import '../../core/sync/conflict_dialog.dart';
import '../../l10n/app_localizations.dart';
import '../../livestock/domain/livestock.dart';
import '../domain/health_event.dart';
import 'date_field.dart';
import 'health_form_controller.dart';
import 'health_list_controller.dart';
import 'health_record_card.dart';

/// Form to register a health event (for [animalId] when given) or, with [eventId], to edit one. A new
/// record is saved offline when there is no connection; an edit needs one.
class HealthFormScreen extends ConsumerWidget {
  const HealthFormScreen({super.key, this.animalId, this.eventId});

  final int? animalId;
  final int? eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final args = HealthFormArgs(animalId: animalId, eventId: eventId);
    final provider = healthFormControllerProvider(args);
    final state = ref.watch(provider);
    final controller = ref.read(provider.notifier);
    final animals = [...?ref.watch(healthAnimalsProvider).value]
      ..sort((a, b) => a.name.compareTo(b.name));
    String followUpTitle(String animal) =>
        l10n.sanitaryFollowUpActivityTitle(animal);

    ref.listen(provider.select((s) => s.closed), (_, closed) {
      if (!closed) return;
      final outcome = ref.read(provider).outcome;
      if (outcome != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              outcome == HealthSaveOutcome.queued
                  ? l10n.sanitarySavedOffline
                  : l10n.sanitarySaved,
            ),
          ),
        );
      }
      Navigator.of(context).maybePop();
    });
    ref.listen(provider.select((s) => s.conflict), (_, conflict) async {
      if (conflict == null) return;
      final choice = await showSaveConflictDialog(context, conflict);
      switch (choice) {
        case ConflictChoice.keepMine:
          await controller.keepMine(followUpTitle);
        case ConflictChoice.useServer:
          controller.keepServer();
        case null:
          controller.dismissConflict();
      }
    });

    final error = state.error;
    final revision = state.revision;
    final dropdownAnimal = animals.any((a) => a.id == state.animalId)
        ? state.animalId
        : null;
    final required = l10n.errorFieldRequired;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          state.isEdit ? l10n.sanitaryFormEdit : l10n.sanitaryFormNew,
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 16,
              children: [
                SectionChip(l10n.navHealth),
                Text(
                  l10n.sanitaryFormSubtitle,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                if (animals.isEmpty)
                  Text(
                    l10n.sanitaryNoAnimals,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                DropdownButtonFormField<int>(
                  key: ValueKey('animal-$dropdownAnimal-$revision'),
                  initialValue: dropdownAnimal,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: l10n.sanitaryAnimal,
                    hintText: l10n.sanitarySelect,
                    errorText: state.animalMissing ? required : null,
                  ),
                  items: [
                    for (final animal in animals)
                      DropdownMenuItem(
                        value: animal.id,
                        child: Text(_animalLabel(animal)),
                      ),
                  ],
                  onChanged: (value) {
                    if (value != null) controller.onAnimalChange(value);
                  },
                ),
                DropdownButtonFormField<String>(
                  key: ValueKey('type-${state.type}-$revision'),
                  initialValue: state.type,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: l10n.healthType),
                  items: [
                    for (final type in {...HealthTypes.all, state.type})
                      DropdownMenuItem(
                        value: type,
                        child: Text(healthTypeLabel(l10n, type)),
                      ),
                  ],
                  onChanged: (value) {
                    if (value != null) controller.onTypeChange(value);
                  },
                ),
                DateField(
                  label: l10n.sanitaryDate,
                  value: state.date,
                  onChanged: controller.onDateChange,
                  chooseTooltip: l10n.sanitaryChooseDate,
                  errorText: state.dateMissing ? required : null,
                ),
                DateField(
                  label: l10n.sanitaryNextDueOptional,
                  value: state.nextDueDate,
                  onChanged: controller.onNextDueDateChange,
                  chooseTooltip: l10n.sanitaryChooseDate,
                  clearTooltip: l10n.sanitaryClearDate,
                  startAt: state.date,
                  errorText: state.nextDueInvalid
                      ? l10n.sanitaryNextDueInvalid
                      : null,
                ),
                _TextField(
                  key: ValueKey('veterinarian-$revision'),
                  label: l10n.healthVeterinarian,
                  initialValue: state.veterinarian,
                  onChanged: controller.onVeterinarianChange,
                  errorText: state.veterinarianMissing ? required : null,
                ),
                _TextField(
                  key: ValueKey('description-$revision'),
                  label: l10n.healthDescription,
                  initialValue: state.description,
                  onChanged: controller.onDescriptionChange,
                  errorText: state.descriptionMissing ? required : null,
                  minLines: 3,
                ),
                _TextField(
                  key: ValueKey('diagnosis-$revision'),
                  label: l10n.healthDiagnosis,
                  initialValue: state.diagnosis,
                  onChanged: controller.onDiagnosisChange,
                  minLines: 2,
                ),
                _TextField(
                  key: ValueKey('treatment-$revision'),
                  label: l10n.healthTreatment,
                  initialValue: state.treatment,
                  onChanged: controller.onTreatmentChange,
                  minLines: 2,
                ),
                _TextField(
                  key: ValueKey('prescription-$revision'),
                  label: l10n.healthPrescription,
                  initialValue: state.prescription,
                  onChanged: controller.onPrescriptionChange,
                  minLines: 2,
                ),
                _TextField(
                  key: ValueKey('followUp-$revision'),
                  label: l10n.healthFollowUp,
                  initialValue: state.followUp,
                  onChanged: controller.onFollowUpChange,
                  minLines: 2,
                ),
                if (error != null)
                  ErrorMessage(
                    error is ValidationError
                        ? l10n.sanitarySaveError
                        : appErrorMessage(l10n, error),
                  ),
                FilledButton(
                  onPressed: state.saving
                      ? null
                      : () => controller.save(followUpTitle),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                  child: state.saving
                      ? const SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(l10n.sanitarySave),
                ),
                OutlinedButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                  child: Text(l10n.commonCancel),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// "Name · tag", or just the name when the animal has no tag.
  static String _animalLabel(Animal animal) =>
      animal.tag.isEmpty ? animal.name : '${animal.name} · ${animal.tag}';
}

/// Text field that starts from [initialValue] and reports every edit.
class _TextField extends StatelessWidget {
  const _TextField({
    super.key,
    required this.label,
    required this.initialValue,
    required this.onChanged,
    this.errorText,
    this.minLines = 1,
  });

  final String label;
  final String initialValue;
  final ValueChanged<String> onChanged;
  final String? errorText;
  final int minLines;

  @override
  Widget build(BuildContext context) => TextFormField(
    initialValue: initialValue,
    onChanged: onChanged,
    minLines: minLines,
    maxLines: minLines == 1 ? 1 : null,
    keyboardType: minLines == 1 ? TextInputType.text : TextInputType.multiline,
    textCapitalization: TextCapitalization.sentences,
    decoration: InputDecoration(labelText: label, errorText: errorText),
  );
}
