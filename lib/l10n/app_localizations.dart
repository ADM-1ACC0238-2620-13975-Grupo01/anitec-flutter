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
