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
  calendarLabel: 'گاه‌شمار ترجیحی',
  calendarJalali: 'شمسی',
  calendarGregorian: 'میلادی',
  themeLabel: 'ظاهر برنامه',
  themeSystem: 'سیستم',
  themeLight: 'روشن',
  themeDark: 'تیره',

  onboardingTitle: 'مالکیت کامل اسناد مهم خود را در دست بگیرید',
  onboardingSubtitle:
    'رمزنگاری مستقیم درون مرورگر شما؛ بدون سرور، بدون ردیابی و با پشتیبانی کامل فارسی و انگلیسی.',
  onboardingFeatureCryptoTitle: 'رمزنگاری محلی WebCrypto + Argon2id',
  onboardingFeatureCryptoDesc:
    'محافظت محلی از تمام اسناد و پیوست‌ها با AES-256-GCM و HKDF-SHA-256.',
  onboardingFeatureBilingualTitle: 'تقویم شمسی و میلادی',
  onboardingFeatureBilingualDesc:
    'پایش هم‌زمان تاریخ انقضا در هر دو تقویم با محاسبه دقیق سال‌های کبیسه.',
  onboardingFeatureBrowserTitle: 'هشدار شفاف درباره حافظه مرورگر',
  onboardingFeatureBrowserDesc:
    'حافظه مرورگر (OPFS/IndexedDB) ممکن است در فشار دیسک یا پاک‌سازی پروفایل حذف شود—همیشه نسخه پشتیبان نگه دارید.',
  onboardingGetStarted: 'ساخت گاوصندوق محلی',

  createVaultTitle: 'ساخت گاوصندوق',
  createVaultSubtitle:
    'یک عبارت عبور قوی انتخاب کنید. LifeVault هیچ سروری ندارد و نمی‌تواند رمز فراموش‌شده را بازیابی کند.',
  passphraseLabel: 'عبارت عبور اصلی',
  passphraseConfirmLabel: 'تکرار عبارت عبور',
  passphraseHint: 'حداقل ۸ نویسه (ترکیب واژه و عدد)',
  passphraseTooShort: 'حداقل ۸ نویسه وارد کنید.',
  passphraseMismatch: 'عبارت‌های عبور یکسان نیستند.',
  zeroRecoveryAck:
    'می‌پذیرم که بازیابی ابری رمز وجود ندارد و حافظه مرورگر نیازمند پشتیبان‌گیری منظم است.',
  zeroRecoveryRequired: 'لطفاً برای ادامه، نبود بازیابی ابری را تأیید کنید.',
  createVaultButton: 'راه‌اندازی گاوصندوق رمزنگاری‌شده',
  creatingVaultStatus: 'در حال مشتق‌سازی کلیدها و رمزنگاری گاوصندوق…',
  backAction: 'بازگشت',

  unlockTitle: 'گاوصندوق قفل است',
  unlockSubtitle: 'برای رمزگشایی گاوصندوق مرورگر، عبارت عبور اصلی را وارد کنید.',
  unlockButton: 'بازگشایی گاوصندوق',
  unlockWrongPassphrase: 'عبارت عبور نادرست است. دوباره تلاش کنید.',

  navDashboard: 'پیشخوان',
  navLibrary: 'کتابخانه',
  navCategories: 'دسته‌ها',
  navSettings: 'تنظیمات',
  importAction: 'افزودن سند',
  lockNow: 'قفل فوری',

  dashboardGreeting: 'گاوصندوق شخصی',
  protectedCount: (n) =>
    n === 0 ? 'هنوز سندی ثبت نشده است' : n === 1 ? '۱ سند رمزنگاری‌شده' : `${n} سند رمزنگاری‌شده`,
  expiringSoon: 'نزدیک به انقضا',
  pinnedDocs: 'دسترسی سریع سنجاق‌شده',
  recentDocs: 'آخرین اسناد ثبت‌شده',
  noExpiring: 'هیچ سندی طی ۶۰ روز آینده منقضی نمی‌شود.',
  emptyTitle: 'گاوصندوق شما آماده است',
  emptySubtitle:
    'فایل PDF یا تصویر وارد کنید یا اسناد نمونه دوزبانه را برای بررسی تقویم و جست‌وجو بیفزایید.',
  loadSampleRecords: 'افزودن اسناد نمونه دوزبانه',

  searchHint: 'جست‌وجو در عنوان، کد، برچسب، یادداشت… (Ctrl/Cmd+K)',
  filterAll: 'همه',
  filterPinned: 'سنجاق‌شده',
  filterExpiring: 'در شرف انقضا',
  filterArchived: 'بایگانی',
  emptyResults: 'سندی با این مشخصات یافت نشد.',
  clearCategory: 'حذف فیلتر',

  categoriesTitle: 'دسته‌بندی‌ها',
  categoryCount: (n) => (n === 0 ? 'خالی' : n === 1 ? '۱ سند' : `${n} سند`),

  importModalTitle: 'افزودن سند جدید',
  pickFileButton: 'انتخاب یا رهاکردن فایل PDF / تصویر',
  noFileSelected: 'هنوز فایلی انتخاب نشده (فقط فراداده یا پیوست فایل)',
  fieldTitle: 'عنوان سند',
  fieldTitleRequired: 'لطفاً عنوان سند را وارد کنید.',
  fieldCategory: 'دسته‌بندی',
  fieldOwner: 'شخص / مالک',
  fieldReferenceNumber: 'شماره سند / مرجع',
  fieldExpiryDate: 'تاریخ انقضا',
  fieldNoExpiry: 'بدون تاریخ انقضا',
  fieldPickExpiry: 'ثبت تاریخ',
  fieldClearExpiry: 'پاک‌کردن',
  fieldTags: 'برچسب‌ها (با ویرگول جدا کنید)',
  fieldNotes: 'یادداشت',
  fieldPinDocument: 'سنجاق در پیشخوان',
  saveDocumentButton: 'رمزنگاری و ذخیره',

  referenceCopied: 'شماره مرجع در حافظه کپی شد',
  expiresInDays: (d) =>
    d === 0 ? 'امروز منقضی می‌شود' : d === 1 ? 'فردا منقضی می‌شود' : `${d} روز تا انقضا`,
  expiredDaysAgo: (d) => (d === 1 ? 'دیروز منقضی شد' : `${d} روز پیش منقضی شده`),
  verifyIntegrity: 'راستی‌آزمایی یکپارچگی فایل رمزنگاری‌شده',
  integrityOk: (bytes) => `اصالت AES-256-GCM و SHA-256 تأیید شد (${bytes} بایت)`,
  deleteDocument: 'حذف سند',
  deleteConfirm: 'آیا این سند و پیوست رمزنگاری‌شده آن به‌طور دائمی حذف شوند؟',
  cancelAction: 'انصراف',

  settingsPreferences: 'زبان، تقویم و ظاهر',
  settingsSecurity: 'امنیت و رمزنگاری',
  settingsBrowserStorage: 'حافظه مرورگر و پایداری',
  storagePersistedOk: 'مرورگر وضعیت حافظه پایدار را تأیید کرد (همچنان پشتیبان آفلاین تهیه کنید).',
  storageNotPersistedWarning:
    'مرورگر مجوز حافظه پایدار را نداد. داده‌ها ممکن است هنگام کمبود فضا یا در حالت Private پاک شوند—به‌طور منظم پشتیبان بگیرید.',
  storageCapabilitiesLabel: 'قابلیت‌های شناسایی‌شده مرورگر',
  cryptoSummary: (m, t) => `پوشش امنیتی: Argon2id (${m} KiB, t=${t}) + HKDF-SHA-256 + AES-256-GCM`,
};

export function getMessages(lang: LanguageCode): Messages {
  return lang === 'fa-IR' ? fa : en;
}
