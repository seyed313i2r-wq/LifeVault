import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fa.dart';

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
    Locale('fa'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'LifeVault'**
  String get appTitle;

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'Your private, local-first personal document vault'**
  String get appTagline;

  /// No description provided for @offlineBadge.
  ///
  /// In en, this message translates to:
  /// **'100% Offline • Encrypted Locally'**
  String get offlineBadge;

  /// No description provided for @languageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageLabel;

  /// No description provided for @languagePersian.
  ///
  /// In en, this message translates to:
  /// **'فارسی (Persian)'**
  String get languagePersian;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English (US)'**
  String get languageEnglish;

  /// No description provided for @calendarLabel.
  ///
  /// In en, this message translates to:
  /// **'Preferred Calendar'**
  String get calendarLabel;

  /// No description provided for @calendarJalali.
  ///
  /// In en, this message translates to:
  /// **'Solar Hijri (Jalali)'**
  String get calendarJalali;

  /// No description provided for @calendarGregorian.
  ///
  /// In en, this message translates to:
  /// **'Gregorian'**
  String get calendarGregorian;

  /// No description provided for @themeLabel.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get themeLabel;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @onboardingTitle.
  ///
  /// In en, this message translates to:
  /// **'Own Your Important Documents'**
  String get onboardingTitle;

  /// No description provided for @onboardingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Encrypted on your device with zero cloud servers, zero tracking, and full Persian & English support.'**
  String get onboardingSubtitle;

  /// No description provided for @onboardingFeatureCryptoTitle.
  ///
  /// In en, this message translates to:
  /// **'Strong Local Encryption'**
  String get onboardingFeatureCryptoTitle;

  /// No description provided for @onboardingFeatureCryptoDesc.
  ///
  /// In en, this message translates to:
  /// **'AES-256-GCM & Argon2id protect every document and note at rest.'**
  String get onboardingFeatureCryptoDesc;

  /// No description provided for @onboardingFeatureBilingualTitle.
  ///
  /// In en, this message translates to:
  /// **'Built for Both Calendars'**
  String get onboardingFeatureBilingualTitle;

  /// No description provided for @onboardingFeatureBilingualDesc.
  ///
  /// In en, this message translates to:
  /// **'Track Jalali and Gregorian expirations side by side without friction.'**
  String get onboardingFeatureBilingualDesc;

  /// No description provided for @onboardingFeatureOfflineTitle.
  ///
  /// In en, this message translates to:
  /// **'Always Available Offline'**
  String get onboardingFeatureOfflineTitle;

  /// No description provided for @onboardingFeatureOfflineDesc.
  ///
  /// In en, this message translates to:
  /// **'Instant access at airports, clinics, or offices—even with no signal.'**
  String get onboardingFeatureOfflineDesc;

  /// No description provided for @onboardingGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Create Local Vault'**
  String get onboardingGetStarted;

  /// No description provided for @createVaultTitle.
  ///
  /// In en, this message translates to:
  /// **'Create Your Vault'**
  String get createVaultTitle;

  /// No description provided for @createVaultSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a strong master passphrase. LifeVault has no server and cannot reset a forgotten passphrase.'**
  String get createVaultSubtitle;

  /// No description provided for @passphraseLabel.
  ///
  /// In en, this message translates to:
  /// **'Master Passphrase'**
  String get passphraseLabel;

  /// No description provided for @passphraseConfirmLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm Passphrase'**
  String get passphraseConfirmLabel;

  /// No description provided for @passphraseHint.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters (words + digits)'**
  String get passphraseHint;

  /// No description provided for @passphraseTooShort.
  ///
  /// In en, this message translates to:
  /// **'Use at least 8 characters.'**
  String get passphraseTooShort;

  /// No description provided for @passphraseMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passphrases do not match.'**
  String get passphraseMismatch;

  /// No description provided for @zeroRecoveryAck.
  ///
  /// In en, this message translates to:
  /// **'I understand there is no cloud password reset and I am responsible for keeping backups.'**
  String get zeroRecoveryAck;

  /// No description provided for @zeroRecoveryRequired.
  ///
  /// In en, this message translates to:
  /// **'Please acknowledge the zero-recovery notice to continue.'**
  String get zeroRecoveryRequired;

  /// No description provided for @createVaultButton.
  ///
  /// In en, this message translates to:
  /// **'Initialize Encrypted Vault'**
  String get createVaultButton;

  /// No description provided for @creatingVaultStatus.
  ///
  /// In en, this message translates to:
  /// **'Deriving keys & encrypting vault…'**
  String get creatingVaultStatus;

  /// No description provided for @unlockTitle.
  ///
  /// In en, this message translates to:
  /// **'Vault Locked'**
  String get unlockTitle;

  /// No description provided for @unlockSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your master passphrase to decrypt your local vault.'**
  String get unlockSubtitle;

  /// No description provided for @unlockButton.
  ///
  /// In en, this message translates to:
  /// **'Unlock Vault'**
  String get unlockButton;

  /// No description provided for @unlockBiometricButton.
  ///
  /// In en, this message translates to:
  /// **'Unlock with Biometrics'**
  String get unlockBiometricButton;

  /// No description provided for @unlockWrongPassphrase.
  ///
  /// In en, this message translates to:
  /// **'Incorrect passphrase. Please try again.'**
  String get unlockWrongPassphrase;

  /// No description provided for @biometricConvenienceNote.
  ///
  /// In en, this message translates to:
  /// **'Biometrics is a quick-unlock convenience; your master passphrase remains the primary key.'**
  String get biometricConvenienceNote;

  /// No description provided for @navDashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get navDashboard;

  /// No description provided for @navLibrary.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get navLibrary;

  /// No description provided for @navCategories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get navCategories;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @importDocumentAction.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get importDocumentAction;

  /// No description provided for @dashboardGreeting.
  ///
  /// In en, this message translates to:
  /// **'Personal Vault'**
  String get dashboardGreeting;

  /// No description provided for @dashboardProtectedCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No documents yet} =1{1 encrypted document} other{{count} encrypted documents}}'**
  String dashboardProtectedCount(int count);

  /// No description provided for @dashboardExpiringSoon.
  ///
  /// In en, this message translates to:
  /// **'Expiring Soon'**
  String get dashboardExpiringSoon;

  /// No description provided for @dashboardPinnedDocs.
  ///
  /// In en, this message translates to:
  /// **'Pinned Shortcuts'**
  String get dashboardPinnedDocs;

  /// No description provided for @dashboardRecentDocs.
  ///
  /// In en, this message translates to:
  /// **'Recently Added'**
  String get dashboardRecentDocs;

  /// No description provided for @dashboardQuickImport.
  ///
  /// In en, this message translates to:
  /// **'Import Document'**
  String get dashboardQuickImport;

  /// No description provided for @dashboardNoExpiring.
  ///
  /// In en, this message translates to:
  /// **'No documents expiring in the next 60 days.'**
  String get dashboardNoExpiring;

  /// No description provided for @dashboardEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your vault is ready'**
  String get dashboardEmptyTitle;

  /// No description provided for @dashboardEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Import your passport, national ID, insurance, or medical records to keep them safe offline.'**
  String get dashboardEmptySubtitle;

  /// No description provided for @loadDemoSampleAction.
  ///
  /// In en, this message translates to:
  /// **'Add Sample Bilingual Records'**
  String get loadDemoSampleAction;

  /// No description provided for @librarySearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search titles, codes, tags, notes…'**
  String get librarySearchHint;

  /// No description provided for @libraryFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get libraryFilterAll;

  /// No description provided for @libraryFilterPinned.
  ///
  /// In en, this message translates to:
  /// **'Pinned'**
  String get libraryFilterPinned;

  /// No description provided for @libraryFilterExpiring.
  ///
  /// In en, this message translates to:
  /// **'Expiring'**
  String get libraryFilterExpiring;

  /// No description provided for @libraryFilterArchived.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get libraryFilterArchived;

  /// No description provided for @libraryEmptyResults.
  ///
  /// In en, this message translates to:
  /// **'No matching documents found.'**
  String get libraryEmptyResults;

  /// No description provided for @categoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categoriesTitle;

  /// No description provided for @categoriesDocCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Empty} =1{1 document} other{{count} documents}}'**
  String categoriesDocCount(int count);

  /// No description provided for @importSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Document'**
  String get importSheetTitle;

  /// No description provided for @importPickFileButton.
  ///
  /// In en, this message translates to:
  /// **'Select PDF or Image File'**
  String get importPickFileButton;

  /// No description provided for @importNoFileSelected.
  ///
  /// In en, this message translates to:
  /// **'No file attached yet (metadata-only or attach file)'**
  String get importNoFileSelected;

  /// No description provided for @importFileSelected.
  ///
  /// In en, this message translates to:
  /// **'{fileName} ({sizeLabel})'**
  String importFileSelected(String fileName, String sizeLabel);

  /// No description provided for @fieldTitle.
  ///
  /// In en, this message translates to:
  /// **'Document Title'**
  String get fieldTitle;

  /// No description provided for @fieldTitleRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a document title.'**
  String get fieldTitleRequired;

  /// No description provided for @fieldCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get fieldCategory;

  /// No description provided for @fieldOwner.
  ///
  /// In en, this message translates to:
  /// **'Person / Owner'**
  String get fieldOwner;

  /// No description provided for @fieldReferenceNumber.
  ///
  /// In en, this message translates to:
  /// **'Document / ID Number'**
  String get fieldReferenceNumber;

  /// No description provided for @fieldExpiryDate.
  ///
  /// In en, this message translates to:
  /// **'Expiry Date'**
  String get fieldExpiryDate;

  /// No description provided for @fieldCalendarSystem.
  ///
  /// In en, this message translates to:
  /// **'Date Calendar'**
  String get fieldCalendarSystem;

  /// No description provided for @fieldNoExpiry.
  ///
  /// In en, this message translates to:
  /// **'No expiry date'**
  String get fieldNoExpiry;

  /// No description provided for @fieldPickExpiry.
  ///
  /// In en, this message translates to:
  /// **'Set Expiry Date'**
  String get fieldPickExpiry;

  /// No description provided for @fieldClearExpiry.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get fieldClearExpiry;

  /// No description provided for @fieldTags.
  ///
  /// In en, this message translates to:
  /// **'Tags (comma separated)'**
  String get fieldTags;

  /// No description provided for @fieldNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get fieldNotes;

  /// No description provided for @fieldPinDocument.
  ///
  /// In en, this message translates to:
  /// **'Pin to Dashboard'**
  String get fieldPinDocument;

  /// No description provided for @saveDocumentButton.
  ///
  /// In en, this message translates to:
  /// **'Encrypt & Save'**
  String get saveDocumentButton;

  /// No description provided for @savingDocumentStatus.
  ///
  /// In en, this message translates to:
  /// **'Encrypting attachment & updating index…'**
  String get savingDocumentStatus;

  /// No description provided for @detailReferenceCopied.
  ///
  /// In en, this message translates to:
  /// **'Reference number copied to clipboard'**
  String get detailReferenceCopied;

  /// No description provided for @detailExpiresInDays.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{Expires today} =1{Expires tomorrow} other{Expires in {days} days}}'**
  String detailExpiresInDays(int days);

  /// No description provided for @detailExpiredDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{Expired yesterday} other{Expired {days} days ago}}'**
  String detailExpiredDaysAgo(int days);

  /// No description provided for @detailAttachmentLabel.
  ///
  /// In en, this message translates to:
  /// **'Encrypted Attachment'**
  String get detailAttachmentLabel;

  /// No description provided for @detailVerifyIntegrity.
  ///
  /// In en, this message translates to:
  /// **'Verify Encrypted Blob Integrity'**
  String get detailVerifyIntegrity;

  /// No description provided for @detailIntegrityOk.
  ///
  /// In en, this message translates to:
  /// **'AES-256-GCM & SHA-256 integrity verified ({bytes} bytes)'**
  String detailIntegrityOk(int bytes);

  /// No description provided for @detailDeleteDocument.
  ///
  /// In en, this message translates to:
  /// **'Delete Document'**
  String get detailDeleteDocument;

  /// No description provided for @detailDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Permanently?'**
  String get detailDeleteConfirmTitle;

  /// No description provided for @detailDeleteConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This permanently purges the document metadata and its encrypted attachment.'**
  String get detailDeleteConfirmBody;

  /// No description provided for @cancelAction.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelAction;

  /// No description provided for @deleteAction.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteAction;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsSectionPreferences.
  ///
  /// In en, this message translates to:
  /// **'Language, Calendar & Theme'**
  String get settingsSectionPreferences;

  /// No description provided for @settingsSectionSecurity.
  ///
  /// In en, this message translates to:
  /// **'Security & Privacy'**
  String get settingsSectionSecurity;

  /// No description provided for @settingsFlagSecure.
  ///
  /// In en, this message translates to:
  /// **'Block Screenshots & App Switcher Preview'**
  String get settingsFlagSecure;

  /// No description provided for @settingsFlagSecureDesc.
  ///
  /// In en, this message translates to:
  /// **'Enables Android FLAG_SECURE across all vault screens.'**
  String get settingsFlagSecureDesc;

  /// No description provided for @settingsBiometricToggle.
  ///
  /// In en, this message translates to:
  /// **'Enable Biometric Quick Unlock'**
  String get settingsBiometricToggle;

  /// No description provided for @settingsBiometricUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Biometric authentication is unavailable on this device.'**
  String get settingsBiometricUnavailable;

  /// No description provided for @settingsLockNow.
  ///
  /// In en, this message translates to:
  /// **'Lock Vault Now'**
  String get settingsLockNow;

  /// No description provided for @settingsSectionVaultInfo.
  ///
  /// In en, this message translates to:
  /// **'Vault Architecture & Status'**
  String get settingsSectionVaultInfo;

  /// No description provided for @settingsCryptoSummary.
  ///
  /// In en, this message translates to:
  /// **'Envelope: Argon2id ({mKib} KiB, t={tIters}) + HKDF-SHA-256 + AES-256-GCM'**
  String settingsCryptoSummary(int mKib, int tIters);

  /// No description provided for @settingsOfflineSummary.
  ///
  /// In en, this message translates to:
  /// **'Zero network permissions • Local encrypted storage'**
  String get settingsOfflineSummary;

  /// No description provided for @categoryIdentity.
  ///
  /// In en, this message translates to:
  /// **'Identity & Civil'**
  String get categoryIdentity;

  /// No description provided for @categoryHealth.
  ///
  /// In en, this message translates to:
  /// **'Health & Medical'**
  String get categoryHealth;

  /// No description provided for @categoryFinance.
  ///
  /// In en, this message translates to:
  /// **'Finance & Tax'**
  String get categoryFinance;

  /// No description provided for @categoryHousing.
  ///
  /// In en, this message translates to:
  /// **'Housing & Property'**
  String get categoryHousing;

  /// No description provided for @categoryVehicles.
  ///
  /// In en, this message translates to:
  /// **'Vehicles'**
  String get categoryVehicles;

  /// No description provided for @categoryWork.
  ///
  /// In en, this message translates to:
  /// **'Education & Work'**
  String get categoryWork;

  /// No description provided for @categoryOther.
  ///
  /// In en, this message translates to:
  /// **'Other Records'**
  String get categoryOther;

  /// No description provided for @ownerSelf.
  ///
  /// In en, this message translates to:
  /// **'Self'**
  String get ownerSelf;

  /// No description provided for @ownerFamily.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get ownerFamily;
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
      <String>['en', 'fa'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fa':
      return AppLocalizationsFa();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
