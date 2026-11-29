// Feature context: localized names of the record fields shown in an edit conflict (US-032).

import '../../l10n/app_localizations.dart';

/// The localized label of an API field, or the key itself when it has none (so a new field is shown
/// rather than hidden). Keys are the ones of `conflictFieldKeys`.
String fieldLabel(AppLocalizations l10n, String key) => switch (key) {
  'tag' => l10n.fieldTag,
  'name' => l10n.fieldName,
  'species' => l10n.fieldSpecies,
  'breed' => l10n.fieldBreed,
  'gender' => l10n.fieldGender,
  'birthDate' => l10n.fieldBirthDate,
  'weight' => l10n.fieldWeight,
  'status' => l10n.fieldStatus,
  'source' => l10n.fieldSource,
  'ageRange' => l10n.fieldAgeRange,
  'type' => l10n.fieldType,
  'date' => l10n.fieldDate,
  'description' => l10n.fieldDescription,
  'veterinarian' => l10n.fieldVeterinarian,
  'diagnosis' => l10n.fieldDiagnosis,
  'treatment' => l10n.fieldTreatment,
  'prescription' => l10n.fieldPrescription,
  'followUp' => l10n.fieldFollowUp,
  'nextDueDate' => l10n.fieldNextDueDate,
  'title' => l10n.fieldTitle,
  'priority' => l10n.fieldPriority,
  'category' => l10n.fieldCategory,
  'amount' => l10n.fieldAmount,
  _ => key,
};
