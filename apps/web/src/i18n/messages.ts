// SPDX-License-Identifier: GPL-3.0-or-later

import { LanguageCode } from '../core/models/vaultModels';

export interface Messages {
  appTitle: string;
  offlineBadge: string;
  languageLabel: string;
  languagePersian: string;
  languageEnglish: string;
  calendarLabel: string;
  calendarJalali: string;
  calendarGregorian: string;
  themeLabel: string;
  themeSystem: string;
  themeLight: string;
  themeDark: string;

  onboardingTitle: string;
  onboardingSubtitle: string;
  onboardingFeatureCryptoTitle: string;
  onboardingFeatureCryptoDesc: string;
  onboardingFeatureBilingualTitle: string;
  onboardingFeatureBilingualDesc: string;
  onboardingFeatureBrowserTitle: string;
  onboardingFeatureBrowserDesc: string;
  onboardingGetStarted: string;

  createVaultTitle: string;
  createVaultSubtitle: string;
  passphraseLabel: string;
  passphraseConfirmLabel: string;
  passphraseHint: string;
  passphraseTooShort: string;
  passphraseMismatch: string;
  zeroRecoveryAck: string;
  zeroRecoveryRequired: string;
  createVaultButton: string;
  creatingVaultStatus: string;
  backAction: string;

  unlockTitle: string;
  unlockSubtitle: string;
  unlockButton: string;
  unlockWrongPassphrase: string;

  navDashboard: string;
  navLibrary: string;
  navCategories: string;
  navSettings: string;
  importAction: string;
  lockNow: string;

  dashboardGreeting: string;
  protectedCount: (n: number) => string;
  expiringSoon: string;
  pinnedDocs: string;
  recentDocs: string;
  noExpiring: string;
  emptyTitle: string;
  emptySubtitle: string;
  loadSampleRecords: string;

  searchHint: string;
  filterAll: string;
  filterPinned: string;
  filterExpiring: string;
  filterArchived: string;
  emptyResults: string;
  clearCategory: string;

  categoriesTitle: string;
  categoryCount: (n: number) => string;

  importModalTitle: string;
  pickFileButton: string;
  noFileSelected: string;
  fieldTitle: string;
  fieldTitleRequired: string;
  fieldCategory: string;
  fieldOwner: string;
  fieldReferenceNumber: string;
  fieldExpiryDate: string;
  fieldNoExpiry: string;
  fieldPickExpiry: string;
  fieldClearExpiry: string;
  fieldTags: string;
  fieldNotes: string;
  fieldPinDocument: string;
  saveDocumentButton: string;

  referenceCopied: string;
  expiresInDays: (d: number) => string;
  expiredDaysAgo: (d: number) => string;
  verifyIntegrity: string;
  integrityOk: (bytes: number) => string;
  deleteDocument: string;
  deleteConfirm: string;
  cancelAction: string;

  settingsPreferences: string;
  settingsSecurity: string;
  settingsBrowserStorage: string;
  storagePersistedOk: string;
  storageNotPersistedWarning: string;
  storageCapabilitiesLabel: string;
  cryptoSummary: (mKib: number, tIters: number) => string;
}

