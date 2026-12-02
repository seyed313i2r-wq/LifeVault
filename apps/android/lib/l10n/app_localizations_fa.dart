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
  String get appTagline => 'گاوصندوق شخصی، محلی و امن اسناد شما';

  @override
  String get offlineBadge => '۱۰۰٪ آفلاین • رمزنگاری محلی';

  @override
  String get languageLabel => 'زبان برنامه';

  @override
  String get languagePersian => 'فارسی (Persian)';

  @override
  String get languageEnglish => 'English (US)';

  @override
  String get calendarLabel => 'گاه‌شمار ترجیحی';

  @override
  String get calendarJalali => 'هجری شمسی (جلالی)';

  @override
  String get calendarGregorian => 'میلادی';

  @override
  String get themeLabel => 'ظاهر برنامه';

  @override
  String get themeSystem => 'پیروی از سیستم';

  @override
  String get themeLight => 'روشن';

  @override
  String get themeDark => 'تیره';

  @override
  String get onboardingTitle => 'مالکیت کامل اسناد مهم خود را در دست بگیرید';

  @override
  String get onboardingSubtitle =>
      'رمزنگاری‌شده روی دستگاه شما؛ بدون سرور ابری، بدون ردیابی و با پشتیبانی کامل فارسی و انگلیسی.';

  @override
  String get onboardingFeatureCryptoTitle => 'رمزنگاری قدرتمند محلی';

  @override
  String get onboardingFeatureCryptoDesc =>
      'محافظت از تمام اسناد و یادداشت‌ها در حالت ذخیره با AES-256-GCM و Argon2id.';

  @override
  String get onboardingFeatureBilingualTitle => 'سازگار با هر دو تقویم';

  @override
  String get onboardingFeatureBilingualDesc =>
      'پایش هم‌زمان تاریخ انقضای شمسی و میلادی بدون پیچیدگی.';

  @override
  String get onboardingFeatureOfflineTitle => 'همیشه در دسترس و آفلاین';

  @override
  String get onboardingFeatureOfflineDesc =>
      'دسترسی فوری در فرودگاه، درمانگاه یا ادارات، حتی بدون اینترنت.';

  @override
  String get onboardingGetStarted => 'ساخت گاوصندوق محلی';

  @override
  String get createVaultTitle => 'ساخت گاوصندوق';

  @override
  String get createVaultSubtitle =>
      'یک عبارت عبور قوی انتخاب کنید. LifeVault هیچ سروری ندارد و نمی‌تواند رمز فراموش‌شده را بازیابی کند.';

  @override
  String get passphraseLabel => 'عبارت عبور اصلی';

  @override
  String get passphraseConfirmLabel => 'تکرار عبارت عبور';

  @override
  String get passphraseHint => 'حداقل ۸ نویسه (ترکیب واژه و عدد)';

  @override
  String get passphraseTooShort => 'حداقل ۸ نویسه وارد کنید.';

  @override
  String get passphraseMismatch => 'عبارت‌های عبور یکسان نیستند.';

  @override
  String get zeroRecoveryAck =>
      'می‌پذیرم که بازیابی ابری رمز وجود ندارد و مسئولیت نگهداری نسخه پشتیبان با من است.';

  @override
  String get zeroRecoveryRequired =>
      'لطفاً برای ادامه، نبود بازیابی ابری را تأیید کنید.';

  @override
  String get createVaultButton => 'راه‌اندازی گاوصندوق رمزنگاری‌شده';

  @override
  String get creatingVaultStatus =>
      'در حال مشتق‌سازی کلیدها و رمزنگاری گاوصندوق…';

  @override
  String get unlockTitle => 'گاوصندوق قفل است';

  @override
  String get unlockSubtitle =>
      'برای رمزگشایی گاوصندوق محلی خود، عبارت عبور اصلی را وارد کنید.';

  @override
  String get unlockButton => 'بازگشایی گاوصندوق';

  @override
  String get unlockBiometricButton => 'بازگشایی با اثر انگشت / چهره';

  @override
  String get unlockWrongPassphrase =>
      'عبارت عبور نادرست است. دوباره تلاش کنید.';

  @override
  String get biometricConvenienceNote =>
      'احراز بیومتریک صرفاً برای بازگشایی سریع است؛ عبارت عبور اصلی همچنان کلید بنیادین شماست.';

  @override
  String get navDashboard => 'پیشخوان';

  @override
  String get navLibrary => 'کتابخانه';

  @override
  String get navCategories => 'دسته‌ها';

  @override
  String get navSettings => 'تنظیمات';

  @override
  String get importDocumentAction => 'افزودن سند';

  @override
  String get dashboardGreeting => 'گاوصندوق شخصی';

  @override
  String dashboardProtectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count سند رمزنگاری‌شده',
      one: '۱ سند رمزنگاری‌شده',
      zero: 'هنوز سندی ثبت نشده است',
    );
    return '$_temp0';
  }

  @override
  String get dashboardExpiringSoon => 'نزدیک به انقضا';

  @override
  String get dashboardPinnedDocs => 'دسترسی سریع سنجاق‌شده';

  @override
  String get dashboardRecentDocs => 'آخرین اسناد ثبت‌شده';

  @override
  String get dashboardQuickImport => 'افزودن سند جدید';

  @override
  String get dashboardNoExpiring => 'هیچ سندی طی ۶۰ روز آینده منقضی نمی‌شود.';

  @override
  String get dashboardEmptyTitle => 'گاوصندوق شما آماده است';

  @override
  String get dashboardEmptySubtitle =>
      'گذرنامه، کارت ملی، بیمه‌نامه یا مدارک پزشکی خود را به‌صورت آفلاین و امن ذخیره کنید.';

  @override
  String get loadDemoSampleAction => 'افزودن اسناد نمونه دوزبانه';

  @override
  String get librarySearchHint => 'جست‌وجو در عنوان، کد، برچسب، یادداشت…';

  @override
  String get libraryFilterAll => 'همه';

  @override
  String get libraryFilterPinned => 'سنجاق‌شده';

  @override
  String get libraryFilterExpiring => 'در شرف انقضا';

  @override
  String get libraryFilterArchived => 'بایگانی';

  @override
  String get libraryEmptyResults => 'سندی با این مشخصات یافت نشد.';

  @override
  String get categoriesTitle => 'دسته‌بندی‌ها';

  @override
  String categoriesDocCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count سند',
      one: '۱ سند',
      zero: 'خالی',
    );
    return '$_temp0';
  }

  @override
  String get importSheetTitle => 'افزودن سند جدید';

  @override
  String get importPickFileButton => 'انتخاب فایل PDF یا تصویر';

  @override
  String get importNoFileSelected =>
      'هنوز فایلی انتخاب نشده (فقط فراداده یا پیوست فایل)';

  @override
  String importFileSelected(String fileName, String sizeLabel) {
    return '$fileName ($sizeLabel)';
  }

  @override
  String get fieldTitle => 'عنوان سند';

  @override
  String get fieldTitleRequired => 'لطفاً عنوان سند را وارد کنید.';

  @override
  String get fieldCategory => 'دسته‌بندی';

  @override
  String get fieldOwner => 'شخص / مالک';

  @override
  String get fieldReferenceNumber => 'شماره سند / مرجع';

  @override
  String get fieldExpiryDate => 'تاریخ انقضا';

  @override
  String get fieldCalendarSystem => 'تقویم تاریخ';

  @override
  String get fieldNoExpiry => 'بدون تاریخ انقضا';

  @override
  String get fieldPickExpiry => 'تنظیم تاریخ انقضا';

  @override
  String get fieldClearExpiry => 'پاک‌کردن';

  @override
  String get fieldTags => 'برچسب‌ها (با ویرگول جدا کنید)';

  @override
  String get fieldNotes => 'یادداشت';

  @override
  String get fieldPinDocument => 'سنجاق در پیشخوان';

  @override
  String get saveDocumentButton => 'رمزنگاری و ذخیره';

  @override
  String get savingDocumentStatus =>
      'در حال رمزنگاری پیوست و به‌روزرسانی نمایه…';

  @override
  String get detailReferenceCopied => 'شماره مرجع در حافظه کپی شد';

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
  String get detailAttachmentLabel => 'پیوست رمزنگاری‌شده';

  @override
  String get detailVerifyIntegrity => 'راستی‌آزمایی یکپارچگی فایل رمزنگاری‌شده';

  @override
  String detailIntegrityOk(int bytes) {
    return 'اصالت AES-256-GCM و SHA-256 تأیید شد ($bytes بایت)';
  }

  @override
  String get detailDeleteDocument => 'حذف سند';

  @override
  String get detailDeleteConfirmTitle => 'حذف دائمی سند؟';

  @override
  String get detailDeleteConfirmBody =>
      'فراداده‌ها و پیوست رمزنگاری‌شده این سند به‌طور کامل پاک خواهند شد.';

  @override
  String get cancelAction => 'انصراف';

  @override
  String get deleteAction => 'حذف';

  @override
  String get settingsTitle => 'تنظیمات';

  @override
  String get settingsSectionPreferences => 'زبان، تقویم و ظاهر';

  @override
  String get settingsSectionSecurity => 'امنیت و حریم خصوصی';

  @override
  String get settingsFlagSecure => 'جلوگیری از اسکرین‌شات و پیش‌نمایش برنامه';

  @override
  String get settingsFlagSecureDesc =>
      'فعال‌سازی FLAG_SECURE اندروید در تمام صفحات گاوصندوق.';

  @override
  String get settingsBiometricToggle => 'بازگشایی سریع با بیومتریک';

  @override
  String get settingsBiometricUnavailable =>
      'احراز هویت بیومتریک در این دستگاه در دسترس نیست.';

  @override
  String get settingsLockNow => 'قفل فوری گاوصندوق';

  @override
  String get settingsSectionVaultInfo => 'معماری و وضعیت گاوصندوق';

  @override
  String settingsCryptoSummary(int mKib, int tIters) {
    return 'پوشش امنیتی: Argon2id ($mKib KiB, t=$tIters) + HKDF-SHA-256 + AES-256-GCM';
  }

  @override
  String get settingsOfflineSummary =>
      'صفر مجوز شبکه • ذخیره‌سازی رمزنگاری‌شده محلی';

  @override
  String get categoryIdentity => 'هویتی و سجلی';

  @override
  String get categoryHealth => 'سلامت و درمان';

  @override
  String get categoryFinance => 'مالی و بانکی';

  @override
  String get categoryHousing => 'مسکن و املاک';

  @override
  String get categoryVehicles => 'خودرو';

  @override
  String get categoryWork => 'آموزش و کار';

  @override
  String get categoryOther => 'سایر اسناد';

  @override
  String get ownerSelf => 'خودم';

  @override
  String get ownerFamily => 'خانواده';
}
