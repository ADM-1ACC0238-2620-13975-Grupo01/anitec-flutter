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
}