const en: Messages = {
  appTitle: 'LifeVault',
  offlineBadge: '100% Local • WebCrypto AES-256-GCM',
  languageLabel: 'Language',
  languagePersian: 'فارسی',
  languageEnglish: 'English',
  calendarLabel: 'Preferred Calendar',
  calendarJalali: 'Jalali',
  calendarGregorian: 'Gregorian',
  themeLabel: 'Appearance',
  themeSystem: 'System',
  themeLight: 'Light',
  themeDark: 'Dark',

  onboardingTitle: 'Own Your Important Documents',
  onboardingSubtitle:
    'Encrypted directly inside your browser with zero servers, zero telemetry, and full Persian & English support.',
  onboardingFeatureCryptoTitle: 'Local WebCrypto + Argon2id',
  onboardingFeatureCryptoDesc:
    'AES-256-GCM and HKDF-SHA-256 protect every document and attachment locally.',
  onboardingFeatureBilingualTitle: 'Jalali & Gregorian Calendars',
  onboardingFeatureBilingualDesc:
    'Track Solar Hijri and Gregorian expirations side by side with accurate leap-year math.',
  onboardingFeatureBrowserTitle: 'Honest Browser Storage Notice',
  onboardingFeatureBrowserDesc:
    'Browser storage (OPFS/IndexedDB) can be cleared by OS disk pressure or profile resets—keep encrypted backups.',
  onboardingGetStarted: 'Create Local Vault',

  createVaultTitle: 'Create Your Vault',
  createVaultSubtitle:
    'Choose a strong master passphrase. LifeVault has no server and cannot reset a forgotten passphrase.',
  passphraseLabel: 'Master Passphrase',
  passphraseConfirmLabel: 'Confirm Passphrase',
  passphraseHint: 'At least 8 characters (words + digits)',
  passphraseTooShort: 'Use at least 8 characters.',
  passphraseMismatch: 'Passphrases do not match.',
  zeroRecoveryAck:
    'I understand there is no cloud password reset and browser storage may require manual backups.',
  zeroRecoveryRequired: 'Please acknowledge the zero-recovery notice to continue.',
  createVaultButton: 'Initialize Encrypted Vault',
  creatingVaultStatus: 'Deriving keys & encrypting vault…',
  backAction: 'Back',

  unlockTitle: 'Vault Locked',
  unlockSubtitle: 'Enter your master passphrase to decrypt your browser vault.',
  unlockButton: 'Unlock Vault',
  unlockWrongPassphrase: 'Incorrect passphrase. Please try again.',

  navDashboard: 'Dashboard',
  navLibrary: 'Library',
  navCategories: 'Categories',
  navSettings: 'Settings',
  importAction: 'Add Document',
  lockNow: 'Lock Vault',

  dashboardGreeting: 'Personal Vault',
  protectedCount: (n) =>
    n === 0 ? 'No documents yet' : n === 1 ? '1 encrypted document' : `${n} encrypted documents`,
  expiringSoon: 'Expiring Soon',
  pinnedDocs: 'Pinned Shortcuts',
  recentDocs: 'Recently Added',
  noExpiring: 'No documents expiring in the next 60 days.',
  emptyTitle: 'Your vault is ready',
  emptySubtitle:
    'Import PDFs or images, or load bilingual sample records to explore Jalali/Gregorian tracking and search.',
  loadSampleRecords: 'Add Sample Bilingual Records',

  searchHint: 'Search titles, codes, tags, notes… (Ctrl/Cmd+K)',
  filterAll: 'All',
  filterPinned: 'Pinned',
  filterExpiring: 'Expiring',
  filterArchived: 'Archived',
  emptyResults: 'No matching documents found.',
  clearCategory: 'Clear filter',

  categoriesTitle: 'Categories',
  categoryCount: (n) => (n === 0 ? 'Empty' : n === 1 ? '1 document' : `${n} documents`),

  importModalTitle: 'Add Document',
  pickFileButton: 'Select or Drop PDF / Image File',
  noFileSelected: 'No file attached yet (metadata-only or attach file)',
  fieldTitle: 'Document Title',
  fieldTitleRequired: 'Please enter a document title.',
  fieldCategory: 'Category',
  fieldOwner: 'Person / Owner',
  fieldReferenceNumber: 'Document / ID Number',
  fieldExpiryDate: 'Expiry Date',
  fieldNoExpiry: 'No expiry date',
  fieldPickExpiry: 'Apply Date',
  fieldClearExpiry: 'Clear',
  fieldTags: 'Tags (comma separated)',
  fieldNotes: 'Notes',
  fieldPinDocument: 'Pin to Dashboard',
  saveDocumentButton: 'Encrypt & Save',

  referenceCopied: 'Reference number copied to clipboard',
  expiresInDays: (d) =>
    d === 0 ? 'Expires today' : d === 1 ? 'Expires tomorrow' : `Expires in ${d} days`,
  expiredDaysAgo: (d) => (d === 1 ? 'Expired yesterday' : `Expired ${d} days ago`),
  verifyIntegrity: 'Verify Encrypted Blob Integrity',
  integrityOk: (bytes) => `AES-256-GCM & SHA-256 verified (${bytes} bytes)`,
  deleteDocument: 'Delete Document',
  deleteConfirm: 'Delete this document and its encrypted attachment permanently?',
  cancelAction: 'Cancel',

  settingsPreferences: 'Language, Calendar & Theme',
  settingsSecurity: 'Security & Cryptography',
  settingsBrowserStorage: 'Browser Storage & Persistence',
  storagePersistedOk: 'Browser granted persistent storage (still keep offline backups).',
  storageNotPersistedWarning:
    'Persistent storage was NOT granted by this browser. Data may be evicted under disk pressure or in Private mode—export backups regularly.',
  storageCapabilitiesLabel: 'Detected Capabilities',
  cryptoSummary: (m, t) => `Envelope: Argon2id (${m} KiB, t=${t}) + HKDF-SHA-256 + AES-256-GCM`,
};

