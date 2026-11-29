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
