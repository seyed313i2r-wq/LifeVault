// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Persian (`fa`).
class AppLocalizationsFa extends AppLocalizations {
  AppLocalizationsFa([String locale = 'fa']) : super(locale);

  @override
  String get appTitle => 'LifeVault';

  @override
  String get appTagline => 'فضای امن و آفلاین برای مدارک شخصی شما';

  @override
  String get offlineBadge => 'کاملاً آفلاین • محفوظ روی گوشی';

  @override
  String get languageLabel => 'زبان برنامه';

  @override
  String get languagePersian => 'فارسی';

  @override
  String get languageEnglish => 'English';

  @override
  String get calendarLabel => 'تقویم پیش‌فرض';

  @override
  String get calendarJalali => 'شمسی';

  @override
  String get calendarGregorian => 'میلادی';

  @override
  String get themeLabel => 'ظاهر برنامه';

  @override
  String get themeSystem => 'خودکار';

  @override
  String get themeLight => 'روشن';

  @override
  String get themeDark => 'تیره';

  @override
  String get onboardingTitle => 'مدارک مهم‌تان همیشه امن و دم دست';

  @override
  String get onboardingSubtitle =>
      'همه مدارک شما بدون نیاز به اینترنت و سرور، فقط روی گوشی خودتان رمزگذاری و نگهداری می‌شوند؛ به زبان فارسی و انگلیسی.';

  @override
  String get onboardingFeatureCryptoTitle => 'امنیت واقعی روی گوشی';

  @override
  String get onboardingFeatureCryptoDesc =>
      'فایل‌ها و یادداشت‌های شما پیش از ذخیره قفل و رمزگذاری می‌شوند.';

  @override
  String get onboardingFeatureBilingualTitle => 'تقویم شمسی و میلادی';

  @override
  String get onboardingFeatureBilingualDesc =>
      'تاریخ انقضای مدارک ایرانی و بین‌المللی را یکجا پیگیری کنید.';

  @override
  String get onboardingFeatureOfflineTitle =>
      'همیشه در دسترس، حتی بدون اینترنت';

  @override
  String get onboardingFeatureOfflineDesc =>
      'در فرودگاه، درمانگاه یا اداره، همیشه به مدارک خود دسترسی فوری دارید.';

  @override
  String get onboardingGetStarted => 'ساخت گاوصندوق';

  @override
  String get createVaultTitle => 'ساخت گاوصندوق';

  @override
  String get createVaultSubtitle =>
      'یک رمز قوی انتخاب کنید. هیچ سروری وجود ندارد؛ پس اگر رمزتان را فراموش کنید، امکان بازیابی آن نخواهد بود.';

  @override
  String get passphraseLabel => 'رمز اصلی';

  @override
  String get passphraseConfirmLabel => 'تکرار رمز اصلی';

  @override
  String get passphraseHint => 'حداقل ۸ کاراکتر (ترکیب حروف و عدد)';

  @override
  String get passphraseTooShort => 'رمز باید حداقل ۸ کاراکتر باشد.';

  @override
  String get passphraseMismatch => 'رمزها با هم یکی نیستند.';

  @override
  String get zeroRecoveryAck =>
      'می‌دانم اگر رمز را فراموش کنم قابل بازیابی نیست و باید از مدارکم نسخه پشتیبان نگه دارم.';

  @override
  String get zeroRecoveryRequired =>
      'برای ادامه، لطفاً متن بالا را تأیید کنید.';

  @override
  String get createVaultButton => 'ساخت و ورود به گاوصندوق';

  @override
  String get creatingVaultStatus => 'در حال آماده‌سازی گاوصندوق…';

  @override
  String get unlockTitle => 'گاوصندوق قفل است';

  @override
  String get unlockSubtitle =>
      'برای باز کردن مدارک، رمز اصلی خود را وارد کنید.';

  @override
  String get unlockButton => 'باز کردن گاوصندوق';

  @override
  String get unlockBiometricButton => 'ورود با اثر انگشت یا چهره';

  @override
  String get unlockWrongPassphrase => 'رمز اشتباه است. دوباره امتحان کنید.';

  @override
  String get biometricConvenienceNote =>
      'اثر انگشت یا چهره فقط برای ورود سریع‌تر است؛ رمز اصلی همیشه کلید اصلی شماست.';

  @override
  String get navDashboard => 'خانه';

  @override
  String get navLibrary => 'مدارک';

  @override
  String get navCategories => 'دسته‌ها';

  @override
  String get navSettings => 'تنظیمات';

  @override
  String get importDocumentAction => 'افزودن مدرک';

  @override
  String get dashboardGreeting => 'مدارک من';

