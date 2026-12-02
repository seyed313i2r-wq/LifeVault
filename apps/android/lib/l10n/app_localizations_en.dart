// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'LifeVault';

  @override
  String get appTagline => 'Your private, local-first personal document vault';

  @override
  String get offlineBadge => '100% Offline • Encrypted Locally';

  @override
  String get languageLabel => 'Language';

  @override
  String get languagePersian => 'فارسی (Persian)';

  @override
  String get languageEnglish => 'English (US)';

  @override
  String get calendarLabel => 'Preferred Calendar';

  @override
  String get calendarJalali => 'Solar Hijri (Jalali)';

  @override
  String get calendarGregorian => 'Gregorian';

  @override
  String get themeLabel => 'Appearance';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get onboardingTitle => 'Own Your Important Documents';

  @override
  String get onboardingSubtitle =>
      'Encrypted on your device with zero cloud servers, zero tracking, and full Persian & English support.';

  @override
  String get onboardingFeatureCryptoTitle => 'Strong Local Encryption';

  @override
  String get onboardingFeatureCryptoDesc =>
      'AES-256-GCM & Argon2id protect every document and note at rest.';

  @override
  String get onboardingFeatureBilingualTitle => 'Built for Both Calendars';

  @override
  String get onboardingFeatureBilingualDesc =>
      'Track Jalali and Gregorian expirations side by side without friction.';

  @override
  String get onboardingFeatureOfflineTitle => 'Always Available Offline';

  @override
  String get onboardingFeatureOfflineDesc =>
      'Instant access at airports, clinics, or offices—even with no signal.';

  @override
  String get onboardingGetStarted => 'Create Local Vault';

  @override
  String get createVaultTitle => 'Create Your Vault';

  @override
  String get createVaultSubtitle =>
      'Choose a strong master passphrase. LifeVault has no server and cannot reset a forgotten passphrase.';

  @override
  String get passphraseLabel => 'Master Passphrase';

  @override
  String get passphraseConfirmLabel => 'Confirm Passphrase';

  @override
  String get passphraseHint => 'At least 8 characters (words + digits)';

  @override
  String get passphraseTooShort => 'Use at least 8 characters.';

  @override
  String get passphraseMismatch => 'Passphrases do not match.';

  @override
  String get zeroRecoveryAck =>
      'I understand there is no cloud password reset and I am responsible for keeping backups.';

  @override
  String get zeroRecoveryRequired =>
      'Please acknowledge the zero-recovery notice to continue.';

  @override
  String get createVaultButton => 'Initialize Encrypted Vault';

  @override
  String get creatingVaultStatus => 'Deriving keys & encrypting vault…';

  @override
  String get unlockTitle => 'Vault Locked';

  @override
  String get unlockSubtitle =>
      'Enter your master passphrase to decrypt your local vault.';

  @override
  String get unlockButton => 'Unlock Vault';

  @override
  String get unlockBiometricButton => 'Unlock with Biometrics';

  @override
  String get unlockWrongPassphrase => 'Incorrect passphrase. Please try again.';

  @override
  String get biometricConvenienceNote =>
      'Biometrics is a quick-unlock convenience; your master passphrase remains the primary key.';

  @override
  String get navDashboard => 'Dashboard';

  @override
  String get navLibrary => 'Library';

  @override
  String get navCategories => 'Categories';

  @override
  String get navSettings => 'Settings';

  @override
  String get importDocumentAction => 'Import';

  @override
  String get dashboardGreeting => 'Personal Vault';

  @override
  String dashboardProtectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count encrypted documents',
      one: '1 encrypted document',
      zero: 'No documents yet',
    );
    return '$_temp0';
  }

  @override
  String get dashboardExpiringSoon => 'Expiring Soon';

  @override
  String get dashboardPinnedDocs => 'Pinned Shortcuts';

  @override
  String get dashboardRecentDocs => 'Recently Added';

  @override
  String get dashboardQuickImport => 'Import Document';

  @override
  String get dashboardNoExpiring =>
      'No documents expiring in the next 60 days.';

  @override
  String get dashboardEmptyTitle => 'Your vault is ready';

  @override
  String get dashboardEmptySubtitle =>
      'Import your passport, national ID, insurance, or medical records to keep them safe offline.';

  @override
  String get loadDemoSampleAction => 'Add Sample Bilingual Records';

  @override
  String get librarySearchHint => 'Search titles, codes, tags, notes…';

  @override
  String get libraryFilterAll => 'All';

  @override
  String get libraryFilterPinned => 'Pinned';

  @override
  String get libraryFilterExpiring => 'Expiring';

  @override
  String get libraryFilterArchived => 'Archived';

  @override
  String get libraryEmptyResults => 'No matching documents found.';

  @override
  String get categoriesTitle => 'Categories';

  @override
  String categoriesDocCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count documents',
      one: '1 document',
      zero: 'Empty',
    );
    return '$_temp0';
  }

  @override
  String get importSheetTitle => 'Add Document';

  @override
  String get importPickFileButton => 'Select PDF or Image File';

  @override
  String get importNoFileSelected =>
      'No file attached yet (metadata-only or attach file)';

  @override
  String importFileSelected(String fileName, String sizeLabel) {
    return '$fileName ($sizeLabel)';
  }

  @override
  String get fieldTitle => 'Document Title';

  @override
  String get fieldTitleRequired => 'Please enter a document title.';

  @override
  String get fieldCategory => 'Category';

  @override
  String get fieldOwner => 'Person / Owner';

  @override
  String get fieldReferenceNumber => 'Document / ID Number';

  @override
  String get fieldExpiryDate => 'Expiry Date';

  @override
  String get fieldCalendarSystem => 'Date Calendar';

  @override
  String get fieldNoExpiry => 'No expiry date';

  @override
  String get fieldPickExpiry => 'Set Expiry Date';

  @override
  String get fieldClearExpiry => 'Clear';

  @override
  String get fieldTags => 'Tags (comma separated)';

  @override
  String get fieldNotes => 'Notes';

  @override
  String get fieldPinDocument => 'Pin to Dashboard';

  @override
  String get saveDocumentButton => 'Encrypt & Save';

  @override
  String get savingDocumentStatus => 'Encrypting attachment & updating index…';

  @override
  String get detailReferenceCopied => 'Reference number copied to clipboard';

  @override
  String detailExpiresInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Expires in $days days',
      one: 'Expires tomorrow',
      zero: 'Expires today',
    );
    return '$_temp0';
  }

  @override
  String detailExpiredDaysAgo(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Expired $days days ago',
      one: 'Expired yesterday',
    );
    return '$_temp0';
  }

  @override
  String get detailAttachmentLabel => 'Encrypted Attachment';

  @override
  String get detailVerifyIntegrity => 'Verify Encrypted Blob Integrity';

  @override
  String detailIntegrityOk(int bytes) {
    return 'AES-256-GCM & SHA-256 integrity verified ($bytes bytes)';
  }

  @override
  String get detailDeleteDocument => 'Delete Document';

  @override
  String get detailDeleteConfirmTitle => 'Delete Permanently?';

  @override
  String get detailDeleteConfirmBody =>
      'This permanently purges the document metadata and its encrypted attachment.';

  @override
  String get cancelAction => 'Cancel';

  @override
  String get deleteAction => 'Delete';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsSectionPreferences => 'Language, Calendar & Theme';

  @override
  String get settingsSectionSecurity => 'Security & Privacy';

  @override
  String get settingsFlagSecure => 'Block Screenshots & App Switcher Preview';

  @override
  String get settingsFlagSecureDesc =>
      'Enables Android FLAG_SECURE across all vault screens.';

  @override
  String get settingsBiometricToggle => 'Enable Biometric Quick Unlock';

  @override
  String get settingsBiometricUnavailable =>
      'Biometric authentication is unavailable on this device.';

  @override
  String get settingsLockNow => 'Lock Vault Now';

  @override
  String get settingsSectionVaultInfo => 'Vault Architecture & Status';

  @override
  String settingsCryptoSummary(int mKib, int tIters) {
    return 'Envelope: Argon2id ($mKib KiB, t=$tIters) + HKDF-SHA-256 + AES-256-GCM';
  }

  @override
  String get settingsOfflineSummary =>
      'Zero network permissions • Local encrypted storage';

  @override
  String get categoryIdentity => 'Identity & Civil';

  @override
  String get categoryHealth => 'Health & Medical';

  @override
  String get categoryFinance => 'Finance & Tax';

  @override
  String get categoryHousing => 'Housing & Property';

  @override
  String get categoryVehicles => 'Vehicles';

  @override
  String get categoryWork => 'Education & Work';

  @override
  String get categoryOther => 'Other Records';

  @override
  String get ownerSelf => 'Self';

  @override
  String get ownerFamily => 'Family';
}
