import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
    Locale('es', '419'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'AniTec'**
  String get appName;

  /// No description provided for @commonRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get commonRetry;

  /// No description provided for @commonLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get commonLoading;

  /// No description provided for @commonShowPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get commonShowPassword;

  /// No description provided for @commonHidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get commonHidePassword;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the server. Check your connection and try again.'**
  String get errorNetwork;

  /// No description provided for @errorUnauthorized.
  ///
  /// In en, this message translates to:
  /// **'Your session is not valid. Please sign in again.'**
  String get errorUnauthorized;

  /// No description provided for @errorSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session expired. Please sign in again.'**
  String get errorSessionExpired;

  /// No description provided for @errorForbidden.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to do this.'**
  String get errorForbidden;

  /// No description provided for @errorNotFound.
  ///
  /// In en, this message translates to:
  /// **'The requested item was not found.'**
  String get errorNotFound;

  /// No description provided for @errorConflict.
  ///
  /// In en, this message translates to:
  /// **'This item already exists.'**
  String get errorConflict;

  /// No description provided for @errorOutOfDate.
  ///
  /// In en, this message translates to:
  /// **'This item was changed somewhere else. Review the new version before saving.'**
  String get errorOutOfDate;

  /// No description provided for @errorServer.
  ///
  /// In en, this message translates to:
  /// **'The server had a problem. Please try again later.'**
  String get errorServer;

  /// No description provided for @errorUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorUnknown;

  /// No description provided for @errorFieldRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get errorFieldRequired;

  /// No description provided for @languageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageLabel;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageSpanish.
  ///
  /// In en, this message translates to:
  /// **'Español'**
  String get languageSpanish;

  /// No description provided for @roleRancher.
  ///
  /// In en, this message translates to:
  /// **'Rancher'**
  String get roleRancher;

  /// No description provided for @roleVeterinarian.
  ///
  /// In en, this message translates to:
  /// **'Veterinarian'**
  String get roleVeterinarian;

  /// No description provided for @authHeroChip.
  ///
  /// In en, this message translates to:
  /// **'Livestock management'**
  String get authHeroChip;

  /// No description provided for @authHeroTitle.
  ///
  /// In en, this message translates to:
  /// **'Care for every animal, from any field.'**
  String get authHeroTitle;

  /// No description provided for @authHeroSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Records, health history and activities for ranchers and veterinarians.'**
  String get authHeroSubtitle;

  /// No description provided for @authSignInTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get authSignInTitle;

  /// No description provided for @authSignInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to continue with your livestock records.'**
  String get authSignInSubtitle;

  /// No description provided for @authSignInAction.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get authSignInAction;

  /// No description provided for @authUsername.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get authUsername;

  /// No description provided for @authPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPassword;

  /// No description provided for @authInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Invalid username or password.'**
  String get authInvalidCredentials;

  /// No description provided for @authUnsupportedRole.
  ///
  /// In en, this message translates to:
  /// **'This account type is not supported.'**
  String get authUnsupportedRole;

  /// No description provided for @authReadTerms.
  ///
  /// In en, this message translates to:
  /// **'Read the Terms of Service'**
  String get authReadTerms;

  /// No description provided for @termsTitle.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get termsTitle;

  /// No description provided for @termsIntro.
  ///
  /// In en, this message translates to:
  /// **'By creating an AniTec account you agree to the following terms. This text is a working draft prepared by the team and must be reviewed before publication.'**
  String get termsIntro;

  /// No description provided for @termsSectionUseTitle.
  ///
  /// In en, this message translates to:
  /// **'1. Purpose'**
  String get termsSectionUseTitle;

  /// No description provided for @termsSectionUseBody.
  ///
  /// In en, this message translates to:
  /// **'AniTec helps ranchers and veterinarians record animals, health events and farm activities. It does not replace professional veterinary judgment.'**
  String get termsSectionUseBody;

  /// No description provided for @termsSectionAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'2. Your account'**
  String get termsSectionAccountTitle;

  /// No description provided for @termsSectionAccountBody.
  ///
  /// In en, this message translates to:
  /// **'You are responsible for the accuracy of the information you register and for keeping your credentials private. Each account belongs to one person and one role.'**
  String get termsSectionAccountBody;

  /// No description provided for @termsSectionDataTitle.
  ///
  /// In en, this message translates to:
  /// **'3. Data and privacy'**
  String get termsSectionDataTitle;

  /// No description provided for @termsSectionDataBody.
  ///
  /// In en, this message translates to:
  /// **'We store only the data needed to provide the service: your profile, your animals, farms, health records, activities and subscription information. Veterinarians can see only the ranchers who accepted their request, and a rancher can revoke that access at any time. We do not sell personal data.'**
  String get termsSectionDataBody;

  /// No description provided for @termsSectionEthicsTitle.
  ///
  /// In en, this message translates to:
  /// **'4. Professional and ethical use'**
  String get termsSectionEthicsTitle;

  /// No description provided for @termsSectionEthicsBody.
  ///
  /// In en, this message translates to:
  /// **'Users must register truthful health information and respect animal welfare. Veterinarians must follow the ethical principles of their profession and the applicable ACM/IEEE software engineering code of ethics for the use of this tool.'**
  String get termsSectionEthicsBody;

  /// No description provided for @termsSectionPaymentsTitle.
  ///
  /// In en, this message translates to:
  /// **'5. Subscriptions and payments'**
  String get termsSectionPaymentsTitle;

  /// No description provided for @termsSectionPaymentsBody.
  ///
  /// In en, this message translates to:
  /// **'Paid plans are processed by Stripe. AniTec does not store card numbers. Current payments run in test mode.'**
  String get termsSectionPaymentsBody;

  /// No description provided for @termsSectionAvailabilityTitle.
  ///
  /// In en, this message translates to:
  /// **'6. Availability'**
  String get termsSectionAvailabilityTitle;

  /// No description provided for @termsSectionAvailabilityBody.
  ///
  /// In en, this message translates to:
  /// **'The service is provided as is and may be unavailable during maintenance. Data saved on the device may be synchronized later when a connection is available.'**
  String get termsSectionAvailabilityBody;

  /// No description provided for @termsSectionChangesTitle.
  ///
  /// In en, this message translates to:
  /// **'7. Changes'**
  String get termsSectionChangesTitle;

  /// No description provided for @termsSectionChangesBody.
  ///
  /// In en, this message translates to:
  /// **'These terms may change. We will notify users inside the app when they do.'**
  String get termsSectionChangesBody;

  /// No description provided for @menuMore.
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get menuMore;

  /// No description provided for @menuTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get menuTerms;

  /// No description provided for @menuSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get menuSignOut;

  /// No description provided for @homeGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}'**
  String homeGreeting(String name);

  /// No description provided for @homeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'This is how your livestock is doing.'**
  String get homeSubtitle;

  /// No description provided for @homeAllFarms.
  ///
  /// In en, this message translates to:
  /// **'All farms'**
  String get homeAllFarms;

  /// No description provided for @homeFarmFilter.
  ///
  /// In en, this message translates to:
  /// **'Farm'**
  String get homeFarmFilter;

  /// No description provided for @homeMetricAnimals.
  ///
  /// In en, this message translates to:
  /// **'Animals'**
  String get homeMetricAnimals;

  /// No description provided for @homeMetricAttention.
  ///
  /// In en, this message translates to:
  /// **'Need attention'**
  String get homeMetricAttention;

  /// No description provided for @homeMetricAttentionCaption.
  ///
  /// In en, this message translates to:
  /// **'Under observation or in treatment'**
  String get homeMetricAttentionCaption;

  /// No description provided for @homeMetricRecords.
  ///
  /// In en, this message translates to:
  /// **'Health records'**
  String get homeMetricRecords;

  /// No description provided for @homeMetricFollowUps.
  ///
  /// In en, this message translates to:
  /// **'Pending follow-ups'**
  String get homeMetricFollowUps;

  /// No description provided for @homeMetricUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming activities'**
  String get homeMetricUpcoming;

  /// No description provided for @homeUpcomingTitle.
  ///
  /// In en, this message translates to:
  /// **'Upcoming activities'**
  String get homeUpcomingTitle;

  /// No description provided for @homeUpcomingEmpty.
  ///
  /// In en, this message translates to:
  /// **'No upcoming activities.'**
  String get homeUpcomingEmpty;

  /// No description provided for @homeRecentTitle.
  ///
  /// In en, this message translates to:
  /// **'Recent health records'**
  String get homeRecentTitle;

  /// No description provided for @homeRecentEmpty.
  ///
  /// In en, this message translates to:
  /// **'No health records yet.'**
  String get homeRecentEmpty;

  /// No description provided for @homeOfflineBanner.
  ///
  /// In en, this message translates to:
  /// **'You are offline. Showing the last data loaded.'**
  String get homeOfflineBanner;

  /// No description provided for @homeRefreshFailedBanner.
  ///
  /// In en, this message translates to:
  /// **'Could not refresh. Showing the last data loaded.'**
  String get homeRefreshFailedBanner;

  /// No description provided for @homeLoadingHint.
  ///
  /// In en, this message translates to:
  /// **'Loading your livestock… the server can take up to a minute to wake up.'**
  String get homeLoadingHint;

  /// No description provided for @healthType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get healthType;

  /// No description provided for @healthDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get healthDescription;

  /// No description provided for @healthVeterinarian.
  ///
  /// In en, this message translates to:
  /// **'Veterinarian'**
  String get healthVeterinarian;

  /// No description provided for @healthDiagnosis.
  ///
  /// In en, this message translates to:
  /// **'Diagnosis'**
  String get healthDiagnosis;

  /// No description provided for @healthTreatment.
  ///
  /// In en, this message translates to:
  /// **'Treatment'**
  String get healthTreatment;

  /// No description provided for @healthPrescription.
  ///
  /// In en, this message translates to:
  /// **'Prescription'**
  String get healthPrescription;

  /// No description provided for @healthFollowUp.
  ///
  /// In en, this message translates to:
  /// **'Follow-up notes'**
  String get healthFollowUp;

  /// No description provided for @healthNextDue.
  ///
  /// In en, this message translates to:
  /// **'Next due date'**
  String get healthNextDue;

  /// No description provided for @healthTagFollowUp.
  ///
  /// In en, this message translates to:
  /// **'Follow-up'**
  String get healthTagFollowUp;

  /// No description provided for @healthTagClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get healthTagClosed;

  /// No description provided for @healthTypeIncident.
  ///
  /// In en, this message translates to:
  /// **'Incident'**
  String get healthTypeIncident;

  /// No description provided for @healthTypeVaccine.
  ///
  /// In en, this message translates to:
  /// **'Vaccine'**
  String get healthTypeVaccine;

  /// No description provided for @healthTypeTreatment.
  ///
  /// In en, this message translates to:
  /// **'Treatment'**
  String get healthTypeTreatment;

  /// No description provided for @healthTypeDiagnosis.
  ///
  /// In en, this message translates to:
  /// **'Diagnosis'**
  String get healthTypeDiagnosis;

  /// No description provided for @healthTypeCheckup.
  ///
  /// In en, this message translates to:
  /// **'Check-up'**
  String get healthTypeCheckup;

  /// No description provided for @activityType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get activityType;

  /// No description provided for @activityStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get activityStatus;

  /// No description provided for @activityOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get activityOverdue;

  /// No description provided for @activityTypeHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get activityTypeHealth;

  /// No description provided for @activityTypeVetVisit.
  ///
  /// In en, this message translates to:
  /// **'Veterinary visit'**
  String get activityTypeVetVisit;

  /// No description provided for @activityTypeProduction.
  ///
  /// In en, this message translates to:
  /// **'Production'**
  String get activityTypeProduction;

  /// No description provided for @activityTypeFinancial.
  ///
  /// In en, this message translates to:
  /// **'Financial'**
  String get activityTypeFinancial;

  /// No description provided for @activityTypeReproductive.
  ///
  /// In en, this message translates to:
  /// **'Reproductive'**
  String get activityTypeReproductive;

  /// No description provided for @activityTypeVaccination.
  ///
  /// In en, this message translates to:
  /// **'Vaccination'**
  String get activityTypeVaccination;

  /// No description provided for @activityTypeTreatmentFollowUp.
  ///
  /// In en, this message translates to:
  /// **'Treatment follow-up'**
  String get activityTypeTreatmentFollowUp;

  /// No description provided for @activityPriorityHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get activityPriorityHigh;

  /// No description provided for @activityPriorityMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get activityPriorityMedium;

  /// No description provided for @activityPriorityLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get activityPriorityLow;

  /// No description provided for @activityStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get activityStatusPending;

  /// No description provided for @activityStatusScheduled.
  ///
  /// In en, this message translates to:
  /// **'Scheduled'**
  String get activityStatusScheduled;

  /// No description provided for @activityStatusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get activityStatusCompleted;

  /// No description provided for @errorEmailTaken.
  ///
  /// In en, this message translates to:
  /// **'This email is already registered.'**
  String get errorEmailTaken;

  /// No description provided for @errorUsernameTaken.
  ///
  /// In en, this message translates to:
  /// **'This username is already taken.'**
  String get errorUsernameTaken;

  /// No description provided for @authCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create an account'**
  String get authCreateAccount;

  /// No description provided for @authSignUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get authSignUpTitle;

  /// No description provided for @authSignUpSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your role and fill in your details.'**
  String get authSignUpSubtitle;

  /// No description provided for @authSignUpAction.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get authSignUpAction;

  /// No description provided for @authRoleLabel.
  ///
  /// In en, this message translates to:
  /// **'I am a'**
  String get authRoleLabel;

  /// No description provided for @authFullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get authFullName;

  /// No description provided for @authEmailOptional.
  ///
  /// In en, this message translates to:
  /// **'Email (optional)'**
  String get authEmailOptional;

  /// No description provided for @authConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get authConfirmPassword;

  /// No description provided for @authPasswordsDontMatch.
  ///
  /// In en, this message translates to:
  /// **'The passwords do not match.'**
  String get authPasswordsDontMatch;

  /// No description provided for @authEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get authEmailInvalid;

  /// No description provided for @authAcceptTerms.
  ///
  /// In en, this message translates to:
  /// **'I accept the Terms of Service'**
  String get authAcceptTerms;

  /// No description provided for @authTermsRequired.
  ///
  /// In en, this message translates to:
  /// **'You must accept the Terms of Service.'**
  String get authTermsRequired;

  /// No description provided for @authHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'I already have an account'**
  String get authHaveAccount;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navAnimals.
  ///
  /// In en, this message translates to:
  /// **'Animals'**
  String get navAnimals;

  /// No description provided for @navPatients.
  ///
  /// In en, this message translates to:
  /// **'Patients'**
  String get navPatients;

  /// No description provided for @navHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get navHealth;

  /// No description provided for @navActivities.
  ///
  /// In en, this message translates to:
  /// **'Activities'**
  String get navActivities;

  /// No description provided for @navMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get navMore;

  /// No description provided for @scannerTooltip.
  ///
  /// In en, this message translates to:
  /// **'Scan an animal tag'**
  String get scannerTooltip;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'This section is being built.'**
  String get comingSoon;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @moreLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get moreLanguage;

  /// No description provided for @moreSignOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get moreSignOutTitle;

  /// No description provided for @moreSignOutUnsynced.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 change is not synced yet and will be lost if you sign out.} other{{count} changes are not synced yet and will be lost if you sign out.}}'**
  String moreSignOutUnsynced(int count);

  /// No description provided for @syncPending.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 change waiting to sync} other{{count} changes waiting to sync}}'**
  String syncPending(int count);

  /// No description provided for @syncFailed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 change could not be synced} other{{count} changes could not be synced}}'**
  String syncFailed(int count);

  /// No description provided for @syncRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get syncRetry;

  /// No description provided for @syncDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get syncDiscard;

  /// No description provided for @recordPendingSync.
  ///
  /// In en, this message translates to:
  /// **'Pending sync'**
  String get recordPendingSync;

  /// No description provided for @conflictTitle.
  ///
  /// In en, this message translates to:
  /// **'This item changed somewhere else'**
  String get conflictTitle;

  /// No description provided for @conflictBody.
  ///
  /// In en, this message translates to:
  /// **'It was changed after you opened it. These are the fields that differ. Choose which version to keep.'**
  String get conflictBody;

  /// No description provided for @conflictMine.
  ///
  /// In en, this message translates to:
  /// **'Yours'**
  String get conflictMine;

  /// No description provided for @conflictServer.
  ///
  /// In en, this message translates to:
  /// **'Server'**
  String get conflictServer;

  /// No description provided for @conflictKeepMine.
  ///
  /// In en, this message translates to:
  /// **'Keep mine'**
  String get conflictKeepMine;

  /// No description provided for @conflictUseServer.
  ///
  /// In en, this message translates to:
  /// **'Use the server\'s version'**
  String get conflictUseServer;

  /// No description provided for @fieldTag.
  ///
  /// In en, this message translates to:
  /// **'Tag'**
  String get fieldTag;

  /// No description provided for @fieldName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get fieldName;

  /// No description provided for @fieldSpecies.
  ///
  /// In en, this message translates to:
  /// **'Species'**
  String get fieldSpecies;

  /// No description provided for @fieldBreed.
  ///
  /// In en, this message translates to:
  /// **'Breed'**
  String get fieldBreed;

  /// No description provided for @fieldGender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get fieldGender;

  /// No description provided for @fieldBirthDate.
  ///
  /// In en, this message translates to:
  /// **'Birth date'**
  String get fieldBirthDate;

  /// No description provided for @fieldWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get fieldWeight;

  /// No description provided for @fieldStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get fieldStatus;

  /// No description provided for @fieldSource.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get fieldSource;

  /// No description provided for @fieldAgeRange.
  ///
  /// In en, this message translates to:
  /// **'Age range'**
  String get fieldAgeRange;

  /// No description provided for @fieldType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get fieldType;

  /// No description provided for @fieldDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get fieldDate;

  /// No description provided for @fieldDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get fieldDescription;

  /// No description provided for @fieldVeterinarian.
  ///
  /// In en, this message translates to:
  /// **'Veterinarian'**
  String get fieldVeterinarian;

  /// No description provided for @fieldDiagnosis.
  ///
  /// In en, this message translates to:
  /// **'Diagnosis'**
  String get fieldDiagnosis;

  /// No description provided for @fieldTreatment.
  ///
  /// In en, this message translates to:
  /// **'Treatment'**
  String get fieldTreatment;

  /// No description provided for @fieldPrescription.
  ///
  /// In en, this message translates to:
  /// **'Prescription'**
  String get fieldPrescription;

  /// No description provided for @fieldFollowUp.
  ///
  /// In en, this message translates to:
  /// **'Follow-up notes'**
  String get fieldFollowUp;

  /// No description provided for @fieldNextDueDate.
  ///
  /// In en, this message translates to:
  /// **'Next due date'**
  String get fieldNextDueDate;

  /// No description provided for @fieldTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get fieldTitle;

  /// No description provided for @fieldPriority.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get fieldPriority;

  /// No description provided for @fieldCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get fieldCategory;

  /// No description provided for @fieldAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get fieldAmount;

  /// No description provided for @livestockSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get livestockSave;

  /// No description provided for @livestockEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get livestockEdit;

  /// No description provided for @livestockDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get livestockDelete;

  /// No description provided for @livestockSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get livestockSearch;

  /// No description provided for @livestockConfirmDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm deletion'**
  String get livestockConfirmDeleteTitle;

  /// No description provided for @livestockSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by code, name, species, breed, farm or status'**
  String get livestockSearchHint;

  /// No description provided for @livestockFilters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get livestockFilters;

  /// No description provided for @livestockFilterHerd.
  ///
  /// In en, this message translates to:
  /// **'Farm'**
  String get livestockFilterHerd;

  /// No description provided for @livestockFilterCorral.
  ///
  /// In en, this message translates to:
  /// **'Corral'**
  String get livestockFilterCorral;

  /// No description provided for @livestockFilterSpecies.
  ///
  /// In en, this message translates to:
  /// **'Animal type'**
  String get livestockFilterSpecies;

  /// No description provided for @livestockFilterStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get livestockFilterStatus;

  /// No description provided for @livestockAllHerds.
  ///
  /// In en, this message translates to:
  /// **'All farms'**
  String get livestockAllHerds;

  /// No description provided for @livestockAllCorrals.
  ///
  /// In en, this message translates to:
  /// **'All corrals'**
  String get livestockAllCorrals;

  /// No description provided for @livestockAllSpecies.
  ///
  /// In en, this message translates to:
  /// **'All types'**
  String get livestockAllSpecies;

  /// No description provided for @livestockAllStatuses.
  ///
  /// In en, this message translates to:
  /// **'All statuses'**
  String get livestockAllStatuses;

  /// No description provided for @livestockClearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get livestockClearFilters;

  /// No description provided for @livestockAnimalsCount.
  ///
  /// In en, this message translates to:
  /// **'{shown} of {total} animals'**
  String livestockAnimalsCount(int shown, int total);

  /// No description provided for @livestockAnimalsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No animals registered yet.'**
  String get livestockAnimalsEmpty;

  /// No description provided for @livestockAnimalsEmptySearch.
  ///
  /// In en, this message translates to:
  /// **'No animals match your search.'**
  String get livestockAnimalsEmptySearch;

  /// No description provided for @livestockAnimalsArchivedEmpty.
  ///
  /// In en, this message translates to:
  /// **'There are no archived animals.'**
  String get livestockAnimalsArchivedEmpty;

  /// No description provided for @livestockAnimalsNew.
  ///
  /// In en, this message translates to:
  /// **'New animal'**
  String get livestockAnimalsNew;

  /// No description provided for @livestockTabActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get livestockTabActive;

  /// No description provided for @livestockTabArchived.
  ///
  /// In en, this message translates to:
  /// **'Archived ({count})'**
  String livestockTabArchived(int count);

  /// No description provided for @livestockSelectedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String livestockSelectedCount(int count);

  /// No description provided for @livestockSelectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get livestockSelectAll;

  /// No description provided for @livestockClearSelection.
  ///
  /// In en, this message translates to:
  /// **'Clear selection'**
  String get livestockClearSelection;

  /// No description provided for @livestockChangeStatus.
  ///
  /// In en, this message translates to:
  /// **'Change status'**
  String get livestockChangeStatus;

  /// No description provided for @livestockArchive.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get livestockArchive;

  /// No description provided for @livestockRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore to the herd'**
  String get livestockRestore;

  /// No description provided for @livestockArchiveSelected.
  ///
  /// In en, this message translates to:
  /// **'Archive selected'**
  String get livestockArchiveSelected;

  /// No description provided for @livestockRestoreSelected.
  ///
  /// In en, this message translates to:
  /// **'Restore selected (change status)'**
  String get livestockRestoreSelected;

  /// No description provided for @livestockDeleteSelected.
  ///
  /// In en, this message translates to:
  /// **'Delete selected'**
  String get livestockDeleteSelected;

  /// No description provided for @livestockStatusDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Set status for selected animals'**
  String get livestockStatusDialogTitle;

  /// No description provided for @livestockConfirmDeleteOne.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}? This cannot be undone.'**
  String livestockConfirmDeleteOne(String name);

  /// No description provided for @livestockConfirmDeleteMany.
  ///
  /// In en, this message translates to:
  /// **'Delete {count} animals? This cannot be undone.'**
  String livestockConfirmDeleteMany(int count);

  /// No description provided for @livestockConfirmStatus.
  ///
  /// In en, this message translates to:
  /// **'Mark {count} animals as {status}?'**
  String livestockConfirmStatus(int count, String status);

  /// No description provided for @livestockConfirmArchiveOne.
  ///
  /// In en, this message translates to:
  /// **'Archive {name}? The record and its history are kept, but it leaves the herd counts. You can restore it later.'**
  String livestockConfirmArchiveOne(String name);

  /// No description provided for @livestockConfirmArchiveMany.
  ///
  /// In en, this message translates to:
  /// **'Archive {count} animals? Their records and history are kept, but they leave the herd counts. You can restore them later.'**
  String livestockConfirmArchiveMany(int count);

  /// No description provided for @livestockSaved.
  ///
  /// In en, this message translates to:
  /// **'Changes saved.'**
  String get livestockSaved;

  /// No description provided for @livestockArchived.
  ///
  /// In en, this message translates to:
  /// **'Archived. You can find it under Archived.'**
  String get livestockArchived;

  /// No description provided for @livestockRestored.
  ///
  /// In en, this message translates to:
  /// **'Restored to the herd as healthy.'**
  String get livestockRestored;

  /// No description provided for @livestockDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted.'**
  String get livestockDeleted;

  /// No description provided for @livestockPendingSelectHint.
  ///
  /// In en, this message translates to:
  /// **'Animals waiting to sync cannot be changed yet.'**
  String get livestockPendingSelectHint;

  /// No description provided for @livestockDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Animal record'**
  String get livestockDetailTitle;

  /// No description provided for @livestockNoPhoto.
  ///
  /// In en, this message translates to:
  /// **'No photo'**
  String get livestockNoPhoto;

  /// No description provided for @livestockNotFound.
  ///
  /// In en, this message translates to:
  /// **'This animal is not available.'**
  String get livestockNotFound;

  /// No description provided for @livestockFieldTag.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get livestockFieldTag;

  /// No description provided for @livestockFieldName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get livestockFieldName;

  /// No description provided for @livestockFieldSpecies.
  ///
  /// In en, this message translates to:
  /// **'Animal type'**
  String get livestockFieldSpecies;

  /// No description provided for @livestockFieldBreed.
  ///
  /// In en, this message translates to:
  /// **'Breed'**
  String get livestockFieldBreed;

  /// No description provided for @livestockFieldGender.
  ///
  /// In en, this message translates to:
  /// **'Sex'**
  String get livestockFieldGender;

  /// No description provided for @livestockFieldBirthDate.
  ///
  /// In en, this message translates to:
  /// **'Birth date'**
  String get livestockFieldBirthDate;

  /// No description provided for @livestockFieldWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight (kg)'**
  String get livestockFieldWeight;

  /// No description provided for @livestockFieldStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get livestockFieldStatus;

  /// No description provided for @livestockFieldHerd.
  ///
  /// In en, this message translates to:
  /// **'Farm'**
  String get livestockFieldHerd;

  /// No description provided for @livestockFieldCorral.
  ///
  /// In en, this message translates to:
  /// **'Corral'**
  String get livestockFieldCorral;

  /// No description provided for @livestockFieldSource.
  ///
  /// In en, this message translates to:
  /// **'Origin'**
  String get livestockFieldSource;

  /// No description provided for @livestockFieldAgeRange.
  ///
  /// In en, this message translates to:
  /// **'Approximate age'**
  String get livestockFieldAgeRange;

  /// No description provided for @livestockFieldPhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get livestockFieldPhoto;

  /// No description provided for @livestockNoBirthDate.
  ///
  /// In en, this message translates to:
  /// **'No date'**
  String get livestockNoBirthDate;

  /// No description provided for @livestockNoCorral.
  ///
  /// In en, this message translates to:
  /// **'No corral'**
  String get livestockNoCorral;

  /// No description provided for @livestockSelect.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get livestockSelect;

  /// No description provided for @livestockFormNew.
  ///
  /// In en, this message translates to:
  /// **'Register animal'**
  String get livestockFormNew;

  /// No description provided for @livestockFormEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit animal'**
  String get livestockFormEdit;

  /// No description provided for @livestockFormSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Complete the record to start tracking this animal.'**
  String get livestockFormSubtitle;

  /// No description provided for @livestockModeIndividual.
  ///
  /// In en, this message translates to:
  /// **'Individual'**
  String get livestockModeIndividual;

  /// No description provided for @livestockModeBulk.
  ///
  /// In en, this message translates to:
  /// **'Several (corral)'**
  String get livestockModeBulk;

  /// No description provided for @livestockQuantity.
  ///
  /// In en, this message translates to:
  /// **'Number of animals'**
  String get livestockQuantity;

  /// No description provided for @livestockBulkHint.
  ///
  /// In en, this message translates to:
  /// **'One record is created per animal, with a code generated from the corral name.'**
  String get livestockBulkHint;

  /// No description provided for @livestockBatchName.
  ///
  /// In en, this message translates to:
  /// **'Base name (optional)'**
  String get livestockBatchName;

  /// No description provided for @livestockBatchNamePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'e.g. polloComercio'**
  String get livestockBatchNamePlaceholder;

  /// No description provided for @livestockBatchNameHint.
  ///
  /// In en, this message translates to:
  /// **'Each animal gets this name followed by a number (polloComercio-001, polloComercio-002…). Leave it empty to use the generated code.'**
  String get livestockBatchNameHint;

  /// No description provided for @livestockBatchNamePreview.
  ///
  /// In en, this message translates to:
  /// **'Names: {first} … {last}. The numbering continues after the last one already used.'**
  String livestockBatchNamePreview(String first, String last);

  /// No description provided for @livestockBatchNamePreviewOne.
  ///
  /// In en, this message translates to:
  /// **'Name: {name}'**
  String livestockBatchNamePreviewOne(String name);

  /// No description provided for @livestockBulkPhotoHint.
  ///
  /// In en, this message translates to:
  /// **'We recommend a photo of the corral with all the animals, not of a single one.'**
  String get livestockBulkPhotoHint;

  /// No description provided for @livestockNoCorralsForHerd.
  ///
  /// In en, this message translates to:
  /// **'This farm has no corrals yet.'**
  String get livestockNoCorralsForHerd;

  /// No description provided for @livestockCreateCorral.
  ///
  /// In en, this message translates to:
  /// **'Create a corral'**
  String get livestockCreateCorral;

  /// No description provided for @livestockChooseDate.
  ///
  /// In en, this message translates to:
  /// **'Choose date'**
  String get livestockChooseDate;

  /// No description provided for @livestockClearDate.
  ///
  /// In en, this message translates to:
  /// **'Clear date'**
  String get livestockClearDate;

  /// No description provided for @livestockInvalidWeight.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid weight'**
  String get livestockInvalidWeight;

  /// No description provided for @livestockErrorPlacement.
  ///
  /// In en, this message translates to:
  /// **'The corral does not belong to the selected farm.'**
  String get livestockErrorPlacement;

  /// No description provided for @livestockErrorBatchSize.
  ///
  /// In en, this message translates to:
  /// **'Enter a number between 1 and 500.'**
  String get livestockErrorBatchSize;

  /// No description provided for @livestockSavedOffline.
  ///
  /// In en, this message translates to:
  /// **'Saved on this device. It will be sent when you are back online.'**
  String get livestockSavedOffline;

  /// No description provided for @livestockBatchCreated.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 animal registered.} other{{count} animals registered.}}'**
  String livestockBatchCreated(int count);

  /// No description provided for @livestockPhotoTake.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get livestockPhotoTake;

  /// No description provided for @livestockPhotoChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get livestockPhotoChoose;

  /// No description provided for @livestockPhotoRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get livestockPhotoRemove;

  /// No description provided for @livestockPhotoUploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading photo…'**
  String get livestockPhotoUploading;

  /// No description provided for @livestockPhotoError.
  ///
  /// In en, this message translates to:
  /// **'The photo could not be uploaded. Try again.'**
  String get livestockPhotoError;

  /// No description provided for @livestockPhotoCameraDenied.
  ///
  /// In en, this message translates to:
  /// **'Camera permission was denied. You can still choose a photo from the gallery.'**
  String get livestockPhotoCameraDenied;

  /// No description provided for @livestockPhotoCameraUnavailable.
  ///
  /// In en, this message translates to:
  /// **'No camera is available on this device.'**
  String get livestockPhotoCameraUnavailable;

  /// No description provided for @livestockStatusHealthy.
  ///
  /// In en, this message translates to:
  /// **'Healthy'**
  String get livestockStatusHealthy;

  /// No description provided for @livestockStatusObservation.
  ///
  /// In en, this message translates to:
  /// **'Under observation'**
  String get livestockStatusObservation;

  /// No description provided for @livestockStatusInTreatment.
  ///
  /// In en, this message translates to:
  /// **'In treatment'**
  String get livestockStatusInTreatment;

  /// No description provided for @livestockStatusSold.
  ///
  /// In en, this message translates to:
  /// **'Sold'**
  String get livestockStatusSold;

  /// No description provided for @livestockStatusArchived.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get livestockStatusArchived;

  /// No description provided for @livestockSpeciesCattle.
  ///
  /// In en, this message translates to:
  /// **'Cattle'**
  String get livestockSpeciesCattle;

  /// No description provided for @livestockSpeciesSheep.
  ///
  /// In en, this message translates to:
  /// **'Sheep'**
  String get livestockSpeciesSheep;

  /// No description provided for @livestockSpeciesGoat.
  ///
  /// In en, this message translates to:
  /// **'Goat'**
  String get livestockSpeciesGoat;

  /// No description provided for @livestockSpeciesPig.
  ///
  /// In en, this message translates to:
  /// **'Pig'**
  String get livestockSpeciesPig;

  /// No description provided for @livestockSpeciesHorse.
  ///
  /// In en, this message translates to:
  /// **'Horse'**
  String get livestockSpeciesHorse;

  /// No description provided for @livestockSpeciesChicken.
  ///
  /// In en, this message translates to:
  /// **'Chicken'**
  String get livestockSpeciesChicken;

  /// No description provided for @livestockSpeciesDuck.
  ///
  /// In en, this message translates to:
  /// **'Duck'**
  String get livestockSpeciesDuck;

  /// No description provided for @livestockSpeciesHen.
  ///
  /// In en, this message translates to:
  /// **'Hen'**
  String get livestockSpeciesHen;

  /// No description provided for @livestockSpeciesTurkey.
  ///
  /// In en, this message translates to:
  /// **'Turkey'**
  String get livestockSpeciesTurkey;

  /// No description provided for @livestockSpeciesGuineaPig.
  ///
  /// In en, this message translates to:
  /// **'Guinea pig'**
  String get livestockSpeciesGuineaPig;

  /// No description provided for @livestockSpeciesOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get livestockSpeciesOther;

  /// No description provided for @livestockGenderFemale.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get livestockGenderFemale;

  /// No description provided for @livestockGenderMale.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get livestockGenderMale;

  /// No description provided for @livestockGenderMixed.
  ///
  /// In en, this message translates to:
  /// **'Mixed'**
  String get livestockGenderMixed;

  /// No description provided for @livestockSourcePurchased.
  ///
  /// In en, this message translates to:
  /// **'Purchased'**
  String get livestockSourcePurchased;

  /// No description provided for @livestockSourceBornOnFarm.
  ///
  /// In en, this message translates to:
  /// **'Born on the farm'**
  String get livestockSourceBornOnFarm;

  /// No description provided for @livestockSourceDonation.
  ///
  /// In en, this message translates to:
  /// **'Donation'**
  String get livestockSourceDonation;

  /// No description provided for @livestockSourceOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get livestockSourceOther;

  /// No description provided for @livestockAgeYoung.
  ///
  /// In en, this message translates to:
  /// **'Young'**
  String get livestockAgeYoung;

  /// No description provided for @livestockAgeJuvenile.
  ///
  /// In en, this message translates to:
  /// **'Juvenile'**
  String get livestockAgeJuvenile;

  /// No description provided for @livestockAgeAdult.
  ///
  /// In en, this message translates to:
  /// **'Adult'**
  String get livestockAgeAdult;

  /// No description provided for @livestockHerdTypePoultry.
  ///
  /// In en, this message translates to:
  /// **'Poultry'**
  String get livestockHerdTypePoultry;

  /// No description provided for @livestockHerdsTitle.
  ///
  /// In en, this message translates to:
  /// **'Farms'**
  String get livestockHerdsTitle;

  /// No description provided for @livestockHerdsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage your farms and livestock units.'**
  String get livestockHerdsSubtitle;

  /// No description provided for @livestockHerdsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No farms registered yet.'**
  String get livestockHerdsEmpty;

  /// No description provided for @livestockHerdsNew.
  ///
  /// In en, this message translates to:
  /// **'New farm'**
  String get livestockHerdsNew;

  /// No description provided for @livestockHerdFormNew.
  ///
  /// In en, this message translates to:
  /// **'New farm'**
  String get livestockHerdFormNew;

  /// No description provided for @livestockHerdFormEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit farm'**
  String get livestockHerdFormEdit;

  /// No description provided for @livestockHerdFormSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Farms group your corrals and animals.'**
  String get livestockHerdFormSubtitle;

  /// No description provided for @livestockHerdName.
  ///
  /// In en, this message translates to:
  /// **'Farm name'**
  String get livestockHerdName;

  /// No description provided for @livestockHerdLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get livestockHerdLocation;

  /// No description provided for @livestockHerdOwner.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get livestockHerdOwner;

  /// No description provided for @livestockHerdMainType.
  ///
  /// In en, this message translates to:
  /// **'Main livestock'**
  String get livestockHerdMainType;

  /// No description provided for @livestockHerdConfirmDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete the farm {name}?'**
  String livestockHerdConfirmDelete(String name);

  /// No description provided for @livestockHerdDeleteBlocked.
  ///
  /// In en, this message translates to:
  /// **'This farm still has corrals or animals. Move or delete them first.'**
  String get livestockHerdDeleteBlocked;

  /// No description provided for @livestockCountCorrals.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 corral} other{{count} corrals}}'**
  String livestockCountCorrals(int count);

  /// No description provided for @livestockCountAnimals.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 animal} other{{count} animals}}'**
  String livestockCountAnimals(int count);

  /// No description provided for @livestockCorralsTitle.
  ///
  /// In en, this message translates to:
  /// **'Corrals'**
  String get livestockCorralsTitle;

  /// No description provided for @livestockCorralsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage the physical corrals inside your farms.'**
  String get livestockCorralsSubtitle;

  /// No description provided for @livestockCorralsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No corrals registered yet.'**
  String get livestockCorralsEmpty;

  /// No description provided for @livestockCorralsNew.
  ///
  /// In en, this message translates to:
  /// **'New corral'**
  String get livestockCorralsNew;

  /// No description provided for @livestockCorralFormNew.
  ///
  /// In en, this message translates to:
  /// **'New corral'**
  String get livestockCorralFormNew;

  /// No description provided for @livestockCorralFormEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit corral'**
  String get livestockCorralFormEdit;

  /// No description provided for @livestockCorralFormSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Animals are registered inside a corral.'**
  String get livestockCorralFormSubtitle;

  /// No description provided for @livestockCorralName.
  ///
  /// In en, this message translates to:
  /// **'Corral name'**
  String get livestockCorralName;

  /// No description provided for @livestockCorralHerd.
  ///
  /// In en, this message translates to:
  /// **'Farm'**
  String get livestockCorralHerd;

  /// No description provided for @livestockCorralNoHerds.
  ///
  /// In en, this message translates to:
  /// **'Create a farm first to add corrals.'**
  String get livestockCorralNoHerds;

  /// No description provided for @livestockCorralConfirmDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete the corral {name}?'**
  String livestockCorralConfirmDelete(String name);

  /// No description provided for @livestockCorralConfirmDeleteWithAnimals.
  ///
  /// In en, this message translates to:
  /// **'Delete the corral {name}? Its {count} animals will be left without a corral.'**
  String livestockCorralConfirmDeleteWithAnimals(String name, int count);

  /// No description provided for @sanitaryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No health records yet.'**
  String get sanitaryEmpty;

  /// No description provided for @sanitaryNoMatches.
  ///
  /// In en, this message translates to:
  /// **'No records match the filters.'**
  String get sanitaryNoMatches;

  /// No description provided for @sanitaryNew.
  ///
  /// In en, this message translates to:
  /// **'New record'**
  String get sanitaryNew;

  /// No description provided for @sanitaryFilterAllTypes.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get sanitaryFilterAllTypes;

  /// No description provided for @sanitaryFilterAnimal.
  ///
  /// In en, this message translates to:
  /// **'Animal'**
  String get sanitaryFilterAnimal;

  /// No description provided for @sanitaryFilterAllAnimals.
  ///
  /// In en, this message translates to:
  /// **'All animals'**
  String get sanitaryFilterAllAnimals;

  /// No description provided for @sanitaryEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get sanitaryEdit;

  /// No description provided for @sanitaryDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get sanitaryDelete;

  /// No description provided for @sanitaryMoreActions.
  ///
  /// In en, this message translates to:
  /// **'More actions'**
  String get sanitaryMoreActions;

  /// No description provided for @sanitaryDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm deletion'**
  String get sanitaryDeleteTitle;

  /// No description provided for @sanitaryDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this health record? This cannot be undone.'**
  String get sanitaryDeleteConfirm;

  /// No description provided for @sanitaryDeleted.
  ///
  /// In en, this message translates to:
  /// **'Record deleted'**
  String get sanitaryDeleted;

  /// No description provided for @sanitaryFormNew.
  ///
  /// In en, this message translates to:
  /// **'New health record'**
  String get sanitaryFormNew;

  /// No description provided for @sanitaryFormEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit health record'**
  String get sanitaryFormEdit;

  /// No description provided for @sanitaryFormSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Register an incident, vaccine, treatment or check-up.'**
  String get sanitaryFormSubtitle;

  /// No description provided for @sanitaryNoAnimals.
  ///
  /// In en, this message translates to:
  /// **'Register an animal first to add health records.'**
  String get sanitaryNoAnimals;

  /// No description provided for @sanitaryAnimal.
  ///
  /// In en, this message translates to:
  /// **'Animal'**
  String get sanitaryAnimal;

  /// No description provided for @sanitarySelect.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get sanitarySelect;

  /// No description provided for @sanitaryDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get sanitaryDate;

  /// No description provided for @sanitaryNextDueOptional.
  ///
  /// In en, this message translates to:
  /// **'Next due date (optional)'**
  String get sanitaryNextDueOptional;

  /// No description provided for @sanitaryNextDueInvalid.
  ///
  /// In en, this message translates to:
  /// **'The next check must be a day after the date of the record.'**
  String get sanitaryNextDueInvalid;

  /// No description provided for @sanitaryChooseDate.
  ///
  /// In en, this message translates to:
  /// **'Choose date'**
  String get sanitaryChooseDate;

  /// No description provided for @sanitaryClearDate.
  ///
  /// In en, this message translates to:
  /// **'Clear date'**
  String get sanitaryClearDate;

  /// No description provided for @sanitarySave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get sanitarySave;

  /// No description provided for @sanitarySaveError.
  ///
  /// In en, this message translates to:
  /// **'The record could not be saved.'**
  String get sanitarySaveError;

  /// No description provided for @sanitarySaved.
  ///
  /// In en, this message translates to:
  /// **'Record saved'**
  String get sanitarySaved;

  /// No description provided for @sanitarySavedOffline.
  ///
  /// In en, this message translates to:
  /// **'Saved on this device. It will sync when you are back online.'**
  String get sanitarySavedOffline;

  /// No description provided for @sanitaryFollowUpActivityTitle.
  ///
  /// In en, this message translates to:
  /// **'Follow-up check: {animal}'**
  String sanitaryFollowUpActivityTitle(String animal);

  /// No description provided for @activitiesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No activities scheduled.'**
  String get activitiesEmpty;

  /// No description provided for @activitiesNoMatches.
  ///
  /// In en, this message translates to:
  /// **'No activities match the filter.'**
  String get activitiesNoMatches;

  /// No description provided for @activitiesNew.
  ///
  /// In en, this message translates to:
  /// **'New activity'**
  String get activitiesNew;

  /// No description provided for @activitiesFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get activitiesFilterAll;

  /// No description provided for @activitiesFilterOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get activitiesFilterOpen;

  /// No description provided for @activitiesFilterAttended.
  ///
  /// In en, this message translates to:
  /// **'Attended'**
  String get activitiesFilterAttended;

  /// No description provided for @activitiesFilterCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get activitiesFilterCancelled;

  /// No description provided for @activitiesStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get activitiesStatusCancelled;

  /// No description provided for @activitiesAttend.
  ///
  /// In en, this message translates to:
  /// **'Mark as attended'**
  String get activitiesAttend;

  /// No description provided for @activitiesReschedule.
  ///
  /// In en, this message translates to:
  /// **'Reschedule'**
  String get activitiesReschedule;

  /// No description provided for @activitiesEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get activitiesEdit;

  /// No description provided for @activitiesDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get activitiesDelete;

  /// No description provided for @activitiesMoreActions.
  ///
  /// In en, this message translates to:
  /// **'More actions'**
  String get activitiesMoreActions;

  /// No description provided for @activitiesCancelAction.
  ///
  /// In en, this message translates to:
  /// **'Cancel activity'**
  String get activitiesCancelAction;

  /// No description provided for @activitiesCancelConfirm.
  ///
  /// In en, this message translates to:
  /// **'Cancel {title}? It stays in your list as cancelled and you will get no more reminders for it.'**
  String activitiesCancelConfirm(String title);

  /// No description provided for @activitiesKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get activitiesKeep;

  /// No description provided for @activitiesDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm deletion'**
  String get activitiesDeleteTitle;

  /// No description provided for @activitiesDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete the activity \"{title}\"? This cannot be undone.'**
  String activitiesDeleteConfirm(String title);

  /// No description provided for @activitiesAttendedMessage.
  ///
  /// In en, this message translates to:
  /// **'Activity marked as attended'**
  String get activitiesAttendedMessage;

  /// No description provided for @activitiesRescheduledMessage.
  ///
  /// In en, this message translates to:
  /// **'Activity rescheduled'**
  String get activitiesRescheduledMessage;

  /// No description provided for @activitiesCancelledMessage.
  ///
  /// In en, this message translates to:
  /// **'Activity cancelled'**
  String get activitiesCancelledMessage;

  /// No description provided for @activitiesDeletedMessage.
  ///
  /// In en, this message translates to:
  /// **'Activity deleted'**
  String get activitiesDeletedMessage;

  /// No description provided for @activitiesDatePast.
  ///
  /// In en, this message translates to:
  /// **'The date cannot be in the past.'**
  String get activitiesDatePast;

  /// No description provided for @activitiesChooseDate.
  ///
  /// In en, this message translates to:
  /// **'Choose date'**
  String get activitiesChooseDate;

  /// No description provided for @activitiesFormNew.
  ///
  /// In en, this message translates to:
  /// **'New activity'**
  String get activitiesFormNew;

  /// No description provided for @activitiesFormEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit activity'**
  String get activitiesFormEdit;

  /// No description provided for @activitiesFormSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Schedule a task for the farm or for a client.'**
  String get activitiesFormSubtitle;

  /// No description provided for @activitiesTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get activitiesTitleLabel;

  /// No description provided for @activitiesDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get activitiesDateLabel;

  /// No description provided for @activitiesPriorityLabel.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get activitiesPriorityLabel;

  /// No description provided for @activitiesClientLabel.
  ///
  /// In en, this message translates to:
  /// **'Client'**
  String get activitiesClientLabel;

  /// No description provided for @activitiesSelect.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get activitiesSelect;

  /// No description provided for @activitiesNoClients.
  ///
  /// In en, this message translates to:
  /// **'You have no active clients yet. A rancher must accept your request before you can schedule activities for them.'**
  String get activitiesNoClients;

  /// No description provided for @activitiesSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get activitiesSave;

  /// No description provided for @activitiesSaveError.
  ///
  /// In en, this message translates to:
  /// **'The activity could not be saved.'**
  String get activitiesSaveError;

  /// No description provided for @activitiesSaved.
  ///
  /// In en, this message translates to:
  /// **'Activity saved'**
  String get activitiesSaved;

  /// No description provided for @activitiesSavedOffline.
  ///
  /// In en, this message translates to:
  /// **'Saved on this device. It will sync when you are back online.'**
  String get activitiesSavedOffline;

  /// No description provided for @remindersTitle.
  ///
  /// In en, this message translates to:
  /// **'Activity reminders'**
  String get remindersTitle;

  /// No description provided for @remindersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A notification at 8:00 on the day of each pending activity.'**
  String get remindersSubtitle;

  /// No description provided for @remindersBlocked.
  ///
  /// In en, this message translates to:
  /// **'Notifications are turned off for AniTec on this device, so reminders will not appear. Your activities are still saved.'**
  String get remindersBlocked;

  /// No description provided for @remindersEnable.
  ///
  /// In en, this message translates to:
  /// **'Turn on notifications'**
  String get remindersEnable;

  /// No description provided for @remindersChannelName.
  ///
  /// In en, this message translates to:
  /// **'Activity reminders'**
  String get remindersChannelName;

  /// No description provided for @remindersChannelDescription.
  ///
  /// In en, this message translates to:
  /// **'Reminders of the activities due today.'**
  String get remindersChannelDescription;

  /// No description provided for @remindersText.
  ///
  /// In en, this message translates to:
  /// **'Today · {type} · {priority} priority'**
  String remindersText(String type, String priority);

  /// No description provided for @consentMoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Veterinarians'**
  String get consentMoreTitle;

  /// No description provided for @consentTitle.
  ///
  /// In en, this message translates to:
  /// **'Veterinarian access'**
  String get consentTitle;

  /// No description provided for @consentSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Decide which veterinarians can see and record data about your animals.'**
  String get consentSubtitle;

  /// No description provided for @consentEmpty.
  ///
  /// In en, this message translates to:
  /// **'No veterinarian has asked for access yet.'**
  String get consentEmpty;

  /// No description provided for @consentSectionPending.
  ///
  /// In en, this message translates to:
  /// **'Requests'**
  String get consentSectionPending;

  /// No description provided for @consentSectionActive.
  ///
  /// In en, this message translates to:
  /// **'With access'**
  String get consentSectionActive;

  /// No description provided for @consentSectionClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get consentSectionClosed;

  /// No description provided for @consentRequestedOn.
  ///
  /// In en, this message translates to:
  /// **'Requested on {date}'**
  String consentRequestedOn(String date);

  /// No description provided for @consentAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get consentAccept;

  /// No description provided for @consentReject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get consentReject;

  /// No description provided for @consentRevoke.
  ///
  /// In en, this message translates to:
  /// **'Revoke access'**
  String get consentRevoke;

  /// No description provided for @consentRevokeConfirm.
  ///
  /// In en, this message translates to:
  /// **'Revoke the access of {name}? They will stop seeing and recording data about your animals. What they recorded before stays.'**
  String consentRevokeConfirm(String name);

  /// No description provided for @consentAcceptedMessage.
  ///
  /// In en, this message translates to:
  /// **'Request accepted'**
  String get consentAcceptedMessage;

  /// No description provided for @consentRejectedMessage.
  ///
  /// In en, this message translates to:
  /// **'Request rejected'**
  String get consentRejectedMessage;

  /// No description provided for @consentRevokedMessage.
  ///
  /// In en, this message translates to:
  /// **'Access revoked'**
  String get consentRevokedMessage;

  /// No description provided for @consentStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get consentStatusPending;

  /// No description provided for @consentStatusAccepted.
  ///
  /// In en, this message translates to:
  /// **'Has access'**
  String get consentStatusAccepted;

  /// No description provided for @consentStatusRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get consentStatusRejected;

  /// No description provided for @consentStatusRevoked.
  ///
  /// In en, this message translates to:
  /// **'Revoked'**
  String get consentStatusRevoked;

  /// No description provided for @consentStatusClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get consentStatusClosed;

  /// No description provided for @veterinaryHomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'An overview of your clients and their animals.'**
  String get veterinaryHomeSubtitle;

  /// No description provided for @veterinaryRequestAccess.
  ///
  /// In en, this message translates to:
  /// **'Request access'**
  String get veterinaryRequestAccess;

  /// No description provided for @veterinaryReviewRecords.
  ///
  /// In en, this message translates to:
  /// **'Review records'**
  String get veterinaryReviewRecords;

  /// No description provided for @veterinarySelectClient.
  ///
  /// In en, this message translates to:
  /// **'Client'**
  String get veterinarySelectClient;

  /// No description provided for @veterinaryAllClients.
  ///
  /// In en, this message translates to:
  /// **'All clients'**
  String get veterinaryAllClients;

  /// No description provided for @veterinaryMetricClients.
  ///
  /// In en, this message translates to:
  /// **'Clients'**
  String get veterinaryMetricClients;

  /// No description provided for @veterinaryMetricAttention.
  ///
  /// In en, this message translates to:
  /// **'Need attention'**
  String get veterinaryMetricAttention;

  /// No description provided for @veterinaryMetricRecords.
  ///
  /// In en, this message translates to:
  /// **'Clinical records'**
  String get veterinaryMetricRecords;

  /// No description provided for @veterinaryMetricFollowUps.
  ///
  /// In en, this message translates to:
  /// **'Pending follow-ups'**
  String get veterinaryMetricFollowUps;

  /// No description provided for @veterinaryMetricUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming activities'**
  String get veterinaryMetricUpcoming;

  /// No description provided for @veterinaryOverviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Your clients'**
  String get veterinaryOverviewTitle;

  /// No description provided for @veterinaryViewAll.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get veterinaryViewAll;

  /// No description provided for @veterinaryClientsTitle.
  ///
  /// In en, this message translates to:
  /// **'Clients'**
  String get veterinaryClientsTitle;

  /// No description provided for @veterinaryClientsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Ranchers whose animals you look after.'**
  String get veterinaryClientsSubtitle;

  /// No description provided for @veterinaryClientsEmpty.
  ///
  /// In en, this message translates to:
  /// **'You have no clients yet. Ask a rancher for access to start.'**
  String get veterinaryClientsEmpty;

  /// No description provided for @veterinaryAddClientSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Ask a rancher for access to see their farms and animals. They decide whether to accept.'**
  String get veterinaryAddClientSubtitle;

  /// No description provided for @veterinarySearchRanchers.
  ///
  /// In en, this message translates to:
  /// **'Search by name or username'**
  String get veterinarySearchRanchers;

  /// No description provided for @veterinaryNoRanchers.
  ///
  /// In en, this message translates to:
  /// **'No ranchers available to ask.'**
  String get veterinaryNoRanchers;

  /// No description provided for @veterinaryRequestSent.
  ///
  /// In en, this message translates to:
  /// **'Request sent. You will see their data once they accept.'**
  String get veterinaryRequestSent;

  /// No description provided for @veterinaryWaitingAcceptance.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the rancher to accept.'**
  String get veterinaryWaitingAcceptance;

  /// No description provided for @veterinaryRequestClosed.
  ///
  /// In en, this message translates to:
  /// **'The rancher did not grant access.'**
  String get veterinaryRequestClosed;

  /// No description provided for @veterinaryWithdrawRequest.
  ///
  /// In en, this message translates to:
  /// **'Withdraw request'**
  String get veterinaryWithdrawRequest;

  /// No description provided for @veterinaryConfirmWithdraw.
  ///
  /// In en, this message translates to:
  /// **'Withdraw your request to {name}?'**
  String veterinaryConfirmWithdraw(String name);

  /// No description provided for @veterinaryRemoveClient.
  ///
  /// In en, this message translates to:
  /// **'Remove client'**
  String get veterinaryRemoveClient;

  /// No description provided for @veterinaryConfirmRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove {name} from your clients? You will stop seeing their farms, animals and records.'**
  String veterinaryConfirmRemove(String name);

  /// No description provided for @veterinaryNoAlerts.
  ///
  /// In en, this message translates to:
  /// **'No alerts'**
  String get veterinaryNoAlerts;

  /// No description provided for @veterinaryNoFarms.
  ///
  /// In en, this message translates to:
  /// **'No farms'**
  String get veterinaryNoFarms;

  /// No description provided for @veterinaryViewPatients.
  ///
  /// In en, this message translates to:
  /// **'View patients'**
  String get veterinaryViewPatients;

  /// No description provided for @veterinaryFarmsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 farm} other{{count} farms}}'**
  String veterinaryFarmsCount(int count);

  /// No description provided for @veterinaryAnimalsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 animal} other{{count} animals}}'**
  String veterinaryAnimalsCount(int count);

  /// No description provided for @veterinaryAlertsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 alert} other{{count} alerts}}'**
  String veterinaryAlertsCount(int count);

  /// No description provided for @veterinarySpeciesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 species} other{{count} species}}'**
  String veterinarySpeciesCount(int count);

  /// No description provided for @veterinaryRecordsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 record} other{{count} records}}'**
  String veterinaryRecordsCount(int count);

  /// No description provided for @veterinaryFollowUpsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 follow-up} other{{count} follow-ups}}'**
  String veterinaryFollowUpsCount(int count);

  /// No description provided for @veterinaryRanchersFound.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 rancher found} other{{count} ranchers found}}'**
  String veterinaryRanchersFound(int count);

  /// No description provided for @veterinaryPatientsPickClient.
  ///
  /// In en, this message translates to:
  /// **'Add a client to see their patients.'**
  String get veterinaryPatientsPickClient;

  /// No description provided for @veterinaryPatientsContext.
  ///
  /// In en, this message translates to:
  /// **'{farms} · {animals} shown'**
  String veterinaryPatientsContext(String farms, String animals);

  /// No description provided for @veterinaryPatientsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No patients match.'**
  String get veterinaryPatientsEmpty;

  /// No description provided for @veterinarySearchPatients.
  ///
  /// In en, this message translates to:
  /// **'Search by name, tag or breed'**
  String get veterinarySearchPatients;

  /// No description provided for @veterinaryViewHistory.
  ///
  /// In en, this message translates to:
  /// **'View history'**
  String get veterinaryViewHistory;

  /// No description provided for @veterinaryHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Clinical history'**
  String get veterinaryHistoryTitle;

  /// No description provided for @veterinaryHistoryRecordsTitle.
  ///
  /// In en, this message translates to:
  /// **'Health records'**
  String get veterinaryHistoryRecordsTitle;

  /// No description provided for @veterinaryHistoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'This animal has no health records yet.'**
  String get veterinaryHistoryEmpty;

  /// No description provided for @veterinaryHistoryActivitiesTitle.
  ///
  /// In en, this message translates to:
  /// **'Client activities'**
  String get veterinaryHistoryActivitiesTitle;

  /// No description provided for @veterinaryHistoryActivitiesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No activities scheduled for this client.'**
  String get veterinaryHistoryActivitiesEmpty;

  /// No description provided for @veterinaryHistoryNewRecord.
  ///
  /// In en, this message translates to:
  /// **'New record'**
  String get veterinaryHistoryNewRecord;

  /// No description provided for @veterinaryHistoryNewActivity.
  ///
  /// In en, this message translates to:
  /// **'New activity'**
  String get veterinaryHistoryNewActivity;

  /// No description provided for @veterinaryHistoryNotFound.
  ///
  /// In en, this message translates to:
  /// **'This animal is not available.'**
  String get veterinaryHistoryNotFound;

  /// No description provided for @veterinaryWeightKg.
  ///
  /// In en, this message translates to:
  /// **'{weight} kg'**
  String veterinaryWeightKg(String weight);

  /// No description provided for @veterinaryAnimalStatusHealthy.
  ///
  /// In en, this message translates to:
  /// **'Healthy'**
  String get veterinaryAnimalStatusHealthy;

  /// No description provided for @veterinaryAnimalStatusObservation.
  ///
  /// In en, this message translates to:
  /// **'Under observation'**
  String get veterinaryAnimalStatusObservation;

  /// No description provided for @veterinaryAnimalStatusInTreatment.
  ///
  /// In en, this message translates to:
  /// **'In treatment'**
  String get veterinaryAnimalStatusInTreatment;

  /// No description provided for @veterinaryAnimalStatusSold.
  ///
  /// In en, this message translates to:
  /// **'Sold'**
  String get veterinaryAnimalStatusSold;

  /// No description provided for @veterinaryAnimalStatusArchived.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get veterinaryAnimalStatusArchived;

  /// No description provided for @financialNavTitle.
  ///
  /// In en, this message translates to:
  /// **'Finance'**
  String get financialNavTitle;

  /// No description provided for @financialTitle.
  ///
  /// In en, this message translates to:
  /// **'Financial management'**
  String get financialTitle;

  /// No description provided for @financialSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Income, expenses and profitability.'**
  String get financialSubtitle;

  /// No description provided for @financialNew.
  ///
  /// In en, this message translates to:
  /// **'New transaction'**
  String get financialNew;

  /// No description provided for @financialEmpty.
  ///
  /// In en, this message translates to:
  /// **'No financial transactions registered.'**
  String get financialEmpty;

  /// No description provided for @financialEmptyFiltered.
  ///
  /// In en, this message translates to:
  /// **'No transactions match the filters.'**
  String get financialEmptyFiltered;

  /// No description provided for @financialIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get financialIncome;

  /// No description provided for @financialExpenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get financialExpenses;

  /// No description provided for @financialBalance.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get financialBalance;

  /// No description provided for @financialSummaryFiltered.
  ///
  /// In en, this message translates to:
  /// **'Totals of the filtered transactions'**
  String get financialSummaryFiltered;

  /// No description provided for @financialType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get financialType;

  /// No description provided for @financialCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get financialCategory;

  /// No description provided for @financialAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get financialAmount;

  /// No description provided for @financialDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get financialDate;

  /// No description provided for @financialDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get financialDescription;

  /// No description provided for @financialDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Transaction detail, receipt or reason'**
  String get financialDescriptionHint;

  /// No description provided for @financialDetail.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get financialDetail;

  /// No description provided for @financialDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Transaction detail'**
  String get financialDetailTitle;

  /// No description provided for @financialConfirmDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm deletion'**
  String get financialConfirmDeleteTitle;

  /// No description provided for @financialConfirmDelete.
  ///
  /// In en, this message translates to:
  /// **'Do you want to delete this transaction?'**
  String get financialConfirmDelete;

  /// No description provided for @financialFormNew.
  ///
  /// In en, this message translates to:
  /// **'Register transaction'**
  String get financialFormNew;

  /// No description provided for @financialFormEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit transaction'**
  String get financialFormEdit;

  /// No description provided for @financialFormSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Record income or expenses to keep the production balance updated.'**
  String get financialFormSubtitle;

  /// No description provided for @financialAmountInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount greater than 0 with up to two decimals.'**
  String get financialAmountInvalid;

  /// No description provided for @financialTypeIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get financialTypeIncome;

  /// No description provided for @financialTypeExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get financialTypeExpense;

  /// No description provided for @financialCategoryMilk.
  ///
  /// In en, this message translates to:
  /// **'Milk sales'**
  String get financialCategoryMilk;

  /// No description provided for @financialCategoryLivestock.
  ///
  /// In en, this message translates to:
  /// **'Livestock sales'**
  String get financialCategoryLivestock;

  /// No description provided for @financialCategoryFeed.
  ///
  /// In en, this message translates to:
  /// **'Feed'**
  String get financialCategoryFeed;

  /// No description provided for @financialCategoryVeterinary.
  ///
  /// In en, this message translates to:
  /// **'Veterinary'**
  String get financialCategoryVeterinary;

  /// No description provided for @financialCategoryTransport.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get financialCategoryTransport;

  /// No description provided for @financialCategoryOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get financialCategoryOther;

  /// No description provided for @financialEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get financialEdit;

  /// No description provided for @financialDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get financialDelete;

  /// No description provided for @financialSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get financialSave;

  /// No description provided for @financialClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get financialClose;

  /// No description provided for @financialFilterTitle.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get financialFilterTitle;

  /// No description provided for @financialFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get financialFilterAll;

  /// No description provided for @financialFilterDates.
  ///
  /// In en, this message translates to:
  /// **'Date range'**
  String get financialFilterDates;

  /// No description provided for @financialFilterRange.
  ///
  /// In en, this message translates to:
  /// **'{from} to {to}'**
  String financialFilterRange(String from, String to);

  /// No description provided for @financialFilterClear.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get financialFilterClear;

  /// No description provided for @financialCurrencyAmount.
  ///
  /// In en, this message translates to:
  /// **'S/ {amount}'**
  String financialCurrencyAmount(String amount);

  /// No description provided for @financialSavedOffline.
  ///
  /// In en, this message translates to:
  /// **'No connection: the transaction is saved on this device and will be sent later.'**
  String get financialSavedOffline;

  /// No description provided for @analyticsNavTitle.
  ///
  /// In en, this message translates to:
  /// **'Analytics'**
  String get analyticsNavTitle;

  /// No description provided for @analyticsTitle.
  ///
  /// In en, this message translates to:
  /// **'Analytics'**
  String get analyticsTitle;

  /// No description provided for @analyticsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Indicators and traceability.'**
  String get analyticsSubtitle;

  /// No description provided for @analyticsAnimals.
  ///
  /// In en, this message translates to:
  /// **'Registered animals'**
  String get analyticsAnimals;

  /// No description provided for @analyticsAlerts.
  ///
  /// In en, this message translates to:
  /// **'Health alerts'**
  String get analyticsAlerts;

  /// No description provided for @analyticsRecords.
  ///
  /// In en, this message translates to:
  /// **'Health records'**
  String get analyticsRecords;

  /// No description provided for @analyticsClients.
  ///
  /// In en, this message translates to:
  /// **'Assigned clients'**
  String get analyticsClients;

  /// No description provided for @analyticsPatients.
  ///
  /// In en, this message translates to:
  /// **'Monitored patients'**
  String get analyticsPatients;

  /// No description provided for @analyticsActiveFarms.
  ///
  /// In en, this message translates to:
  /// **'{count} active farms'**
  String analyticsActiveFarms(int count);

  /// No description provided for @analyticsHealthyCount.
  ///
  /// In en, this message translates to:
  /// **'{count} healthy'**
  String analyticsHealthyCount(int count);

  /// No description provided for @analyticsBalance.
  ///
  /// In en, this message translates to:
  /// **'Balance {amount}'**
  String analyticsBalance(String amount);

  /// No description provided for @analyticsFarmsFollowed.
  ///
  /// In en, this message translates to:
  /// **'{count} farms followed'**
  String analyticsFarmsFollowed(int count);

  /// No description provided for @analyticsNeedAttention.
  ///
  /// In en, this message translates to:
  /// **'{count} need attention'**
  String analyticsNeedAttention(int count);

  /// No description provided for @analyticsPendingFollowUps.
  ///
  /// In en, this message translates to:
  /// **'{count} pending follow-ups'**
  String analyticsPendingFollowUps(int count);

  /// No description provided for @analyticsChipProduction.
  ///
  /// In en, this message translates to:
  /// **'Production'**
  String get analyticsChipProduction;

  /// No description provided for @analyticsChipHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get analyticsChipHealth;

  /// No description provided for @analyticsChipClients.
  ///
  /// In en, this message translates to:
  /// **'Clients'**
  String get analyticsChipClients;

  /// No description provided for @analyticsChipFinance.
  ///
  /// In en, this message translates to:
  /// **'Finance'**
  String get analyticsChipFinance;

  /// No description provided for @analyticsChipActivities.
  ///
  /// In en, this message translates to:
  /// **'Activities'**
  String get analyticsChipActivities;

  /// No description provided for @analyticsHerdStatus.
  ///
  /// In en, this message translates to:
  /// **'Herd status'**
  String get analyticsHerdStatus;

  /// No description provided for @analyticsRecordsByType.
  ///
  /// In en, this message translates to:
  /// **'Records by type'**
  String get analyticsRecordsByType;

  /// No description provided for @analyticsAnimalsBySpecies.
  ///
  /// In en, this message translates to:
  /// **'Animals by species'**
  String get analyticsAnimalsBySpecies;

  /// No description provided for @analyticsRecordsOverTime.
  ///
  /// In en, this message translates to:
  /// **'Health records over time'**
  String get analyticsRecordsOverTime;

  /// No description provided for @analyticsFinances.
  ///
  /// In en, this message translates to:
  /// **'Income and expenses'**
  String get analyticsFinances;

  /// No description provided for @analyticsVisitsByHerd.
  ///
  /// In en, this message translates to:
  /// **'Health visits by farm'**
  String get analyticsVisitsByHerd;

  /// No description provided for @analyticsActivitiesByStatus.
  ///
  /// In en, this message translates to:
  /// **'Activities by status'**
  String get analyticsActivitiesByStatus;

  /// No description provided for @analyticsKindOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get analyticsKindOther;

  /// No description provided for @analyticsNoData.
  ///
  /// In en, this message translates to:
  /// **'No data yet.'**
  String get analyticsNoData;

  /// No description provided for @analyticsStatusHealthy.
  ///
  /// In en, this message translates to:
  /// **'Healthy'**
  String get analyticsStatusHealthy;

  /// No description provided for @analyticsStatusObservation.
  ///
  /// In en, this message translates to:
  /// **'Under observation'**
  String get analyticsStatusObservation;

  /// No description provided for @analyticsStatusInTreatment.
  ///
  /// In en, this message translates to:
  /// **'In treatment'**
  String get analyticsStatusInTreatment;

  /// No description provided for @analyticsChartSummary.
  ///
  /// In en, this message translates to:
  /// **'{title}: {values}'**
  String analyticsChartSummary(String title, String values);

  /// No description provided for @devicesNavTitle.
  ///
  /// In en, this message translates to:
  /// **'IoT devices'**
  String get devicesNavTitle;

  /// No description provided for @devicesTitle.
  ///
  /// In en, this message translates to:
  /// **'IoT devices'**
  String get devicesTitle;

  /// No description provided for @devicesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Basic readings from sensors linked to farms or livestock animals.'**
  String get devicesSubtitle;

  /// No description provided for @devicesNew.
  ///
  /// In en, this message translates to:
  /// **'Add device'**
  String get devicesNew;

  /// No description provided for @devicesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No devices linked to your farms or animals.'**
  String get devicesEmpty;

  /// No description provided for @devicesSerial.
  ///
  /// In en, this message translates to:
  /// **'Serial number'**
  String get devicesSerial;

  /// No description provided for @devicesLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get devicesLocation;

  /// No description provided for @devicesLocationFarm.
  ///
  /// In en, this message translates to:
  /// **'Farm: {name}'**
  String devicesLocationFarm(String name);

  /// No description provided for @devicesLocationAnimal.
  ///
  /// In en, this message translates to:
  /// **'Animal: {name}'**
  String devicesLocationAnimal(String name);

  /// No description provided for @devicesUnassigned.
  ///
  /// In en, this message translates to:
  /// **'Unassigned'**
  String get devicesUnassigned;

  /// No description provided for @devicesReadings.
  ///
  /// In en, this message translates to:
  /// **'Readings'**
  String get devicesReadings;

  /// No description provided for @devicesReadingsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} registered'**
  String devicesReadingsCount(int count);

  /// No description provided for @devicesLatest.
  ///
  /// In en, this message translates to:
  /// **'Latest'**
  String get devicesLatest;

  /// No description provided for @devicesNoReadings.
  ///
  /// In en, this message translates to:
  /// **'No readings'**
  String get devicesNoReadings;

  /// No description provided for @devicesLatestReading.
  ///
  /// In en, this message translates to:
  /// **'Last reading'**
  String get devicesLatestReading;

  /// No description provided for @devicesHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get devicesHistory;

  /// No description provided for @devicesHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Reading history'**
  String get devicesHistoryTitle;

  /// No description provided for @devicesHistoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'This device has not reported any readings yet.'**
  String get devicesHistoryEmpty;

  /// No description provided for @devicesConfirmDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm deletion'**
  String get devicesConfirmDeleteTitle;

  /// No description provided for @devicesConfirmDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete the device \"{name}\"? This cannot be undone.'**
  String devicesConfirmDelete(String name);

  /// No description provided for @devicesFormNew.
  ///
  /// In en, this message translates to:
  /// **'Add IoT device'**
  String get devicesFormNew;

  /// No description provided for @devicesFormEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit IoT device'**
  String get devicesFormEdit;

  /// No description provided for @devicesFormSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Register the device and assign it to a farm or livestock animal.'**
  String get devicesFormSubtitle;

  /// No description provided for @devicesName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get devicesName;

  /// No description provided for @devicesNameHint.
  ///
  /// In en, this message translates to:
  /// **'E.g. Sensor collar 01'**
  String get devicesNameHint;

  /// No description provided for @devicesType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get devicesType;

  /// No description provided for @devicesSerialHint.
  ///
  /// In en, this message translates to:
  /// **'E.g. IOT-ANI-001'**
  String get devicesSerialHint;

  /// No description provided for @devicesStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get devicesStatus;

  /// No description provided for @devicesAssignTo.
  ///
  /// In en, this message translates to:
  /// **'Assign to'**
  String get devicesAssignTo;

  /// No description provided for @devicesFarm.
  ///
  /// In en, this message translates to:
  /// **'Farm'**
  String get devicesFarm;

  /// No description provided for @devicesAnimal.
  ///
  /// In en, this message translates to:
  /// **'Animal'**
  String get devicesAnimal;

  /// No description provided for @devicesSelect.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get devicesSelect;

  /// No description provided for @devicesTypeScale.
  ///
  /// In en, this message translates to:
  /// **'Scale'**
  String get devicesTypeScale;

  /// No description provided for @devicesTypeCollar.
  ///
  /// In en, this message translates to:
  /// **'Smart collar'**
  String get devicesTypeCollar;

  /// No description provided for @devicesTypeEarTag.
  ///
  /// In en, this message translates to:
  /// **'Identification ear tag'**
  String get devicesTypeEarTag;

  /// No description provided for @devicesTypeThermalCamera.
  ///
  /// In en, this message translates to:
  /// **'Thermal camera'**
  String get devicesTypeThermalCamera;

  /// No description provided for @devicesTypeWeatherStation.
  ///
  /// In en, this message translates to:
  /// **'Weather station'**
  String get devicesTypeWeatherStation;

  /// No description provided for @devicesTypeEnvironmental.
  ///
  /// In en, this message translates to:
  /// **'Environmental sensor'**
  String get devicesTypeEnvironmental;

  /// No description provided for @devicesStatusOnline.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get devicesStatusOnline;

  /// No description provided for @devicesStatusMaintenance.
  ///
  /// In en, this message translates to:
  /// **'Maintenance'**
  String get devicesStatusMaintenance;

  /// No description provided for @devicesStatusOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get devicesStatusOffline;

  /// No description provided for @devicesMetricWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get devicesMetricWeight;

  /// No description provided for @devicesMetricTemperature.
  ///
  /// In en, this message translates to:
  /// **'Temperature'**
  String get devicesMetricTemperature;

  /// No description provided for @devicesMetricHumidity.
  ///
  /// In en, this message translates to:
  /// **'Humidity'**
  String get devicesMetricHumidity;

  /// No description provided for @devicesMetricHeartRate.
  ///
  /// In en, this message translates to:
  /// **'Heart rate'**
  String get devicesMetricHeartRate;

  /// No description provided for @devicesEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get devicesEdit;

  /// No description provided for @devicesDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get devicesDelete;

  /// No description provided for @devicesSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get devicesSave;

  /// No description provided for @devicesCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get devicesCancel;

  /// No description provided for @subscriptionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions'**
  String get subscriptionsTitle;

  /// No description provided for @subscriptionsCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current plan'**
  String get subscriptionsCurrent;

  /// No description provided for @subscriptionsNone.
  ///
  /// In en, this message translates to:
  /// **'You do not have an active plan yet. Choose one below.'**
  String get subscriptionsNone;

  /// No description provided for @subscriptionsUnknownPlan.
  ///
  /// In en, this message translates to:
  /// **'Active plan'**
  String get subscriptionsUnknownPlan;

  /// No description provided for @subscriptionsSince.
  ///
  /// In en, this message translates to:
  /// **'Since {date}'**
  String subscriptionsSince(String date);

  /// No description provided for @subscriptionsStatusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get subscriptionsStatusActive;

  /// No description provided for @subscriptionsPlans.
  ///
  /// In en, this message translates to:
  /// **'Available plans'**
  String get subscriptionsPlans;

  /// No description provided for @subscriptionsPlansEmpty.
  ///
  /// In en, this message translates to:
  /// **'There are no plans available right now.'**
  String get subscriptionsPlansEmpty;

  /// No description provided for @subscriptionsPriceMonth.
  ///
  /// In en, this message translates to:
  /// **'{price} per month'**
  String subscriptionsPriceMonth(String price);

  /// No description provided for @subscriptionsAnimalsLimit.
  ///
  /// In en, this message translates to:
  /// **'Animal limit: {count}'**
  String subscriptionsAnimalsLimit(int count);

  /// No description provided for @subscriptionsCurrentPlanTag.
  ///
  /// In en, this message translates to:
  /// **'Your current plan'**
  String get subscriptionsCurrentPlanTag;

  /// No description provided for @subscriptionsSubscribe.
  ///
  /// In en, this message translates to:
  /// **'Subscribe'**
  String get subscriptionsSubscribe;

  /// No description provided for @subscriptionsSwitch.
  ///
  /// In en, this message translates to:
  /// **'Switch to this plan'**
  String get subscriptionsSwitch;

  /// No description provided for @subscriptionsCheckoutNote.
  ///
  /// In en, this message translates to:
  /// **'You will pay on Stripe\'s secure page, in your browser. Then you come back to AniTec.'**
  String get subscriptionsCheckoutNote;

  /// No description provided for @subscriptionsNoBrowser.
  ///
  /// In en, this message translates to:
  /// **'No browser is available to complete the payment.'**
  String get subscriptionsNoBrowser;

  /// No description provided for @subscriptionsPayments.
  ///
  /// In en, this message translates to:
  /// **'Payment history'**
  String get subscriptionsPayments;

  /// No description provided for @subscriptionsPaymentsEmpty.
  ///
  /// In en, this message translates to:
  /// **'There are no payments yet.'**
  String get subscriptionsPaymentsEmpty;

  /// No description provided for @subscriptionsPaymentPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get subscriptionsPaymentPaid;

  /// No description provided for @subscriptionsPaymentPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get subscriptionsPaymentPending;

  /// No description provided for @subscriptionsPaymentFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get subscriptionsPaymentFailed;

  /// No description provided for @subscriptionsPaymentRefunded.
  ///
  /// In en, this message translates to:
  /// **'Refunded'**
  String get subscriptionsPaymentRefunded;

  /// No description provided for @subscriptionsPaymentOther.
  ///
  /// In en, this message translates to:
  /// **'Not completed'**
  String get subscriptionsPaymentOther;

  /// No description provided for @subscriptionsResultTitle.
  ///
  /// In en, this message translates to:
  /// **'Subscription'**
  String get subscriptionsResultTitle;

  /// No description provided for @subscriptionsResultConfirming.
  ///
  /// In en, this message translates to:
  /// **'Confirming your payment…'**
  String get subscriptionsResultConfirming;

  /// No description provided for @subscriptionsResultSuccess.
  ///
  /// In en, this message translates to:
  /// **'Payment confirmed'**
  String get subscriptionsResultSuccess;

  /// No description provided for @subscriptionsResultSuccessBody.
  ///
  /// In en, this message translates to:
  /// **'Your {plan} plan is now active.'**
  String subscriptionsResultSuccessBody(String plan);

  /// No description provided for @subscriptionsResultSuccessBodyGeneric.
  ///
  /// In en, this message translates to:
  /// **'Your subscription is now active.'**
  String get subscriptionsResultSuccessBodyGeneric;

  /// No description provided for @subscriptionsResultCancelled.
  ///
  /// In en, this message translates to:
  /// **'Payment cancelled'**
  String get subscriptionsResultCancelled;

  /// No description provided for @subscriptionsResultCancelledBody.
  ///
  /// In en, this message translates to:
  /// **'You were not charged.'**
  String get subscriptionsResultCancelledBody;

  /// No description provided for @subscriptionsResultMissing.
  ///
  /// In en, this message translates to:
  /// **'The payment could not be identified. Open Subscriptions to check your plan.'**
  String get subscriptionsResultMissing;

  /// No description provided for @subscriptionsResultNotCompleted.
  ///
  /// In en, this message translates to:
  /// **'Stripe has not confirmed this payment yet. If you already paid, try again in a moment.'**
  String get subscriptionsResultNotCompleted;

  /// No description provided for @subscriptionsResultRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get subscriptionsResultRetry;

  /// No description provided for @subscriptionsResultDone.
  ///
  /// In en, this message translates to:
  /// **'Back to subscriptions'**
  String get subscriptionsResultDone;

  /// No description provided for @scannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan animal tag'**
  String get scannerTitle;

  /// No description provided for @scannerHint.
  ///
  /// In en, this message translates to:
  /// **'Point the camera at the code on the animal tag (QR or barcode).'**
  String get scannerHint;

  /// No description provided for @scannerPermission.
  ///
  /// In en, this message translates to:
  /// **'The camera is needed to read tag codes. You can also type the code below.'**
  String get scannerPermission;

  /// No description provided for @scannerDenied.
  ///
  /// In en, this message translates to:
  /// **'Camera access was denied. You can allow it, or type the code below.'**
  String get scannerDenied;

  /// No description provided for @scannerUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The camera is not available on this device. Type the tag code below.'**
  String get scannerUnavailable;

  /// No description provided for @scannerGrant.
  ///
  /// In en, this message translates to:
  /// **'Allow camera'**
  String get scannerGrant;

  /// No description provided for @scannerFound.
  ///
  /// In en, this message translates to:
  /// **'Animal found'**
  String get scannerFound;

  /// No description provided for @scannerNotFound.
  ///
  /// In en, this message translates to:
  /// **'No animal with the code \"{code}\" in your records.'**
  String scannerNotFound(String code);

  /// No description provided for @scannerOpen.
  ///
  /// In en, this message translates to:
  /// **'Open record'**
  String get scannerOpen;

  /// No description provided for @scannerAgain.
  ///
  /// In en, this message translates to:
  /// **'Scan again'**
  String get scannerAgain;

  /// No description provided for @scannerManualTitle.
  ///
  /// In en, this message translates to:
  /// **'Or type the code'**
  String get scannerManualTitle;

  /// No description provided for @scannerManualLabel.
  ///
  /// In en, this message translates to:
  /// **'Tag code'**
  String get scannerManualLabel;

  /// No description provided for @scannerLookup.
  ///
  /// In en, this message translates to:
  /// **'Look up'**
  String get scannerLookup;

  /// No description provided for @scannerStatusHealthy.
  ///
  /// In en, this message translates to:
  /// **'Healthy'**
  String get scannerStatusHealthy;

  /// No description provided for @scannerStatusObservation.
  ///
  /// In en, this message translates to:
  /// **'Under observation'**
  String get scannerStatusObservation;

  /// No description provided for @scannerStatusInTreatment.
  ///
  /// In en, this message translates to:
  /// **'In treatment'**
  String get scannerStatusInTreatment;

  /// No description provided for @scannerStatusSold.
  ///
  /// In en, this message translates to:
  /// **'Sold'**
  String get scannerStatusSold;

  /// No description provided for @scannerStatusArchived.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get scannerStatusArchived;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+country codes are specified.
  switch (locale.languageCode) {
    case 'es':
      {
        switch (locale.countryCode) {
          case '419':
            return AppLocalizationsEs419();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