  @override
  String dashboardProtectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مدرک ذخیره و قفل شده',
      one: '۱ مدرک ذخیره و قفل شده',
      zero: 'هنوز مدرکی اضافه نکرده‌اید',
    );
    return '$_temp0';
  }

  @override
  String get dashboardExpiringSoon => 'نزدیک انقضا';

  @override
  String get dashboardPinnedDocs => 'مدارک مهم (سنجاق‌شده)';

  @override
  String get dashboardRecentDocs => 'آخرین مدارک';

  @override
  String get dashboardQuickImport => 'افزودن مدرک جدید';

  @override
  String get dashboardNoExpiring => 'تا ۶۰ روز آینده هیچ مدرکی منقضی نمی‌شود.';

  @override
  String get dashboardEmptyTitle => 'گاوصندوق شما آماده است';

  @override
  String get dashboardEmptySubtitle =>
      'کارت ملی، گذرنامه، بیمه‌نامه یا آزمایش‌های پزشکی خود را برای دسترسی سریع و آفلاین اضافه کنید.';

  @override
  String get loadDemoSampleAction => 'افزودن چند مدرک نمونه';

  @override
  String get librarySearchHint => 'جست‌وجوی نام، شماره مدرک، برچسب…';

  @override
  String get libraryFilterAll => 'همه';

  @override
  String get libraryFilterPinned => 'سنجاق‌شده';

  @override
  String get libraryFilterExpiring => 'نزدیک انقضا';

  @override
  String get libraryFilterArchived => 'بایگانی';

  @override
  String get libraryEmptyResults => 'هیچ مدرکی پیدا نشد.';

  @override
  String get categoriesTitle => 'دسته‌بندی‌ها';

  @override
  String categoriesDocCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مدرک',
      one: '۱ مدرک',
      zero: 'بدون مدرک',
    );
    return '$_temp0';
  }

  @override
  String get importSheetTitle => 'مدرک جدید';

  @override
  String get importPickFileButton => 'انتخاب فایل PDF یا عکس';

  @override
  String get importNoFileSelected => 'فایلی انتخاب نشده (اختیاری)';

  @override
  String importFileSelected(String fileName, String sizeLabel) {
    return '$fileName ($sizeLabel)';
  }

  @override
  String get fieldTitle => 'نام مدرک';

  @override
  String get fieldTitleRequired => 'لطفاً نام مدرک را بنویسید.';

  @override
  String get fieldCategory => 'دسته‌بندی';

  @override
  String get fieldOwner => 'متعلق به';

  @override
  String get fieldReferenceNumber => 'شماره مدرک';

  @override
  String get fieldExpiryDate => 'تاریخ انقضا';

  @override
  String get fieldCalendarSystem => 'نوع تقویم';

  @override
  String get fieldNoExpiry => 'بدون تاریخ انقضا';

  @override
  String get fieldPickExpiry => 'انتخاب تاریخ';

  @override
  String get fieldClearExpiry => 'پاک کردن';

  @override
  String get fieldTags => 'برچسب‌ها (با ویرگول جدا کنید)';

  @override
  String get fieldNotes => 'یادداشت';

  @override
  String get fieldPinDocument => 'نمایش در صفحه اول (سنجاق)';

  @override
  String get saveDocumentButton => 'ذخیره امن';

  @override
  String get savingDocumentStatus => 'در حال قفل‌گذاری و ذخیره…';

  @override
  String get detailReferenceCopied => 'شماره مدرک کپی شد';

  @override
  String detailExpiresInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days روز تا انقضا',
      one: 'فردا منقضی می‌شود',
      zero: 'امروز منقضی می‌شود',
    );
    return '$_temp0';
  }

  @override
  String detailExpiredDaysAgo(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days روز پیش منقضی شده',
      one: 'دیروز منقضی شد',
    );
    return '$_temp0';
  }

  @override
  String get detailAttachmentLabel => 'فایل پیوست';

  @override
  String get detailVerifyIntegrity => 'بررسی سلامت فایل';

  @override
  String detailIntegrityOk(int bytes) {
    return 'فایل سالم و دست‌نخورده است ($bytes بایت)';
  }

  @override
  String get detailDeleteDocument => 'حذف مدرک';

  @override
  String get detailDeleteConfirmTitle => 'مدرک حذف شود؟';

  @override
  String get detailDeleteConfirmBody =>
      'این مدرک و فایل پیوست آن برای همیشه پاک می‌شوند.';

  @override
  String get cancelAction => 'انصراف';

  @override
  String get deleteAction => 'حذف';

  @override
  String get settingsTitle => 'تنظیمات';

  @override
  String get settingsSectionPreferences => 'زبان، تقویم و ظاهر';

  @override
  String get settingsSectionSecurity => 'امنیت و قفل';

  @override
  String get settingsFlagSecure => 'ممنوعیت اسکرین‌شات';

  @override
  String get settingsFlagSecureDesc =>
      'جلوگیری از گرفتن اسکرین‌شات و نمایش محتوا در فهرست برنامه‌های باز.';

  @override
  String get settingsBiometricToggle => 'ورود سریع با اثر انگشت یا چهره';

  @override
  String get settingsBiometricUnavailable =>
      'اثر انگشت یا تشخیص چهره روی این دستگاه فعال نیست.';

  @override
  String get settingsLockNow => 'قفل کردن گاوصندوق';

  @override
  String get settingsSectionVaultInfo => 'اطلاعات امنیتی';

  @override
  String settingsCryptoSummary(int mKib, int tIters) {
    return 'استاندارد قفل: Argon2id ($mKib KiB, t=$tIters) + AES-256-GCM';
  }

  @override
  String get settingsOfflineSummary =>
      'بدون دسترسی به اینترنت • ذخیره امن روی دستگاه';

  @override
  String get categoryIdentity => 'مدارک هویتی';

  @override
  String get categoryHealth => 'پزشکی و سلامت';

  @override
  String get categoryFinance => 'مالی و بانکی';

  @override
  String get categoryHousing => 'خانه و املاک';

  @override
  String get categoryVehicles => 'خودرو';

  @override
  String get categoryWork => 'تحصیل و کار';

  @override
  String get categoryOther => 'سایر مدارک';

  @override
  String get ownerSelf => 'خودم';

  @override
  String get ownerFamily => 'خانواده';
}