const fa: Messages = {
  appTitle: 'LifeVault',
  offlineBadge: '۱۰۰٪ محلی • WebCrypto AES-256-GCM',
  languageLabel: 'زبان برنامه',
  languagePersian: 'فارسی',
  languageEnglish: 'English',
  calendarLabel: 'تقویم پیش‌فرض',
  calendarJalali: 'شمسی',
  calendarGregorian: 'میلادی',
  themeLabel: 'ظاهر برنامه',
  themeSystem: 'خودکار',
  themeLight: 'روشن',
  themeDark: 'تیره',

  onboardingTitle: 'مدارک مهم‌تان همیشه امن و دم دست',
  onboardingSubtitle:
    'همه مدارک شما بدون نیاز به اینترنت و سرور، مستقیم روی مرورگر خودتان رمزگذاری و نگهداری می‌شوند؛ به زبان فارسی و انگلیسی.',
  onboardingFeatureCryptoTitle: 'امنیت محلی با WebCrypto',
  onboardingFeatureCryptoDesc:
    'فایل‌ها و یادداشت‌های شما پیش از ذخیره، به‌صورت محلی قفل و رمزگذاری می‌شوند.',
  onboardingFeatureBilingualTitle: 'تقویم شمسی و میلادی',
  onboardingFeatureBilingualDesc:
    'تاریخ انقضای مدارک ایرانی و بین‌المللی را با محاسبه دقیق سال کبیسه دنبال کنید.',
  onboardingFeatureBrowserTitle: 'نکته مهم درباره حافظه مرورگر',
  onboardingFeatureBrowserDesc:
    'حافظه مرورگر ممکن است هنگام پر شدن فضا یا پاک کردن داده‌ها حذف شود—همیشه نسخه پشتیبان نگه دارید.',
  onboardingGetStarted: 'ساخت گاوصندوق',

  createVaultTitle: 'ساخت گاوصندوق',
  createVaultSubtitle:
    'یک رمز قوی انتخاب کنید. هیچ سروری وجود ندارد؛ پس اگر رمزتان را فراموش کنید، قابل بازیابی نیست.',
  passphraseLabel: 'رمز اصلی',
  passphraseConfirmLabel: 'تکرار رمز اصلی',
  passphraseHint: 'حداقل ۸ کاراکتر (ترکیب حروف و عدد)',
  passphraseTooShort: 'رمز باید حداقل ۸ کاراکتر باشد.',
  passphraseMismatch: 'رمزها با هم یکی نیستند.',
  zeroRecoveryAck:
    'می‌دانم اگر رمز را فراموش کنم قابل بازیابی نیست و باید از مدارکم پشتیبان نگه دارم.',
  zeroRecoveryRequired: 'برای ادامه، لطفاً متن بالا را تأیید کنید.',
  createVaultButton: 'ساخت و ورود به گاوصندوق',
  creatingVaultStatus: 'در حال آماده‌سازی گاوصندوق…',
  backAction: 'بازگشت',

  unlockTitle: 'گاوصندوق قفل است',
  unlockSubtitle: 'برای باز کردن مدارک، رمز اصلی خود را وارد کنید.',
  unlockButton: 'باز کردن گاوصندوق',
  unlockWrongPassphrase: 'رمز اشتباه است. دوباره امتحان کنید.',

  navDashboard: 'خانه',
  navLibrary: 'مدارک',
  navCategories: 'دسته‌ها',
  navSettings: 'تنظیمات',
  importAction: 'افزودن مدرک',
  lockNow: 'قفل فوری',

  dashboardGreeting: 'مدارک من',
  protectedCount: (n) =>
    n === 0 ? 'هنوز مدرکی اضافه نکرده‌اید' : n === 1 ? '۱ مدرک ذخیره و قفل شده' : `${n} مدرک ذخیره و قفل شده`,
  expiringSoon: 'نزدیک انقضا',
  pinnedDocs: 'مدارک مهم (سنجاق‌شده)',
  recentDocs: 'آخرین مدارک',
  noExpiring: 'تا ۶۰ روز آینده هیچ مدرکی منقضی نمی‌شود.',
  emptyTitle: 'گاوصندوق شما آماده است',
  emptySubtitle:
    'فایل PDF یا عکس اضافه کنید یا چند مدرک نمونه دوزبانه را برای آشنایی با برنامه ببینید.',
  loadSampleRecords: 'افزودن چند مدرک نمونه',

  searchHint: 'جست‌وجوی نام، شماره مدرک، برچسب… (Ctrl/Cmd+K)',
  filterAll: 'همه',
  filterPinned: 'سنجاق‌شده',
  filterExpiring: 'نزدیک انقضا',
  filterArchived: 'بایگانی',
  emptyResults: 'هیچ مدرکی پیدا نشد.',
  clearCategory: 'حذف فیلتر',

  categoriesTitle: 'دسته‌بندی‌ها',
  categoryCount: (n) => (n === 0 ? 'بدون مدرک' : n === 1 ? '۱ مدرک' : `${n} مدرک`),

  importModalTitle: 'مدرک جدید',
  pickFileButton: 'انتخاب یا رها کردن فایل PDF یا عکس',
  noFileSelected: 'فایلی انتخاب نشده (اختیاری)',
  fieldTitle: 'نام مدرک',
  fieldTitleRequired: 'لطفاً نام مدرک را بنویسید.',
  fieldCategory: 'دسته‌بندی',
  fieldOwner: 'متعلق به',
  fieldReferenceNumber: 'شماره مدرک',
  fieldExpiryDate: 'تاریخ انقضا',
  fieldNoExpiry: 'بدون تاریخ انقضا',
  fieldPickExpiry: 'انتخاب تاریخ',
  fieldClearExpiry: 'پاک کردن',
  fieldTags: 'برچسب‌ها (با ویرگول جدا کنید)',
  fieldNotes: 'یادداشت',
  fieldPinDocument: 'نمایش در صفحه اول (سنجاق)',
  saveDocumentButton: 'ذخیره امن',

  referenceCopied: 'شماره مدرک کپی شد',
  expiresInDays: (d) =>
    d === 0 ? 'امروز منقضی می‌شود' : d === 1 ? 'فردا منقضی می‌شود' : `${d} روز تا انقضا`,
  expiredDaysAgo: (d) => (d === 1 ? 'دیروز منقضی شد' : `${d} روز پیش منقضی شده`),
  verifyIntegrity: 'بررسی سلامت فایل',
  integrityOk: (bytes) => `فایل سالم و دست‌نخورده است (${bytes} بایت)`,
  deleteDocument: 'حذف مدرک',
  deleteConfirm: 'این مدرک و فایل پیوست آن برای همیشه پاک شوند؟',
  cancelAction: 'انصراف',

  settingsPreferences: 'زبان، تقویم و ظاهر',
  settingsSecurity: 'امنیت و قفل',
  settingsBrowserStorage: 'حافظه مرورگر و پایداری',
  storagePersistedOk: 'مرورگر نگهداری پایدار را تأیید کرده است (باز هم پشتیبان آفلاین نگه دارید).',
  storageNotPersistedWarning:
    'مرورگر مجوز نگهداری دائمی نداد. ممکن است هنگام کمبود فضا یا در حالت ناشناس داده‌ها پاک شوند—به‌طور منظم پشتیبان بگیرید.',
  storageCapabilitiesLabel: 'قابلیت‌های شناسایی‌شده مرورگر',
  cryptoSummary: (m, t) => `استاندارد قفل: Argon2id (${m} KiB, t=${t}) + AES-256-GCM`,
};

export function getMessages(lang: LanguageCode): Messages {
  return lang === 'fa-IR' ? fa : en;
}
