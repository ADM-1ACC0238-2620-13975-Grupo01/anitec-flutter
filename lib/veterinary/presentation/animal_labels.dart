// Feature context: labels and colors of the status of an animal on the veterinarian screens.

import '../../core/designsystem/status_colors.dart';
import '../../l10n/app_localizations.dart';
import '../../livestock/domain/animal_status.dart';
import '../../livestock/domain/livestock.dart';

/// Localized status of an animal. The API stores the text in mixed languages, so a status the app does
/// not know is shown as it came.
String animalStatusLabel(AppLocalizations l10n, Animal animal) =>
    switch (animal.healthStatus) {
      AnimalStatus.healthy => l10n.veterinaryAnimalStatusHealthy,
      AnimalStatus.observation => l10n.veterinaryAnimalStatusObservation,
      AnimalStatus.inTreatment => l10n.veterinaryAnimalStatusInTreatment,
      AnimalStatus.sold => l10n.veterinaryAnimalStatusSold,
      AnimalStatus.archived => l10n.veterinaryAnimalStatusArchived,
      AnimalStatus.unknown => animal.status,
    };

/// Healthy is green, observation amber, treatment red; sold is blue, anything else neutral.
Severity animalStatusSeverity(Animal animal) => switch (animal.healthStatus) {
  AnimalStatus.healthy => Severity.success,
  AnimalStatus.observation => Severity.warn,
  AnimalStatus.inTreatment => Severity.danger,
  AnimalStatus.sold => Severity.info,
  AnimalStatus.archived || AnimalStatus.unknown => Severity.neutral,
};
