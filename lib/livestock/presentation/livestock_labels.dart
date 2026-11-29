// Feature context: localized labels of the Spanish values the API stores for livestock.

import '../../core/designsystem/status_colors.dart';
import '../../l10n/app_localizations.dart';
import '../domain/animal_status.dart';

/// Label of an animal status; a status the app does not know is shown as stored.
String statusLabel(AppLocalizations l10n, String raw) =>
    switch (AnimalStatus.fromApi(raw)) {
      AnimalStatus.healthy => l10n.livestockStatusHealthy,
      AnimalStatus.observation => l10n.livestockStatusObservation,
      AnimalStatus.inTreatment => l10n.livestockStatusInTreatment,
      AnimalStatus.sold => l10n.livestockStatusSold,
      AnimalStatus.archived => l10n.livestockStatusArchived,
      AnimalStatus.unknown => raw,
    };

/// Same coloring as the web: healthy green, sold blue, anything that needs attention amber.
Severity severityOf(AnimalStatus status) => switch (status) {
  AnimalStatus.healthy => Severity.success,
  AnimalStatus.sold => Severity.info,
  AnimalStatus.observation || AnimalStatus.inTreatment => Severity.warn,
  AnimalStatus.archived || AnimalStatus.unknown => Severity.neutral,
};

/// Label of a species; values the app does not know are shown as stored.
String speciesLabel(AppLocalizations l10n, String value) =>
    switch (value.toLowerCase()) {
      'bovino' => l10n.livestockSpeciesCattle,
      'ovino' => l10n.livestockSpeciesSheep,
      'caprino' => l10n.livestockSpeciesGoat,
      'porcino' => l10n.livestockSpeciesPig,
      'equino' => l10n.livestockSpeciesHorse,
      'pollo' => l10n.livestockSpeciesChicken,
      'pato' => l10n.livestockSpeciesDuck,
      'gallina' => l10n.livestockSpeciesHen,
      'pavo' => l10n.livestockSpeciesTurkey,
      'cuy' => l10n.livestockSpeciesGuineaPig,
      'otro' => l10n.livestockSpeciesOther,
      _ => value,
    };

String genderLabel(AppLocalizations l10n, String value) =>
    switch (value.toLowerCase()) {
      'hembra' => l10n.livestockGenderFemale,
      'macho' => l10n.livestockGenderMale,
      'mixto' => l10n.livestockGenderMixed,
      _ => value,
    };

String sourceLabel(AppLocalizations l10n, String value) =>
    switch (value.toLowerCase()) {
      'comprado' => l10n.livestockSourcePurchased,
      'nacido en la finca' => l10n.livestockSourceBornOnFarm,
      'donacion' || 'donación' => l10n.livestockSourceDonation,
      'otro' => l10n.livestockSourceOther,
      _ => value,
    };

String ageRangeLabel(AppLocalizations l10n, String value) =>
    switch (value.toLowerCase()) {
      'cria' || 'cría' => l10n.livestockAgeYoung,
      'juvenil' => l10n.livestockAgeJuvenile,
      'adulto' => l10n.livestockAgeAdult,
      _ => value,
    };

/// Label of the main livestock of a farm.
String herdTypeLabel(AppLocalizations l10n, String value) =>
    switch (value.toLowerCase()) {
      'aves' => l10n.livestockHerdTypePoultry,
      'mixto' => l10n.livestockGenderMixed,
      _ => speciesLabel(l10n, value),
    };
