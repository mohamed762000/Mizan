// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'ميزان';

  @override
  String get appTagline => 'أموالك في ميزان';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navTransactions => 'العمليات';

  @override
  String get navBudgets => 'الميزانيات';

  @override
  String get navDebts => 'الديون';

  @override
  String get navMore => 'المزيد';

  @override
  String get quickAdd => 'إضافة';

  @override
  String get actionExpense => 'مصروف';

  @override
  String get actionIncome => 'دخل';

  @override
  String get actionTransfer => 'تحويل';

  @override
  String get actionPayInstallment => 'سداد قسط';

  @override
  String get actionCollectDebt => 'تحصيل دين';

  @override
  String get commonNext => 'التالي';

  @override
  String get commonBack => 'رجوع';

  @override
  String get commonSkip => 'تخطي';

  @override
  String get commonDone => 'تم';

  @override
  String get commonSave => 'حفظ';

  @override
  String get commonCancel => 'إلغاء';

  @override
  String get commonRequired => 'حقل مطلوب';

  @override
  String get commonInvalidAmount => 'أدخل مبلغاً صحيحاً';

  @override
  String get commonError => 'حدث خطأ. حاول مرة أخرى.';

  @override
  String get comingSoonTitle => 'قريباً';

  @override
  String get comingSoonBody =>
      'هذا الجزء من ميزان قيد البناء وسيصل في تحديث قادم.';

  @override
  String get introTitle1 => 'كل أموالك في مكان واحد';

  @override
  String get introBody1 => 'الكاش والحسابات البنكية والمحافظ، مع إجمالي دقيق.';

  @override
  String get introTitle2 => 'خطط بثقة';

  @override
  String get introBody2 =>
      'ميزانيات وديون وفواتير وأهداف ادخار، مع تنبيهات في وقتها.';

  @override
  String get introTitle3 => 'خصوصيتك أولاً';

  @override
  String get introBody3 =>
      'بياناتك مشفرة على جهازك، ولا يُرسل شيء دون موافقتك.';

  @override
  String get introStart => 'ابدأ';

  @override
  String get setupLanguageTitle => 'اختر اللغة';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageEnglish => 'English';

  @override
  String get setupCurrencyTitle => 'العملة الأساسية';

  @override
  String get setupCurrencyBody => 'تُعرض الإجماليات والتقارير بهذه العملة.';

  @override
  String get setupAccountTitle => 'أنشئ أول حساب';

  @override
  String get setupAccountBody => 'يمكنك إضافة حسابات أخرى لاحقاً.';

  @override
  String get accountName => 'اسم الحساب';

  @override
  String get accountNameHint => 'مثال: محفظتي';

  @override
  String get accountType => 'نوع الحساب';

  @override
  String get accountCurrency => 'العملة';

  @override
  String get openingBalance => 'الرصيد الافتتاحي';

  @override
  String get accountTypeCash => 'كاش';

  @override
  String get accountTypeBank => 'حساب بنكي';

  @override
  String get accountTypeVodafoneCash => 'فودافون كاش';

  @override
  String get accountTypeInstapay => 'إنستاباي';

  @override
  String get accountTypeCard => 'بطاقة بنكية';

  @override
  String get accountTypeOther => 'أخرى';

  @override
  String get setupAppearanceTitle => 'المظهر';

  @override
  String get themeSystem => 'حسب النظام';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeDark => 'داكن';

  @override
  String get setupLockTitle => 'احمِ ميزان';

  @override
  String get setupLockBody =>
      'اختر رمز PIN لفتح التطبيق. يُحفظ كبصمة مشفرة فقط.';

  @override
  String get pinLength4 => '4 أرقام';

  @override
  String get pinLength6 => '6 أرقام';

  @override
  String get pinEnter => 'أدخل رمز PIN';

  @override
  String get pinConfirm => 'أكد رمز PIN';

  @override
  String get pinMismatch => 'الرمزان غير متطابقين. حاول مرة أخرى.';

  @override
  String get pinWrong => 'رمز PIN غير صحيح';

  @override
  String pinLockedOut(int seconds) {
    return 'محاولات كثيرة. حاول بعد $seconds ثانية.';
  }

  @override
  String get useBiometrics => 'الفتح بالبصمة أو Face ID';

  @override
  String get biometricReason => 'افتح ميزان';

  @override
  String get setupLockSkip => 'ليس الآن';

  @override
  String get setupFinish => 'إنهاء';

  @override
  String get unlockTitle => 'ميزان مقفل';

  @override
  String get dashboardTitle => 'نظرة عامة';

  @override
  String get dashboardCustomize => 'تخصيص';

  @override
  String get dashboardRestoreDefaults => 'استعادة التصميم الافتراضي';

  @override
  String get dashboardHideBalances => 'إخفاء الأرصدة';

  @override
  String get dashboardShowBalances => 'إظهار الأرصدة';

  @override
  String get dashboardEditHint =>
      'اسحب لإعادة الترتيب، واستخدم المفتاح لإظهار البطاقة أو إخفائها.';

  @override
  String get cardTotalBalance => 'إجمالي الأرصدة';

  @override
  String get cardMonthlyIncome => 'دخل هذا الشهر';

  @override
  String get cardMonthlyExpenses => 'مصروفات هذا الشهر';

  @override
  String get cardBudgetRemaining => 'المتبقي من الميزانية';

  @override
  String get cardUpcomingDebts => 'الديون والأقساط القادمة';

  @override
  String get cardDueBills => 'الفواتير المستحقة';

  @override
  String get cardSavingsGoals => 'أهداف الادخار';

  @override
  String get cardEmergencyFund => 'صندوق الطوارئ';

  @override
  String get cardCharts => 'الرسوم البيانية';

  @override
  String get cardHealthScore => 'الصحة المالية';

  @override
  String get cardAlerts => 'التنبيهات';

  @override
  String cardAccountsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count حساب',
      many: '$count حساباً',
      few: '$count حسابات',
      two: 'حسابان',
      one: 'حساب واحد',
      zero: 'لا توجد حسابات',
    );
    return '$_temp0';
  }

  @override
  String get cardEmptyTransactions => 'تظهر بعد تسجيل العمليات.';

  @override
  String get cardEmptyBudget => 'حدد ميزانية لمتابعة المتبقي.';

  @override
  String get cardEmptyDebts => 'لا توجد ديون أو أقساط قادمة.';

  @override
  String get cardEmptyBills => 'لا توجد فواتير مستحقة.';

  @override
  String get cardEmptyGoals => 'لا توجد أهداف ادخار بعد.';

  @override
  String get cardEmptyEmergency => 'لم يُحدد هدف لصندوق الطوارئ بعد.';

  @override
  String get cardEmptyHealth => 'لا توجد بيانات كافية لدرجة موثوقة بعد.';

  @override
  String get cardEmptyAlerts => 'لا توجد تنبيهات.';

  @override
  String get moreAccounts => 'الحسابات والمحافظ';

  @override
  String get moreZakat => 'الزكاة';

  @override
  String get moreReports => 'التقارير';

  @override
  String get moreAiAdvisor => 'مستشار AI';

  @override
  String get moreSettings => 'الإعدادات';

  @override
  String get moreHelp => 'مركز المساعدة';

  @override
  String get moreBackup => 'النسخ الاحتياطي';

  @override
  String get moreDevices => 'إدارة الأجهزة';

  @override
  String get moreAbout => 'عن التطبيق';

  @override
  String get accountsArchived => 'مؤرشف';

  @override
  String get settingsLanguage => 'اللغة';

  @override
  String get settingsAppearance => 'المظهر';

  @override
  String get settingsBaseCurrency => 'العملة الأساسية';

  @override
  String get settingsBaseCurrencyLocked =>
      'تغيير العملة الأساسية يأتي مع دعم العملات المتعددة.';

  @override
  String get settingsSecurity => 'قفل التطبيق';

  @override
  String get settingsLockOn => 'مفعّل';

  @override
  String get settingsLockOff => 'غير مفعّل';

  @override
  String aboutVersion(String version) {
    return 'الإصدار $version';
  }

  @override
  String get aboutDeveloper => 'المطوّر';

  @override
  String get aboutPrivacy =>
      'بلا إعلانات ولا تتبع، ولا تُباع بياناتك المالية أبداً.';

  @override
  String get balanceHidden => 'مخفي';
}
