// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'AniTec';

  @override
  String get commonRetry => 'Retry';

  @override
  String get commonLoading => 'Loading…';

  @override
  String get commonShowPassword => 'Show password';

  @override
  String get commonHidePassword => 'Hide password';

  @override
  String get errorNetwork =>
      'Could not reach the server. Check your connection and try again.';

  @override
  String get errorUnauthorized =>
      'Your session is not valid. Please sign in again.';

  @override
  String get errorSessionExpired =>
      'Your session expired. Please sign in again.';

  @override
  String get errorForbidden => 'You do not have permission to do this.';

  @override
  String get errorNotFound => 'The requested item was not found.';

  @override
  String get errorConflict => 'This item already exists.';

  @override
  String get errorOutOfDate =>
      'This item was changed somewhere else. Review the new version before saving.';

  @override
  String get errorServer => 'The server had a problem. Please try again later.';

  @override
  String get errorUnknown => 'Something went wrong. Please try again.';

  @override
  String get errorFieldRequired => 'This field is required';

  @override
  String get languageLabel => 'Language';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageSpanish => 'Español';

  @override
  String get roleRancher => 'Rancher';

  @override
  String get roleVeterinarian => 'Veterinarian';

  @override
  String get authHeroChip => 'Livestock management';

  @override
  String get authHeroTitle => 'Care for every animal, from any field.';

  @override
  String get authHeroSubtitle =>
      'Records, health history and activities for ranchers and veterinarians.';

  @override
  String get authSignInTitle => 'Welcome back';

  @override
  String get authSignInSubtitle =>
      'Sign in to continue with your livestock records.';

  @override
  String get authSignInAction => 'Sign in';

  @override
  String get authUsername => 'Username';

  @override
  String get authPassword => 'Password';

  @override
  String get authInvalidCredentials => 'Invalid username or password.';

  @override
  String get authUnsupportedRole => 'This account type is not supported.';

  @override
  String get authReadTerms => 'Read the Terms of Service';

  @override
  String get termsTitle => 'Terms of Service';

  @override
  String get termsIntro =>
      'By creating an AniTec account you agree to the following terms. This text is a working draft prepared by the team and must be reviewed before publication.';

  @override
  String get termsSectionUseTitle => '1. Purpose';

  @override
  String get termsSectionUseBody =>
      'AniTec helps ranchers and veterinarians record animals, health events and farm activities. It does not replace professional veterinary judgment.';

  @override
  String get termsSectionAccountTitle => '2. Your account';

  @override
  String get termsSectionAccountBody =>
      'You are responsible for the accuracy of the information you register and for keeping your credentials private. Each account belongs to one person and one role.';

  @override
  String get termsSectionDataTitle => '3. Data and privacy';

  @override
  String get termsSectionDataBody =>
      'We store only the data needed to provide the service: your profile, your animals, farms, health records, activities and subscription information. Veterinarians can see only the ranchers who accepted their request, and a rancher can revoke that access at any time. We do not sell personal data.';

  @override
  String get termsSectionEthicsTitle => '4. Professional and ethical use';

  @override
  String get termsSectionEthicsBody =>
      'Users must register truthful health information and respect animal welfare. Veterinarians must follow the ethical principles of their profession and the applicable ACM/IEEE software engineering code of ethics for the use of this tool.';

  @override
  String get termsSectionPaymentsTitle => '5. Subscriptions and payments';

  @override
  String get termsSectionPaymentsBody =>
      'Paid plans are processed by Stripe. AniTec does not store card numbers. Current payments run in test mode.';

  @override
  String get termsSectionAvailabilityTitle => '6. Availability';

  @override
  String get termsSectionAvailabilityBody =>
      'The service is provided as is and may be unavailable during maintenance. Data saved on the device may be synchronized later when a connection is available.';

  @override
  String get termsSectionChangesTitle => '7. Changes';

  @override
  String get termsSectionChangesBody =>
      'These terms may change. We will notify users inside the app when they do.';

  @override
  String get menuMore => 'More options';

  @override
  String get menuTerms => 'Terms of Service';

  @override
  String get menuSignOut => 'Sign out';

  @override
  String homeGreeting(String name) {
    return 'Hello, $name';
  }

  @override
  String get homeSubtitle => 'This is how your livestock is doing.';

  @override
  String get homeAllFarms => 'All farms';

  @override
  String get homeFarmFilter => 'Farm';

  @override
  String get homeMetricAnimals => 'Animals';

  @override
  String get homeMetricAttention => 'Need attention';

  @override
  String get homeMetricAttentionCaption => 'Under observation or in treatment';

  @override
  String get homeMetricRecords => 'Health records';

  @override
  String get homeMetricFollowUps => 'Pending follow-ups';

  @override
  String get homeMetricUpcoming => 'Upcoming activities';

  @override
  String get homeUpcomingTitle => 'Upcoming activities';

  @override
  String get homeUpcomingEmpty => 'No upcoming activities.';

  @override
  String get homeRecentTitle => 'Recent health records';

  @override
  String get homeRecentEmpty => 'No health records yet.';

  @override
  String get homeOfflineBanner =>
      'You are offline. Showing the last data loaded.';

  @override
  String get homeRefreshFailedBanner =>
      'Could not refresh. Showing the last data loaded.';

  @override
  String get homeLoadingHint =>
      'Loading your livestock… the server can take up to a minute to wake up.';

  @override
  String get healthType => 'Type';

  @override
  String get healthDescription => 'Description';

  @override
  String get healthVeterinarian => 'Veterinarian';

  @override
  String get healthDiagnosis => 'Diagnosis';

  @override
  String get healthTreatment => 'Treatment';

  @override
  String get healthPrescription => 'Prescription';

  @override
  String get healthFollowUp => 'Follow-up notes';

  @override
  String get healthNextDue => 'Next due date';

  @override
  String get healthTagFollowUp => 'Follow-up';

  @override
  String get healthTagClosed => 'Closed';

  @override
  String get healthTypeIncident => 'Incident';

  @override
  String get healthTypeVaccine => 'Vaccine';

  @override
  String get healthTypeTreatment => 'Treatment';

  @override
  String get healthTypeDiagnosis => 'Diagnosis';

  @override
  String get healthTypeCheckup => 'Check-up';

  @override
  String get activityType => 'Type';

  @override
  String get activityStatus => 'Status';

  @override
  String get activityOverdue => 'Overdue';

  @override
  String get activityTypeHealth => 'Health';

  @override
  String get activityTypeVetVisit => 'Veterinary visit';

  @override
  String get activityTypeProduction => 'Production';

  @override
  String get activityTypeFinancial => 'Financial';

  @override
  String get activityTypeReproductive => 'Reproductive';

  @override
  String get activityTypeVaccination => 'Vaccination';

  @override
  String get activityTypeTreatmentFollowUp => 'Treatment follow-up';

  @override
  String get activityPriorityHigh => 'High';

  @override
  String get activityPriorityMedium => 'Medium';

  @override
  String get activityPriorityLow => 'Low';

  @override
  String get activityStatusPending => 'Pending';

  @override
  String get activityStatusScheduled => 'Scheduled';

  @override
  String get activityStatusCompleted => 'Completed';

  @override
  String get errorEmailTaken => 'This email is already registered.';

  @override
  String get errorUsernameTaken => 'This username is already taken.';

  @override
  String get authCreateAccount => 'Create an account';

  @override
  String get authSignUpTitle => 'Create your account';

  @override
  String get authSignUpSubtitle => 'Choose your role and fill in your details.';

  @override
  String get authSignUpAction => 'Create account';

  @override
  String get authRoleLabel => 'I am a';

  @override
  String get authFullName => 'Full name';

  @override
  String get authEmailOptional => 'Email (optional)';

  @override
  String get authConfirmPassword => 'Confirm password';

  @override
  String get authPasswordsDontMatch => 'The passwords do not match.';

  @override
  String get authEmailInvalid => 'Enter a valid email address.';

  @override
  String get authAcceptTerms => 'I accept the Terms of Service';

  @override
  String get authTermsRequired => 'You must accept the Terms of Service.';

  @override
  String get authHaveAccount => 'I already have an account';

  @override
  String get navHome => 'Home';

  @override
  String get navAnimals => 'Animals';

  @override
  String get navPatients => 'Patients';

  @override
  String get navHealth => 'Health';

  @override
  String get navActivities => 'Activities';

  @override
  String get navMore => 'More';

  @override
  String get scannerTooltip => 'Scan an animal tag';

  @override
  String get comingSoon => 'This section is being built.';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get moreLanguage => 'Language';

  @override
  String get moreSignOutTitle => 'Sign out?';

  @override
  String moreSignOutUnsynced(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count changes are not synced yet and will be lost if you sign out.',
      one: '1 change is not synced yet and will be lost if you sign out.',
    );
    return '$_temp0';
  }

  @override
  String syncPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes waiting to sync',
      one: '1 change waiting to sync',
    );
    return '$_temp0';
  }

  @override
  String syncFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes could not be synced',
      one: '1 change could not be synced',
    );
    return '$_temp0';
  }

  @override
  String get syncRetry => 'Retry';

  @override
  String get syncDiscard => 'Discard';

  @override
  String get recordPendingSync => 'Pending sync';

  @override
  String get conflictTitle => 'This item changed somewhere else';

  @override
  String get conflictBody =>
      'It was changed after you opened it. These are the fields that differ. Choose which version to keep.';

  @override
  String get conflictMine => 'Yours';

  @override
  String get conflictServer => 'Server';

  @override
  String get conflictKeepMine => 'Keep mine';

  @override
  String get conflictUseServer => 'Use the server\'s version';

  @override
  String get fieldTag => 'Tag';

  @override
  String get fieldName => 'Name';

  @override
  String get fieldSpecies => 'Species';

  @override
  String get fieldBreed => 'Breed';

  @override
  String get fieldGender => 'Gender';

  @override
  String get fieldBirthDate => 'Birth date';

  @override
  String get fieldWeight => 'Weight';

  @override
  String get fieldStatus => 'Status';

  @override
  String get fieldSource => 'Source';

  @override
  String get fieldAgeRange => 'Age range';

  @override
  String get fieldType => 'Type';

  @override
  String get fieldDate => 'Date';

  @override
  String get fieldDescription => 'Description';

  @override
  String get fieldVeterinarian => 'Veterinarian';

  @override
  String get fieldDiagnosis => 'Diagnosis';

  @override
  String get fieldTreatment => 'Treatment';

  @override
  String get fieldPrescription => 'Prescription';

  @override
  String get fieldFollowUp => 'Follow-up notes';

  @override
  String get fieldNextDueDate => 'Next due date';

  @override
  String get fieldTitle => 'Title';

  @override
  String get fieldPriority => 'Priority';

  @override
  String get fieldCategory => 'Category';

  @override
  String get fieldAmount => 'Amount';

  @override
  String get livestockSave => 'Save';

  @override
  String get livestockEdit => 'Edit';

  @override
  String get livestockDelete => 'Delete';

  @override
  String get livestockSearch => 'Search';

  @override
  String get livestockConfirmDeleteTitle => 'Confirm deletion';

  @override
  String get livestockSearchHint =>
      'Search by code, name, species, breed, farm or status';

  @override
  String get livestockFilters => 'Filters';

  @override
  String get livestockFilterHerd => 'Farm';

  @override
  String get livestockFilterCorral => 'Corral';

  @override
  String get livestockFilterSpecies => 'Animal type';

  @override
  String get livestockFilterStatus => 'Status';

  @override
  String get livestockAllHerds => 'All farms';

  @override
  String get livestockAllCorrals => 'All corrals';

  @override
  String get livestockAllSpecies => 'All types';

  @override
  String get livestockAllStatuses => 'All statuses';

  @override
  String get livestockClearFilters => 'Clear filters';

  @override
  String livestockAnimalsCount(int shown, int total) {
    return '$shown of $total animals';
  }

  @override
  String get livestockAnimalsEmpty => 'No animals registered yet.';

  @override
  String get livestockAnimalsEmptySearch => 'No animals match your search.';

  @override
  String get livestockAnimalsArchivedEmpty => 'There are no archived animals.';

  @override
  String get livestockAnimalsNew => 'New animal';

  @override
  String get livestockTabActive => 'Active';

  @override
  String livestockTabArchived(int count) {
    return 'Archived ($count)';
  }

  @override
  String livestockSelectedCount(int count) {
    return '$count selected';
  }

  @override
  String get livestockSelectAll => 'Select all';

  @override
  String get livestockClearSelection => 'Clear selection';

  @override
  String get livestockChangeStatus => 'Change status';

  @override
  String get livestockArchive => 'Archive';

  @override
  String get livestockRestore => 'Restore to the herd';

  @override
  String get livestockArchiveSelected => 'Archive selected';

  @override
  String get livestockRestoreSelected => 'Restore selected (change status)';

  @override
  String get livestockDeleteSelected => 'Delete selected';

  @override
  String get livestockStatusDialogTitle => 'Set status for selected animals';

  @override
  String livestockConfirmDeleteOne(String name) {
    return 'Delete $name? This cannot be undone.';
  }

  @override
  String livestockConfirmDeleteMany(int count) {
    return 'Delete $count animals? This cannot be undone.';
  }

  @override
  String livestockConfirmStatus(int count, String status) {
    return 'Mark $count animals as $status?';
  }

  @override
  String livestockConfirmArchiveOne(String name) {
    return 'Archive $name? The record and its history are kept, but it leaves the herd counts. You can restore it later.';
  }

  @override
  String livestockConfirmArchiveMany(int count) {
    return 'Archive $count animals? Their records and history are kept, but they leave the herd counts. You can restore them later.';
  }

  @override
  String get livestockSaved => 'Changes saved.';

  @override
  String get livestockArchived => 'Archived. You can find it under Archived.';

  @override
  String get livestockRestored => 'Restored to the herd as healthy.';

  @override
  String get livestockDeleted => 'Deleted.';

  @override
  String get livestockPendingSelectHint =>
      'Animals waiting to sync cannot be changed yet.';

  @override
  String get livestockDetailTitle => 'Animal record';

  @override
  String get livestockNoPhoto => 'No photo';

  @override
  String get livestockNotFound => 'This animal is not available.';

  @override
  String get livestockFieldTag => 'Code';

  @override
  String get livestockFieldName => 'Name';

  @override
  String get livestockFieldSpecies => 'Animal type';

  @override
  String get livestockFieldBreed => 'Breed';

  @override
  String get livestockFieldGender => 'Sex';

  @override
  String get livestockFieldBirthDate => 'Birth date';

  @override
  String get livestockFieldWeight => 'Weight (kg)';

  @override
  String get livestockFieldStatus => 'Status';

  @override
  String get livestockFieldHerd => 'Farm';

  @override
  String get livestockFieldCorral => 'Corral';

  @override
  String get livestockFieldSource => 'Origin';

  @override
  String get livestockFieldAgeRange => 'Approximate age';

  @override
  String get livestockFieldPhoto => 'Photo';

  @override
  String get livestockNoBirthDate => 'No date';

  @override
  String get livestockNoCorral => 'No corral';

  @override
  String get livestockSelect => 'Select';

  @override
  String get livestockFormNew => 'Register animal';

  @override
  String get livestockFormEdit => 'Edit animal';

  @override
  String get livestockFormSubtitle =>
      'Complete the record to start tracking this animal.';

  @override
  String get livestockModeIndividual => 'Individual';

  @override
  String get livestockModeBulk => 'Several (corral)';

  @override
  String get livestockQuantity => 'Number of animals';

  @override
  String get livestockBulkHint =>
      'One record is created per animal, with a code generated from the corral name.';

  @override
  String get livestockBatchName => 'Base name (optional)';

  @override
  String get livestockBatchNamePlaceholder => 'e.g. polloComercio';

  @override
  String get livestockBatchNameHint =>
      'Each animal gets this name followed by a number (polloComercio-001, polloComercio-002…). Leave it empty to use the generated code.';

  @override
  String livestockBatchNamePreview(String first, String last) {
    return 'Names: $first … $last. The numbering continues after the last one already used.';
  }

  @override
  String livestockBatchNamePreviewOne(String name) {
    return 'Name: $name';
  }

  @override
  String get livestockBulkPhotoHint =>
      'We recommend a photo of the corral with all the animals, not of a single one.';

  @override
  String get livestockNoCorralsForHerd => 'This farm has no corrals yet.';

  @override
  String get livestockCreateCorral => 'Create a corral';

  @override
  String get livestockChooseDate => 'Choose date';

  @override
  String get livestockClearDate => 'Clear date';

  @override
  String get livestockInvalidWeight => 'Enter a valid weight';

  @override
  String get livestockErrorPlacement =>
      'The corral does not belong to the selected farm.';

  @override
  String get livestockErrorBatchSize => 'Enter a number between 1 and 500.';

  @override
  String get livestockSavedOffline =>
      'Saved on this device. It will be sent when you are back online.';

  @override
  String livestockBatchCreated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count animals registered.',
      one: '1 animal registered.',
    );
    return '$_temp0';
  }

  @override
  String get livestockPhotoTake => 'Take photo';

  @override
  String get livestockPhotoChoose => 'Choose from gallery';

  @override
  String get livestockPhotoRemove => 'Remove photo';

  @override
  String get livestockPhotoUploading => 'Uploading photo…';

  @override
  String get livestockPhotoError =>
      'The photo could not be uploaded. Try again.';

  @override
  String get livestockPhotoCameraDenied =>
      'Camera permission was denied. You can still choose a photo from the gallery.';

  @override
  String get livestockPhotoCameraUnavailable =>
      'No camera is available on this device.';

  @override
  String get livestockStatusHealthy => 'Healthy';

  @override
  String get livestockStatusObservation => 'Under observation';

  @override
  String get livestockStatusInTreatment => 'In treatment';

  @override
  String get livestockStatusSold => 'Sold';

  @override
  String get livestockStatusArchived => 'Archived';

  @override
  String get livestockSpeciesCattle => 'Cattle';

  @override
  String get livestockSpeciesSheep => 'Sheep';

  @override
  String get livestockSpeciesGoat => 'Goat';

  @override
  String get livestockSpeciesPig => 'Pig';

  @override
  String get livestockSpeciesHorse => 'Horse';

  @override
  String get livestockSpeciesChicken => 'Chicken';

  @override
  String get livestockSpeciesDuck => 'Duck';

  @override
  String get livestockSpeciesHen => 'Hen';

  @override
  String get livestockSpeciesTurkey => 'Turkey';

  @override
  String get livestockSpeciesGuineaPig => 'Guinea pig';

  @override
  String get livestockSpeciesOther => 'Other';

  @override
  String get livestockGenderFemale => 'Female';

  @override
  String get livestockGenderMale => 'Male';

  @override
  String get livestockGenderMixed => 'Mixed';

  @override
  String get livestockSourcePurchased => 'Purchased';

  @override
  String get livestockSourceBornOnFarm => 'Born on the farm';

  @override
  String get livestockSourceDonation => 'Donation';

  @override
  String get livestockSourceOther => 'Other';

  @override
  String get livestockAgeYoung => 'Young';

  @override
  String get livestockAgeJuvenile => 'Juvenile';

  @override
  String get livestockAgeAdult => 'Adult';

  @override
  String get livestockHerdTypePoultry => 'Poultry';

  @override
  String get livestockHerdsTitle => 'Farms';

  @override
  String get livestockHerdsSubtitle => 'Manage your farms and livestock units.';

  @override
  String get livestockHerdsEmpty => 'No farms registered yet.';

  @override
  String get livestockHerdsNew => 'New farm';

  @override
  String get livestockHerdFormNew => 'New farm';

  @override
  String get livestockHerdFormEdit => 'Edit farm';

  @override
  String get livestockHerdFormSubtitle =>
      'Farms group your corrals and animals.';

  @override
  String get livestockHerdName => 'Farm name';

  @override
  String get livestockHerdLocation => 'Location';

  @override
  String get livestockHerdOwner => 'Owner';

  @override
  String get livestockHerdMainType => 'Main livestock';

  @override
  String livestockHerdConfirmDelete(String name) {
    return 'Delete the farm $name?';
  }

  @override
  String get livestockHerdDeleteBlocked =>
      'This farm still has corrals or animals. Move or delete them first.';

  @override
  String livestockCountCorrals(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count corrals',
      one: '1 corral',
    );
    return '$_temp0';
  }

  @override
  String livestockCountAnimals(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count animals',
      one: '1 animal',
    );
    return '$_temp0';
  }

  @override
  String get livestockCorralsTitle => 'Corrals';

  @override
  String get livestockCorralsSubtitle =>
      'Manage the physical corrals inside your farms.';

  @override
  String get livestockCorralsEmpty => 'No corrals registered yet.';

  @override
  String get livestockCorralsNew => 'New corral';

  @override
  String get livestockCorralFormNew => 'New corral';

  @override
  String get livestockCorralFormEdit => 'Edit corral';

  @override
  String get livestockCorralFormSubtitle =>
      'Animals are registered inside a corral.';

  @override
  String get livestockCorralName => 'Corral name';

  @override
  String get livestockCorralHerd => 'Farm';

  @override
  String get livestockCorralNoHerds => 'Create a farm first to add corrals.';

  @override
  String livestockCorralConfirmDelete(String name) {
    return 'Delete the corral $name?';
  }

  @override
  String livestockCorralConfirmDeleteWithAnimals(String name, int count) {
    return 'Delete the corral $name? Its $count animals will be left without a corral.';
  }

  @override
  String get sanitaryEmpty => 'No health records yet.';

  @override
  String get sanitaryNoMatches => 'No records match the filters.';

  @override
  String get sanitaryNew => 'New record';

  @override
  String get sanitaryFilterAllTypes => 'All';

  @override
  String get sanitaryFilterAnimal => 'Animal';

  @override
  String get sanitaryFilterAllAnimals => 'All animals';

  @override
  String get sanitaryEdit => 'Edit';

  @override
  String get sanitaryDelete => 'Delete';

  @override
  String get sanitaryMoreActions => 'More actions';

  @override
  String get sanitaryDeleteTitle => 'Confirm deletion';

  @override
  String get sanitaryDeleteConfirm =>
      'Delete this health record? This cannot be undone.';

  @override
  String get sanitaryDeleted => 'Record deleted';

  @override
  String get sanitaryFormNew => 'New health record';

  @override
  String get sanitaryFormEdit => 'Edit health record';

  @override
  String get sanitaryFormSubtitle =>
      'Register an incident, vaccine, treatment or check-up.';

  @override
  String get sanitaryNoAnimals =>
      'Register an animal first to add health records.';

  @override
  String get sanitaryAnimal => 'Animal';

  @override
  String get sanitarySelect => 'Select';

  @override
  String get sanitaryDate => 'Date';

  @override
  String get sanitaryNextDueOptional => 'Next due date (optional)';

  @override
  String get sanitaryNextDueInvalid =>
      'The next check must be a day after the date of the record.';

  @override
  String get sanitaryChooseDate => 'Choose date';

  @override
  String get sanitaryClearDate => 'Clear date';

  @override
  String get sanitarySave => 'Save';

  @override
  String get sanitarySaveError => 'The record could not be saved.';

  @override
  String get sanitarySaved => 'Record saved';

  @override
  String get sanitarySavedOffline =>
      'Saved on this device. It will sync when you are back online.';

  @override
  String sanitaryFollowUpActivityTitle(String animal) {
    return 'Follow-up check: $animal';
  }

  @override
  String get activitiesEmpty => 'No activities scheduled.';

  @override
  String get activitiesNoMatches => 'No activities match the filter.';

  @override
  String get activitiesNew => 'New activity';

  @override
  String get activitiesFilterAll => 'All';

  @override
  String get activitiesFilterOpen => 'Open';

  @override
  String get activitiesFilterAttended => 'Attended';

  @override
  String get activitiesFilterCancelled => 'Cancelled';

  @override
  String get activitiesStatusCancelled => 'Cancelled';

  @override
  String get activitiesAttend => 'Mark as attended';

  @override
  String get activitiesReschedule => 'Reschedule';

  @override
  String get activitiesEdit => 'Edit';

  @override
  String get activitiesDelete => 'Delete';

  @override
  String get activitiesMoreActions => 'More actions';

  @override
  String get activitiesCancelAction => 'Cancel activity';

  @override
  String activitiesCancelConfirm(String title) {
    return 'Cancel $title? It stays in your list as cancelled and you will get no more reminders for it.';
  }

  @override
  String get activitiesKeep => 'Keep it';

  @override
  String get activitiesDeleteTitle => 'Confirm deletion';

  @override
  String activitiesDeleteConfirm(String title) {
    return 'Delete the activity \"$title\"? This cannot be undone.';
  }

  @override
  String get activitiesAttendedMessage => 'Activity marked as attended';

  @override
  String get activitiesRescheduledMessage => 'Activity rescheduled';

  @override
  String get activitiesCancelledMessage => 'Activity cancelled';

  @override
  String get activitiesDeletedMessage => 'Activity deleted';

  @override
  String get activitiesDatePast => 'The date cannot be in the past.';

  @override
  String get activitiesChooseDate => 'Choose date';

  @override
  String get activitiesFormNew => 'New activity';

  @override
  String get activitiesFormEdit => 'Edit activity';

  @override
  String get activitiesFormSubtitle =>
      'Schedule a task for the farm or for a client.';

  @override
  String get activitiesTitleLabel => 'Title';

  @override
  String get activitiesDateLabel => 'Date';

  @override
  String get activitiesPriorityLabel => 'Priority';

  @override
  String get activitiesClientLabel => 'Client';

  @override
  String get activitiesSelect => 'Select';

  @override
  String get activitiesNoClients =>
      'You have no active clients yet. A rancher must accept your request before you can schedule activities for them.';

  @override
  String get activitiesSave => 'Save';

  @override
  String get activitiesSaveError => 'The activity could not be saved.';

  @override
  String get activitiesSaved => 'Activity saved';

  @override
  String get activitiesSavedOffline =>
      'Saved on this device. It will sync when you are back online.';

  @override
  String get remindersTitle => 'Activity reminders';

  @override
  String get remindersSubtitle =>
      'A notification at 8:00 on the day of each pending activity.';

  @override
  String get remindersBlocked =>
      'Notifications are turned off for AniTec on this device, so reminders will not appear. Your activities are still saved.';

  @override
  String get remindersEnable => 'Turn on notifications';

  @override
  String get remindersChannelName => 'Activity reminders';

  @override
  String get remindersChannelDescription =>
      'Reminders of the activities due today.';

  @override
  String remindersText(String type, String priority) {
    return 'Today · $type · $priority priority';
  }

  @override
  String get consentMoreTitle => 'Veterinarians';

  @override
  String get consentTitle => 'Veterinarian access';

  @override
  String get consentSubtitle =>
      'Decide which veterinarians can see and record data about your animals.';

  @override
  String get consentEmpty => 'No veterinarian has asked for access yet.';

  @override
  String get consentSectionPending => 'Requests';

  @override
  String get consentSectionActive => 'With access';

  @override
  String get consentSectionClosed => 'Closed';

  @override
  String consentRequestedOn(String date) {
    return 'Requested on $date';
  }

  @override
  String get consentAccept => 'Accept';

  @override
  String get consentReject => 'Reject';

  @override
  String get consentRevoke => 'Revoke access';

  @override
  String consentRevokeConfirm(String name) {
    return 'Revoke the access of $name? They will stop seeing and recording data about your animals. What they recorded before stays.';
  }

  @override
  String get consentAcceptedMessage => 'Request accepted';

  @override
  String get consentRejectedMessage => 'Request rejected';

  @override
  String get consentRevokedMessage => 'Access revoked';

  @override
  String get consentStatusPending => 'Pending';

  @override
  String get consentStatusAccepted => 'Has access';

  @override
  String get consentStatusRejected => 'Rejected';

  @override
  String get consentStatusRevoked => 'Revoked';

  @override
  String get consentStatusClosed => 'Closed';

  @override
  String get veterinaryHomeSubtitle =>
      'An overview of your clients and their animals.';

  @override
  String get veterinaryRequestAccess => 'Request access';

  @override
  String get veterinaryReviewRecords => 'Review records';

  @override
  String get veterinarySelectClient => 'Client';

  @override
  String get veterinaryAllClients => 'All clients';

  @override
  String get veterinaryMetricClients => 'Clients';

  @override
  String get veterinaryMetricAttention => 'Need attention';

  @override
  String get veterinaryMetricRecords => 'Clinical records';

  @override
  String get veterinaryMetricFollowUps => 'Pending follow-ups';

  @override
  String get veterinaryMetricUpcoming => 'Upcoming activities';

  @override
  String get veterinaryOverviewTitle => 'Your clients';

  @override
  String get veterinaryViewAll => 'View all';

  @override
  String get veterinaryClientsTitle => 'Clients';

  @override
  String get veterinaryClientsSubtitle =>
      'Ranchers whose animals you look after.';

  @override
  String get veterinaryClientsEmpty =>
      'You have no clients yet. Ask a rancher for access to start.';

  @override
  String get veterinaryAddClientSubtitle =>
      'Ask a rancher for access to see their farms and animals. They decide whether to accept.';

  @override
  String get veterinarySearchRanchers => 'Search by name or username';

  @override
  String get veterinaryNoRanchers => 'No ranchers available to ask.';

  @override
  String get veterinaryRequestSent =>
      'Request sent. You will see their data once they accept.';

  @override
  String get veterinaryWaitingAcceptance =>
      'Waiting for the rancher to accept.';

  @override
  String get veterinaryRequestClosed => 'The rancher did not grant access.';

  @override
  String get veterinaryWithdrawRequest => 'Withdraw request';

  @override
  String veterinaryConfirmWithdraw(String name) {
    return 'Withdraw your request to $name?';
  }

  @override
  String get veterinaryRemoveClient => 'Remove client';

  @override
  String veterinaryConfirmRemove(String name) {
    return 'Remove $name from your clients? You will stop seeing their farms, animals and records.';
  }

  @override
  String get veterinaryNoAlerts => 'No alerts';

  @override
  String get veterinaryNoFarms => 'No farms';

  @override
  String get veterinaryViewPatients => 'View patients';

  @override
  String veterinaryFarmsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count farms',
      one: '1 farm',
    );
    return '$_temp0';
  }

  @override
  String veterinaryAnimalsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count animals',
      one: '1 animal',
    );
    return '$_temp0';
  }

  @override
  String veterinaryAlertsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count alerts',
      one: '1 alert',
    );
    return '$_temp0';
  }

  @override
  String veterinarySpeciesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count species',
      one: '1 species',
    );
    return '$_temp0';
  }

  @override
  String veterinaryRecordsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count records',
      one: '1 record',
    );
    return '$_temp0';
  }

  @override
  String veterinaryFollowUpsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count follow-ups',
      one: '1 follow-up',
    );
    return '$_temp0';
  }

  @override
  String veterinaryRanchersFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ranchers found',
      one: '1 rancher found',
    );
    return '$_temp0';
  }

  @override
  String get veterinaryPatientsPickClient =>
      'Add a client to see their patients.';

  @override
  String veterinaryPatientsContext(String farms, String animals) {
    return '$farms · $animals shown';
  }

  @override
  String get veterinaryPatientsEmpty => 'No patients match.';

  @override
  String get veterinarySearchPatients => 'Search by name, tag or breed';

  @override
  String get veterinaryViewHistory => 'View history';

  @override
  String get veterinaryHistoryTitle => 'Clinical history';

  @override
  String get veterinaryHistoryRecordsTitle => 'Health records';

  @override
  String get veterinaryHistoryEmpty => 'This animal has no health records yet.';

  @override
  String get veterinaryHistoryActivitiesTitle => 'Client activities';

  @override
  String get veterinaryHistoryActivitiesEmpty =>
      'No activities scheduled for this client.';

  @override
  String get veterinaryHistoryNewRecord => 'New record';

  @override
  String get veterinaryHistoryNewActivity => 'New activity';

  @override
  String get veterinaryHistoryNotFound => 'This animal is not available.';

  @override
  String veterinaryWeightKg(String weight) {
    return '$weight kg';
  }

  @override
  String get veterinaryAnimalStatusHealthy => 'Healthy';

  @override
  String get veterinaryAnimalStatusObservation => 'Under observation';

  @override
  String get veterinaryAnimalStatusInTreatment => 'In treatment';

  @override
  String get veterinaryAnimalStatusSold => 'Sold';

  @override
  String get veterinaryAnimalStatusArchived => 'Archived';

  @override
  String get financialNavTitle => 'Finance';

  @override
  String get financialTitle => 'Financial management';

  @override
  String get financialSubtitle => 'Income, expenses and profitability.';

  @override
  String get financialNew => 'New transaction';

  @override
  String get financialEmpty => 'No financial transactions registered.';

  @override
  String get financialEmptyFiltered => 'No transactions match the filters.';

  @override
  String get financialIncome => 'Income';

  @override
  String get financialExpenses => 'Expenses';

  @override
  String get financialBalance => 'Balance';

  @override
  String get financialSummaryFiltered => 'Totals of the filtered transactions';

  @override
  String get financialType => 'Type';

  @override
  String get financialCategory => 'Category';

  @override
  String get financialAmount => 'Amount';

  @override
  String get financialDate => 'Date';

  @override
  String get financialDescription => 'Description';

  @override
  String get financialDescriptionHint =>
      'Transaction detail, receipt or reason';

  @override
  String get financialDetail => 'Details';

  @override
  String get financialDetailTitle => 'Transaction detail';

  @override
  String get financialConfirmDeleteTitle => 'Confirm deletion';

  @override
  String get financialConfirmDelete =>
      'Do you want to delete this transaction?';

  @override
  String get financialFormNew => 'Register transaction';

  @override
  String get financialFormEdit => 'Edit transaction';

  @override
  String get financialFormSubtitle =>
      'Record income or expenses to keep the production balance updated.';

  @override
  String get financialAmountInvalid =>
      'Enter an amount greater than 0 with up to two decimals.';

  @override
  String get financialTypeIncome => 'Income';

  @override
  String get financialTypeExpense => 'Expense';

  @override
  String get financialCategoryMilk => 'Milk sales';

  @override
  String get financialCategoryLivestock => 'Livestock sales';

  @override
  String get financialCategoryFeed => 'Feed';

  @override
  String get financialCategoryVeterinary => 'Veterinary';

  @override
  String get financialCategoryTransport => 'Transport';

  @override
  String get financialCategoryOther => 'Other';

  @override
  String get financialEdit => 'Edit';

  @override
  String get financialDelete => 'Delete';

  @override
  String get financialSave => 'Save';

  @override
  String get financialClose => 'Close';

  @override
  String get financialFilterTitle => 'Filters';

  @override
  String get financialFilterAll => 'All';

  @override
  String get financialFilterDates => 'Date range';

  @override
  String financialFilterRange(String from, String to) {
    return '$from to $to';
  }

  @override
  String get financialFilterClear => 'Clear filters';

  @override
  String financialCurrencyAmount(String amount) {
    return 'S/ $amount';
  }

  @override
  String get financialSavedOffline =>
      'No connection: the transaction is saved on this device and will be sent later.';

  @override
  String get analyticsNavTitle => 'Analytics';

  @override
  String get analyticsTitle => 'Analytics';

  @override
  String get analyticsSubtitle => 'Indicators and traceability.';

  @override
  String get analyticsAnimals => 'Registered animals';

  @override
  String get analyticsAlerts => 'Health alerts';

  @override
  String get analyticsRecords => 'Health records';

  @override
  String get analyticsClients => 'Assigned clients';

  @override
  String get analyticsPatients => 'Monitored patients';

  @override
  String analyticsActiveFarms(int count) {
    return '$count active farms';
  }

  @override
  String analyticsHealthyCount(int count) {
    return '$count healthy';
  }

  @override
  String analyticsBalance(String amount) {
    return 'Balance $amount';
  }

  @override
  String analyticsFarmsFollowed(int count) {
    return '$count farms followed';
  }

  @override
  String analyticsNeedAttention(int count) {
    return '$count need attention';
  }

  @override
  String analyticsPendingFollowUps(int count) {
    return '$count pending follow-ups';
  }

  @override
  String get analyticsChipProduction => 'Production';

  @override
  String get analyticsChipHealth => 'Health';

  @override
  String get analyticsChipClients => 'Clients';

  @override
  String get analyticsChipFinance => 'Finance';

  @override
  String get analyticsChipActivities => 'Activities';

  @override
  String get analyticsHerdStatus => 'Herd status';

  @override
  String get analyticsRecordsByType => 'Records by type';

  @override
  String get analyticsAnimalsBySpecies => 'Animals by species';

  @override
  String get analyticsRecordsOverTime => 'Health records over time';

  @override
  String get analyticsFinances => 'Income and expenses';

  @override
  String get analyticsVisitsByHerd => 'Health visits by farm';

  @override
  String get analyticsActivitiesByStatus => 'Activities by status';

  @override
  String get analyticsKindOther => 'Other';

  @override
  String get analyticsNoData => 'No data yet.';

  @override
  String get analyticsStatusHealthy => 'Healthy';

  @override
  String get analyticsStatusObservation => 'Under observation';

  @override
  String get analyticsStatusInTreatment => 'In treatment';

  @override
  String analyticsChartSummary(String title, String values) {
    return '$title: $values';
  }

  @override
  String get devicesNavTitle => 'IoT devices';

  @override
  String get devicesTitle => 'IoT devices';

  @override
  String get devicesSubtitle =>
      'Basic readings from sensors linked to farms or livestock animals.';

  @override
  String get devicesNew => 'Add device';

  @override
  String get devicesEmpty => 'No devices linked to your farms or animals.';

  @override
  String get devicesSerial => 'Serial number';

  @override
  String get devicesLocation => 'Location';

  @override
  String devicesLocationFarm(String name) {
    return 'Farm: $name';
  }

  @override
  String devicesLocationAnimal(String name) {
    return 'Animal: $name';
  }

  @override
  String get devicesUnassigned => 'Unassigned';

  @override
  String get devicesReadings => 'Readings';

  @override
  String devicesReadingsCount(int count) {
    return '$count registered';
  }

  @override
  String get devicesLatest => 'Latest';

  @override
  String get devicesNoReadings => 'No readings';

  @override
  String get devicesLatestReading => 'Last reading';

  @override
  String get devicesHistory => 'History';

  @override
  String get devicesHistoryTitle => 'Reading history';

  @override
  String get devicesHistoryEmpty =>
      'This device has not reported any readings yet.';

  @override
  String get devicesConfirmDeleteTitle => 'Confirm deletion';

  @override
  String devicesConfirmDelete(String name) {
    return 'Delete the device \"$name\"? This cannot be undone.';
  }

  @override
  String get devicesFormNew => 'Add IoT device';

  @override
  String get devicesFormEdit => 'Edit IoT device';

  @override
  String get devicesFormSubtitle =>
      'Register the device and assign it to a farm or livestock animal.';

  @override
  String get devicesName => 'Name';

  @override
  String get devicesNameHint => 'E.g. Sensor collar 01';

  @override
  String get devicesType => 'Type';

  @override
  String get devicesSerialHint => 'E.g. IOT-ANI-001';

  @override
  String get devicesStatus => 'Status';

  @override
  String get devicesAssignTo => 'Assign to';

  @override
  String get devicesFarm => 'Farm';

  @override
  String get devicesAnimal => 'Animal';

  @override
  String get devicesSelect => 'Select';

  @override
  String get devicesTypeScale => 'Scale';

  @override
  String get devicesTypeCollar => 'Smart collar';

  @override
  String get devicesTypeEarTag => 'Identification ear tag';

  @override
  String get devicesTypeThermalCamera => 'Thermal camera';

  @override
  String get devicesTypeWeatherStation => 'Weather station';

  @override
  String get devicesTypeEnvironmental => 'Environmental sensor';

  @override
  String get devicesStatusOnline => 'Online';

  @override
  String get devicesStatusMaintenance => 'Maintenance';

  @override
  String get devicesStatusOffline => 'Offline';

  @override
  String get devicesMetricWeight => 'Weight';

  @override
  String get devicesMetricTemperature => 'Temperature';

  @override
  String get devicesMetricHumidity => 'Humidity';

  @override
  String get devicesMetricHeartRate => 'Heart rate';

  @override
  String get devicesEdit => 'Edit';

  @override
  String get devicesDelete => 'Delete';

  @override
  String get devicesSave => 'Save';

  @override
  String get devicesCancel => 'Cancel';

  @override
  String get subscriptionsTitle => 'Subscriptions';

  @override
  String get subscriptionsCurrent => 'Current plan';

  @override
  String get subscriptionsNone =>
      'You do not have an active plan yet. Choose one below.';

  @override
  String get subscriptionsUnknownPlan => 'Active plan';

  @override
  String subscriptionsSince(String date) {
    return 'Since $date';
  }

  @override
  String get subscriptionsStatusActive => 'Active';

  @override
  String get subscriptionsPlans => 'Available plans';

  @override
  String get subscriptionsPlansEmpty =>
      'There are no plans available right now.';

  @override
  String subscriptionsPriceMonth(String price) {
    return '$price per month';
  }

  @override
  String subscriptionsAnimalsLimit(int count) {
    return 'Animal limit: $count';
  }

  @override
  String get subscriptionsCurrentPlanTag => 'Your current plan';

  @override
  String get subscriptionsSubscribe => 'Subscribe';

  @override
  String get subscriptionsSwitch => 'Switch to this plan';

  @override
  String get subscriptionsCheckoutNote =>
      'You will pay on Stripe\'s secure page, in your browser. Then you come back to AniTec.';

  @override
  String get subscriptionsNoBrowser =>
      'No browser is available to complete the payment.';

  @override
  String get subscriptionsPayments => 'Payment history';

  @override
  String get subscriptionsPaymentsEmpty => 'There are no payments yet.';

  @override
  String get subscriptionsPaymentPaid => 'Paid';

  @override
  String get subscriptionsPaymentPending => 'Pending';

  @override
  String get subscriptionsPaymentFailed => 'Failed';

  @override
  String get subscriptionsPaymentRefunded => 'Refunded';

  @override
  String get subscriptionsPaymentOther => 'Not completed';

  @override
  String get subscriptionsResultTitle => 'Subscription';

  @override
  String get subscriptionsResultConfirming => 'Confirming your payment…';

  @override
  String get subscriptionsResultSuccess => 'Payment confirmed';

  @override
  String subscriptionsResultSuccessBody(String plan) {
    return 'Your $plan plan is now active.';
  }

  @override
  String get subscriptionsResultSuccessBodyGeneric =>
      'Your subscription is now active.';

  @override
  String get subscriptionsResultCancelled => 'Payment cancelled';

  @override
  String get subscriptionsResultCancelledBody => 'You were not charged.';

  @override
  String get subscriptionsResultMissing =>
      'The payment could not be identified. Open Subscriptions to check your plan.';

  @override
  String get subscriptionsResultNotCompleted =>
      'Stripe has not confirmed this payment yet. If you already paid, try again in a moment.';

  @override
  String get subscriptionsResultRetry => 'Try again';

  @override
  String get subscriptionsResultDone => 'Back to subscriptions';

  @override
  String get scannerTitle => 'Scan animal tag';

  @override
  String get scannerHint =>
      'Point the camera at the code on the animal tag (QR or barcode).';

  @override
  String get scannerPermission =>
      'The camera is needed to read tag codes. You can also type the code below.';

  @override
  String get scannerDenied =>
      'Camera access was denied. You can allow it, or type the code below.';

  @override
  String get scannerUnavailable =>
      'The camera is not available on this device. Type the tag code below.';

  @override
  String get scannerGrant => 'Allow camera';

  @override
  String get scannerFound => 'Animal found';

  @override
  String scannerNotFound(String code) {
    return 'No animal with the code \"$code\" in your records.';
  }

  @override
  String get scannerOpen => 'Open record';

  @override
  String get scannerAgain => 'Scan again';

  @override
  String get scannerManualTitle => 'Or type the code';

  @override
  String get scannerManualLabel => 'Tag code';

  @override
  String get scannerLookup => 'Look up';

  @override
  String get scannerStatusHealthy => 'Healthy';

  @override
  String get scannerStatusObservation => 'Under observation';

  @override
  String get scannerStatusInTreatment => 'In treatment';

  @override
  String get scannerStatusSold => 'Sold';

  @override
  String get scannerStatusArchived => 'Archived';
}
