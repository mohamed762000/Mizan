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

  @override
  String get txTitle => 'العمليات';

  @override
  String get txSearchHint => 'ابحث في الوصف أو الملاحظات';

  @override
  String get txEmpty => 'لا توجد عمليات بعد. اضغط + لإضافة عملية.';

  @override
  String get txNoResults => 'لا توجد عمليات تطابق التصفية.';

  @override
  String get txAll => 'الكل';

  @override
  String get txKindExpense => 'مصروف';

  @override
  String get txKindIncome => 'دخل';

  @override
  String get txKindTransfer => 'تحويل';

  @override
  String get txKindRefund => 'استرداد';

  @override
  String get txKindAdjustment => 'تعديل رصيد';

  @override
  String get txTip => 'إكرامية';

  @override
  String get txNewExpense => 'مصروف جديد';

  @override
  String get txNewIncome => 'دخل جديد';

  @override
  String get txNewTransfer => 'تحويل جديد';

  @override
  String get txEdit => 'تعديل العملية';

  @override
  String get txDetails => 'تفاصيل العملية';

  @override
  String get txAmount => 'المبلغ';

  @override
  String get txCurrency => 'العملة';

  @override
  String get txAccount => 'الحساب';

  @override
  String get txFromAccount => 'من حساب';

  @override
  String get txToAccount => 'إلى حساب';

  @override
  String get txCategory => 'التصنيف';

  @override
  String get txSplitCategories => 'تقسيم على عدة تصنيفات';

  @override
  String get txSplitAccounts => 'الدفع من عدة حسابات';

  @override
  String get txAddLine => 'إضافة بند';

  @override
  String txRemaining(String amount) {
    return 'المتبقي للتوزيع: $amount';
  }

  @override
  String get txDate => 'التاريخ';

  @override
  String get txTime => 'الوقت';

  @override
  String get txDescription => 'الوصف (اختياري)';

  @override
  String get txNote => 'ملاحظات';

  @override
  String get txNecessity => 'تقييم المصروف';

  @override
  String get necessityEssential => 'ضروري';

  @override
  String get necessityImportant => 'مهم';

  @override
  String get necessityLuxury => 'كمالي';

  @override
  String get txTipAmount => 'إكرامية (اختياري)';

  @override
  String txRate(String from, String to) {
    return 'سعر الصرف: 1 $from = ؟ $to';
  }

  @override
  String get txRateHint => 'يُحفظ مع العملية ولا يتغير لاحقاً.';

  @override
  String txAccountAmount(String currency) {
    return 'المبلغ المخصوم من الحساب ($currency)';
  }

  @override
  String txReceivedAmount(String currency) {
    return 'المبلغ المستلم ($currency)';
  }

  @override
  String get txSaved => 'تم الحفظ';

  @override
  String get txDelete => 'نقل إلى سلة المحذوفات';

  @override
  String get txDeleteConfirm =>
      'نقل العملية إلى سلة المحذوفات؟ يمكنك استرجاعها خلال 30 يوماً.';

  @override
  String get txDeleted => 'تم النقل إلى سلة المحذوفات';

  @override
  String get txUndo => 'تراجع';

  @override
  String get txRefund => 'تسجيل استرداد';

  @override
  String txRefundable(String amount) {
    return 'القابل للاسترداد: $amount';
  }

  @override
  String get txRefunds => 'الاستردادات والإكراميات';

  @override
  String txRateInfo(String rate, String source, String date) {
    return 'السعر $rate ($source، $date)';
  }

  @override
  String txInBase(String amount) {
    return 'بالعملة الأساسية: $amount';
  }

  @override
  String get txNoAccounts => 'أضف حساباً أولاً.';

  @override
  String get txLinkedHint => 'أنشأتها فاتورة أو دين. ألغها من هناك.';

  @override
  String get periodThisMonth => 'هذا الشهر';

  @override
  String get periodLastMonth => 'الشهر الماضي';

  @override
  String get periodAll => 'كل الفترات';

  @override
  String get errNonPositiveAmount => 'أدخل مبلغاً أكبر من صفر.';

  @override
  String get errZeroAdjustment => 'لا يمكن أن يكون التعديل صفراً.';

  @override
  String get errNoAccount => 'اختر حساباً.';

  @override
  String get errAllocationMismatch =>
      'يجب أن يساوي مجموع مبالغ الحسابات الإجمالي.';

  @override
  String get errSplitMismatch => 'يجب أن يساوي مجموع بنود التصنيفات الإجمالي.';

  @override
  String get errSplitRequired => 'اختر تصنيفاً.';

  @override
  String get errSameAccountTransfer => 'اختر حسابين مختلفين.';

  @override
  String get errMissingRate => 'أدخل سعر الصرف والمبلغ بعملة الحساب.';

  @override
  String get errRefundExceeds =>
      'لا يمكن أن تتجاوز الاستردادات قيمة المصروف الأصلي.';

  @override
  String get errNegativePart => 'يجب أن يكون كل جزء أكبر من صفر.';

  @override
  String get errAccountArchived => 'هذا الحساب مؤرشف.';

  @override
  String get errPeriodClosed => 'هذا التاريخ ضمن فترة مغلقة. أعد فتحها أولاً.';

  @override
  String get errParentMissing => 'المصروف الأصلي غير موجود أو في السلة.';

  @override
  String get errCategoryInUse =>
      'هذا التصنيف مستخدم. قم بأرشفته بدلاً من حذفه.';

  @override
  String get categoriesTitle => 'التصنيفات';

  @override
  String get categoryAdd => 'إضافة تصنيف';

  @override
  String get categoryName => 'اسم التصنيف';

  @override
  String get categoryParent => 'التصنيف الرئيسي (اختياري)';

  @override
  String get categoryNone => 'بدون';

  @override
  String get categoryRename => 'إعادة تسمية';

  @override
  String get categoryArchive => 'أرشفة';

  @override
  String get categoryUnarchive => 'إلغاء الأرشفة';

  @override
  String get commonDelete => 'حذف';

  @override
  String get commonEdit => 'تعديل';

  @override
  String get commonAdd => 'إضافة';

  @override
  String get commonConfirm => 'تأكيد';

  @override
  String get commonArchived => 'مؤرشف';

  @override
  String get commonShowArchived => 'عرض المؤرشف';

  @override
  String get accountAdd => 'إضافة حساب';

  @override
  String get accountEdit => 'تعديل الحساب';

  @override
  String get accountBalance => 'الرصيد الحالي';

  @override
  String get accountArchive => 'أرشفة الحساب';

  @override
  String get accountUnarchive => 'إلغاء أرشفة الحساب';

  @override
  String get accountArchiveHint => 'الحسابات المؤرشفة تحتفظ بسجلها ورصيدها.';

  @override
  String get accountAdjust => 'تعديل الرصيد';

  @override
  String get accountAdjustHint =>
      'أدخل الرصيد الفعلي. يُسجل الفرق كتعديل في سجل النشاط.';

  @override
  String get accountActualBalance => 'الرصيد الفعلي';

  @override
  String get accountTransactions => 'العمليات';

  @override
  String get trashTitle => 'سلة المحذوفات';

  @override
  String get trashEmpty => 'سلة المحذوفات فارغة.';

  @override
  String get trashHint => 'تُحذف العناصر نهائياً بعد 30 يوماً.';

  @override
  String get trashRestore => 'استرجاع';

  @override
  String get trashPurge => 'حذف نهائي';

  @override
  String get trashPurgeConfirm => 'حذف نهائي؟ لا يمكن التراجع عن ذلك.';

  @override
  String trashDaysLeft(int days) {
    return 'متبقي $days يوم';
  }

  @override
  String get activityTitle => 'سجل النشاط';

  @override
  String get activityEmpty => 'لا يوجد نشاط بعد.';

  @override
  String get activityBefore => 'قبل';

  @override
  String get activityAfter => 'بعد';

  @override
  String get ratesTitle => 'أسعار الصرف';

  @override
  String get ratesEmpty => 'لا توجد أسعار بعد. أضف سعراً يدوياً.';

  @override
  String get ratesAdd => 'إضافة سعر';

  @override
  String get ratesFrom => 'من';

  @override
  String get ratesTo => 'إلى';

  @override
  String get ratesValue => 'السعر';

  @override
  String get ratesManual => 'يدوي';

  @override
  String get ratesHint => 'تحديث السعر لا يغير العمليات السابقة.';

  @override
  String get moreCategories => 'التصنيفات';

  @override
  String get moreTrash => 'سلة المحذوفات';

  @override
  String get moreActivity => 'سجل النشاط';

  @override
  String get moreRates => 'أسعار الصرف';

  @override
  String cardNet(String amount) {
    return 'الصافي: $amount';
  }

  @override
  String get cardOtherCurrencies => 'عملات أخرى (بدون سعر صرف):';

  @override
  String get budgetsTitle => 'الميزانية والادخار';

  @override
  String get budgetMonthly => 'الميزانية الشهرية';

  @override
  String get budgetNone => 'لا توجد ميزانية شهرية بعد.';

  @override
  String get budgetSet => 'تحديد الميزانية';

  @override
  String budgetSpentOf(String spent, String limit) {
    return '$spent من $limit';
  }

  @override
  String budgetRemaining(String amount) {
    return 'المتبقي: $amount';
  }

  @override
  String budgetOver(String amount) {
    return 'تجاوز بمقدار $amount';
  }

  @override
  String get budgetCategories => 'ميزانيات التصنيفات';

  @override
  String get budgetAddCategory => 'إضافة ميزانية تصنيف';

  @override
  String get budgetAmount => 'قيمة الميزانية';

  @override
  String get budgetZeroRemoves => 'أدخل 0 لإزالتها.';

  @override
  String budgetAlert(String name, int percent) {
    return '$name: تم استخدام $percent% من الميزانية';
  }

  @override
  String get limitsTitle => 'حدود الإنفاق';

  @override
  String get limitDaily => 'الحد اليومي';

  @override
  String get limitWeekly => 'الحد الأسبوعي';

  @override
  String limitToday(String amount) {
    return 'إنفاق اليوم: $amount';
  }

  @override
  String limitThisWeek(String amount) {
    return 'إنفاق الأسبوع: $amount';
  }

  @override
  String limitAverage(String amount) {
    return 'متوسط الإنفاق اليومي هذا الشهر: $amount';
  }

  @override
  String get monthStartDay => 'يبدأ الشهر المالي يوم';

  @override
  String get monthStartHint => 'تغييره لا يغير السجلات السابقة.';

  @override
  String get planTitle => 'الخطة الشهرية';

  @override
  String get planExpectedIncome => 'الدخل المتوقع';

  @override
  String get planIncomeHint => 'محسوب من الدخل المتكرر، ويمكنك تعديله.';

  @override
  String get planBills => 'الفواتير';

  @override
  String get planInstallments => 'الأقساط والديون';

  @override
  String get planRecurring => 'المصروفات المتكررة';

  @override
  String get planGoals => 'أهداف الادخار';

  @override
  String get planAvailable => 'المتاح للإنفاق';

  @override
  String get goalsTitle => 'أهداف الادخار';

  @override
  String get goalsEmpty => 'لا توجد أهداف بعد.';

  @override
  String get goalAdd => 'إضافة هدف';

  @override
  String get goalName => 'اسم الهدف';

  @override
  String get goalTarget => 'المبلغ المستهدف';

  @override
  String get goalDeadline => 'الموعد المستهدف (اختياري)';

  @override
  String get goalNoDeadline => 'بدون موعد';

  @override
  String get goalDeposit => 'إيداع';

  @override
  String get goalWithdraw => 'سحب';

  @override
  String goalSaved(String saved, String target, int percent) {
    return '$saved من $target · $percent%';
  }

  @override
  String goalPerMonth(String amount) {
    return '$amount شهرياً للوصول في الموعد';
  }

  @override
  String goalPerWeek(String amount) {
    return '$amount أسبوعياً';
  }

  @override
  String get goalDone => 'تم تحقيق الهدف! 🎉';

  @override
  String get goalEarmarkHint =>
      'تبقى الأموال في حساباتك لكنها تُفصل عن المتاح للإنفاق.';

  @override
  String get goalArchive => 'أرشفة الهدف';

  @override
  String get emergencyTitle => 'صندوق الطوارئ';

  @override
  String get emergencySetup => 'إعداد صندوق الطوارئ';

  @override
  String get emergencyMonths => 'عدد أشهر المصروفات الأساسية';

  @override
  String emergencyAuto(String amount) {
    return 'الهدف التلقائي: $amount';
  }

  @override
  String get emergencyAutoHint =>
      'متوسط المصروفات الضرورية لآخر 3 أشهر × عدد الأشهر.';

  @override
  String get emergencyManual => 'تحديد الهدف يدوياً';

  @override
  String get emergencyWithdrawWarning => 'أنت تسحب من صندوق الطوارئ.';

  @override
  String get emergencyLow => 'صندوق الطوارئ أقل من 50% من هدفه.';

  @override
  String get canBuyTitle => 'أقدر أشتري؟';

  @override
  String get canBuyPrice => 'السعر';

  @override
  String get canBuyCheck => 'تحقق';

  @override
  String get canBuyYes => 'نعم، تقدر تشتريه.';

  @override
  String get canBuyCareful => 'تقدر، لكن بحذر.';

  @override
  String get canBuyNo => 'ليس الآن.';

  @override
  String canBuyAvailable(String amount) {
    return 'المتاح الآن (الأرصدة ناقص المدخرات): $amount';
  }

  @override
  String canBuyUpcoming(String amount) {
    return 'الالتزامات خلال 30 يوماً: $amount';
  }

  @override
  String canBuyAfter(String amount) {
    return 'المتبقي بعد الشراء والالتزامات: $amount';
  }

  @override
  String get reasonNotEnoughCash => 'السعر أكبر من المتاح للإنفاق.';

  @override
  String get reasonBreaksCommitments =>
      'لن تكفي الأموال للفواتير والأقساط القادمة.';

  @override
  String get reasonOverBudget => 'السعر أكبر من المتبقي من ميزانية الشهر.';

  @override
  String get reasonDelaysGoals => 'سيؤخر أهداف الادخار.';

  @override
  String get reasonAffordable => 'الأموال تكفي الشراء والالتزامات.';

  @override
  String get canBuyBaseOnly => 'تُحسب الحسابات بالعملة الأساسية فقط.';

  @override
  String get debtsTitle => 'الديون والأقساط';

  @override
  String get debtPayable => 'ديون عليّ';

  @override
  String get debtReceivable => 'ديون ليا';

  @override
  String get debtsEmpty => 'لا توجد ديون هنا.';

  @override
  String get debtAdd => 'إضافة دين';

  @override
  String get debtCounterparty => 'الشخص أو الجهة';

  @override
  String get debtTotal => 'إجمالي المبلغ';

  @override
  String get debtHasInstallments => 'السداد على أقساط';

  @override
  String get debtInstallmentAmount => 'قيمة القسط';

  @override
  String get debtInstallmentCount => 'عدد الأقساط';

  @override
  String get debtFirstDue => 'تاريخ أول قسط';

  @override
  String get debtFrequency => 'الدورية';

  @override
  String debtRemaining(String amount) {
    return 'المتبقي: $amount';
  }

  @override
  String debtPaid(String amount) {
    return 'المدفوع: $amount';
  }

  @override
  String get debtPay => 'سداد';

  @override
  String get debtCollect => 'تحصيل';

  @override
  String get debtClosed => 'تمت التسوية';

  @override
  String debtNext(String amount, String date) {
    return 'القادم: $amount في $date';
  }

  @override
  String get debtOverdue => 'متأخر';

  @override
  String get debtInstallments => 'الأقساط';

  @override
  String get debtPayments => 'سجل السداد';

  @override
  String get debtUndoPayment => 'إلغاء الدفعة';

  @override
  String get debtOverpay => 'المبلغ أكبر من المتبقي.';

  @override
  String get debtDelete => 'حذف الدين';

  @override
  String get billsTitle => 'الفواتير والاشتراكات';

  @override
  String get billsEmpty => 'لا توجد فواتير بعد.';

  @override
  String get billAdd => 'إضافة فاتورة';

  @override
  String get billName => 'اسم الجهة';

  @override
  String get billType => 'النوع';

  @override
  String get billNextDue => 'تاريخ الاستحقاق القادم';

  @override
  String get billPay => 'ادفع الآن';

  @override
  String get billPaid => 'مدفوعة';

  @override
  String get billDue => 'مستحقة';

  @override
  String get billCancelled => 'ملغاة';

  @override
  String get billCancel => 'إيقاف الفاتورة';

  @override
  String get billCancelHint => 'المصروفات المدفوعة لا تُحذف.';

  @override
  String get billUndo => 'إلغاء الدفع';

  @override
  String billMonthlyTotal(String month, String year) {
    return 'الاشتراكات: $month شهرياً · $year سنوياً';
  }

  @override
  String billPriceUp(String old, String now) {
    return 'زاد السعر من $old إلى $now';
  }

  @override
  String get billHistory => 'السجل';

  @override
  String get billAlreadyPaid => 'هذه الفاتورة مدفوعة بالفعل.';

  @override
  String get billTypeElectricity => 'الكهرباء';

  @override
  String get billTypeWater => 'المياه';

  @override
  String get billTypeGas => 'الغاز';

  @override
  String get billTypeInternet => 'الإنترنت';

  @override
  String get billTypeMobile => 'الموبايل';

  @override
  String get billTypeRent => 'الإيجار';

  @override
  String get billTypeDigital => 'اشتراك رقمي';

  @override
  String get billTypeAnnual => 'اشتراك سنوي';

  @override
  String get billTypeOther => 'أخرى';

  @override
  String get freqDaily => 'يومي';

  @override
  String get freqWeekly => 'أسبوعي';

  @override
  String get freqMonthly => 'شهري';

  @override
  String get freqQuarterly => 'كل 3 أشهر';

  @override
  String get freqSemiannual => 'كل 6 أشهر';

  @override
  String get freqYearly => 'سنوي';

  @override
  String get freqCustom => 'فترة مخصصة';

  @override
  String get freqOnce => 'مرة واحدة';

  @override
  String get freqEveryDays => 'كل كم يوم؟';

  @override
  String get recurringTitle => 'العمليات المتكررة';

  @override
  String get recurringEmpty => 'لا توجد عمليات متكررة بعد.';

  @override
  String get recurringAdd => 'إضافة عملية متكررة';

  @override
  String get recurringStart => 'تاريخ البداية';

  @override
  String get recurringEnd => 'تاريخ النهاية (اختياري)';

  @override
  String get recurringRemind => 'التنبيه قبل (أيام)';

  @override
  String recurringNext(String date) {
    return 'القادم: $date';
  }

  @override
  String get recurringPause => 'إيقاف مؤقت';

  @override
  String get recurringResume => 'استئناف';

  @override
  String get recurringPaused => 'متوقف مؤقتاً';

  @override
  String get recurringBillHint =>
      'للفواتير استخدم قسم الفواتير حتى لا يُحسب الدفع مرتين.';

  @override
  String recurringCreated(int count) {
    return 'تمت إضافة $count عمليات متكررة.';
  }

  @override
  String get periodCloseTitle => 'إغلاق الفترة المالية';

  @override
  String periodCloseCurrent(String period) {
    return 'إغلاق $period';
  }

  @override
  String get periodCloseHint =>
      'الإغلاق يحفظ ملخصاً نهائياً ويمنع التعديلات غير المقصودة. يمكنك إعادة فتحه.';

  @override
  String get periodReopen => 'إعادة فتح';

  @override
  String get periodReopenConfirm =>
      'إعادة فتح الفترة؟ سيُسمح بالتعديل مرة أخرى.';

  @override
  String get periodClosed => 'مغلقة';

  @override
  String get periodReopened => 'أُعيد فتحها';

  @override
  String periodSummary(String income, String expenses, String net) {
    return 'الدخل $income · المصروفات $expenses · الصافي $net';
  }

  @override
  String get notificationsTitle => 'الإشعارات';

  @override
  String get notificationsEmpty => 'لا يوجد ما يحتاج انتباهك.';

  @override
  String alertBillDue(String name, String date) {
    return 'فاتورة $name مستحقة في $date';
  }

  @override
  String alertBillOverdue(String name, String date) {
    return 'فاتورة $name متأخرة منذ $date';
  }

  @override
  String alertInstallmentDue(String name, String amount, String date) {
    return '$name: قسط $amount مستحق في $date';
  }

  @override
  String alertInstallmentOverdue(String name, String date) {
    return '$name: قسط متأخر منذ $date';
  }

  @override
  String alertRecurring(String name, String date) {
    return 'سيتم تسجيل $name في $date';
  }

  @override
  String alertGoalDone(String name) {
    return 'تم تحقيق الهدف: $name';
  }

  @override
  String get notifChannelName => 'التذكيرات';

  @override
  String get notifPermissionHint =>
      'اسمح بالإشعارات لتصلك التذكيرات قبل الفواتير والأقساط.';

  @override
  String get settingsNotifications => 'التذكيرات';

  @override
  String get settingsNotificationsOn => 'إشعارات التذكير';

  @override
  String get menuGoals => 'أهداف الادخار';

  @override
  String get menuEmergency => 'صندوق الطوارئ';

  @override
  String get menuCanBuy => 'أقدر أشتري؟';

  @override
  String get menuBills => 'الفواتير والاشتراكات';

  @override
  String get menuRecurring => 'العمليات المتكررة';

  @override
  String get menuPeriodClose => 'إغلاق الفترة';

  @override
  String get menuNotifications => 'الإشعارات';

  @override
  String get commonDate => 'التاريخ';

  @override
  String commonDays(int count) {
    return '$count يوم';
  }

  @override
  String cardGoalsSummary(int count, int percent) {
    return '$count أهداف · $percent% إجمالاً';
  }

  @override
  String get cardNoBillsDue => 'لا فواتير مستحقة خلال 7 أيام.';

  @override
  String get cardNoDebtsDue => 'لا أقساط مستحقة خلال 30 يوماً.';

  @override
  String notifInstallmentDue(String name, String date) {
    return '$name: قسط مستحق في $date';
  }

  @override
  String get reportsTitle => 'التقارير';

  @override
  String get rangeDay => 'يوم';

  @override
  String get rangeWeek => 'أسبوع';

  @override
  String get rangeMonth => 'شهر';

  @override
  String get rangeYear => 'سنة';

  @override
  String get rangeCustom => 'مخصص';

  @override
  String get reportIncome => 'الدخل';

  @override
  String get reportExpenses => 'المصروفات';

  @override
  String get reportNet => 'الصافي';

  @override
  String reportSavingsRate(int percent) {
    return 'نسبة الادخار: $percent%';
  }

  @override
  String reportVsPrevious(String change) {
    return '$change% مقارنة بالفترة السابقة';
  }

  @override
  String get reportNoPrevious => 'لا توجد بيانات للفترة السابقة';

  @override
  String get reportChart => 'الدخل والمصروفات';

  @override
  String get reportTopCategories => 'أعلى التصنيفات';

  @override
  String get reportTopPayees => 'أعلى المتاجر';

  @override
  String get reportIncomeSources => 'مصادر الدخل';

  @override
  String get reportBalanceTrend => 'تطور الرصيد';

  @override
  String get reportBalanceHint => 'الحسابات بالعملة الأساسية فقط.';

  @override
  String get reportCommitments => 'الالتزامات والديون';

  @override
  String reportOwe(String amount) {
    return 'عليّ: $amount';
  }

  @override
  String reportOwed(String amount) {
    return 'ليّ: $amount';
  }

  @override
  String reportUpcoming(String amount) {
    return 'مستحق خلال 30 يوماً: $amount';
  }

  @override
  String get reportEmpty => 'لا توجد عمليات في هذه الفترة.';

  @override
  String get reportFilters => 'منشئ التقارير';

  @override
  String get reportAccounts => 'الحسابات';

  @override
  String get reportCategories => 'التصنيفات';

  @override
  String get reportKinds => 'أنواع العمليات';

  @override
  String get reportAll => 'الكل';

  @override
  String get reportApply => 'تطبيق';

  @override
  String get reportClear => 'مسح الفلاتر';

  @override
  String get reportSaveTemplate => 'حفظ كقالب';

  @override
  String get reportTemplateName => 'اسم القالب';

  @override
  String get reportTemplates => 'القوالب المحفوظة';

  @override
  String get reportFiltered => 'الفلاتر مفعّلة';

  @override
  String get exportTitle => 'تصدير';

  @override
  String get exportPdf => 'PDF';

  @override
  String get exportExcel => 'Excel (XLSX)';

  @override
  String get exportCsv => 'CSV';

  @override
  String get exportHint => 'يُنشأ الملف على جهازك ويُشارك فقط حيث تختار.';

  @override
  String get exportColDate => 'التاريخ';

  @override
  String get exportColType => 'النوع';

  @override
  String get exportColCategory => 'التصنيف';

  @override
  String get exportColDescription => 'الوصف';

  @override
  String exportColAmount(String currency) {
    return 'المبلغ ($currency)';
  }

  @override
  String get exportFailed => 'تعذر إنشاء الملف.';

  @override
  String get searchTitle => 'البحث';

  @override
  String get searchHint => 'ابحث في كل شيء';

  @override
  String get searchRecent => 'عمليات البحث الأخيرة';

  @override
  String get searchClearHistory => 'مسح السجل';

  @override
  String get searchNoResults => 'لا توجد نتائج.';

  @override
  String get searchTransactions => 'العمليات';

  @override
  String get searchAccounts => 'الحسابات';

  @override
  String get searchPeople => 'الأشخاص';

  @override
  String get searchDebts => 'الديون';

  @override
  String get searchBills => 'الفواتير';

  @override
  String get searchCategories => 'التصنيفات';

  @override
  String get searchGoals => 'الأهداف';

  @override
  String get searchMinAmount => 'أقل مبلغ';

  @override
  String get searchMaxAmount => 'أعلى مبلغ';

  @override
  String get importTitle => 'استيراد العمليات';

  @override
  String get importPick => 'اختر ملفاً (XLSX أو CSV)';

  @override
  String get importXlsHint =>
      'ملفات xls القديمة: افتحها واحفظها بصيغة xlsx أو csv أولاً.';

  @override
  String get importBadFile => 'تعذرت قراءة هذا الملف.';

  @override
  String get importStepColumns => 'مطابقة الأعمدة';

  @override
  String get importColDate => 'عمود التاريخ';

  @override
  String get importColDescription => 'عمود الوصف';

  @override
  String get importColAmount => 'عمود المبلغ (موجب/سالب)';

  @override
  String get importColDebit => 'عمود المبالغ الخارجة';

  @override
  String get importColCredit => 'عمود المبالغ الداخلة';

  @override
  String get importColNone => 'لا يوجد';

  @override
  String get importDayFirst => 'التواريخ بصيغة يوم/شهر';

  @override
  String get importAccount => 'الاستيراد إلى حساب';

  @override
  String get importPreview => 'معاينة';

  @override
  String importRows(int count) {
    return '$count صفوف جاهزة';
  }

  @override
  String importErrors(int count) {
    return '$count صفوف تعذرت قراءتها';
  }

  @override
  String get importDuplicate => 'مسجلة من قبل';

  @override
  String get importSkipDuplicates => 'تخطي الصفوف المسجلة من قبل';

  @override
  String importConfirm(int count) {
    return 'استيراد $count عمليات';
  }

  @override
  String importDone(int count) {
    return 'تم استيراد $count عمليات.';
  }

  @override
  String get importNeedColumns => 'اختر عمودي التاريخ والمبلغ.';

  @override
  String get reconcileTitle => 'المطابقة مع كشف الحساب';

  @override
  String get reconcileBalance => 'الرصيد الختامي في الكشف';

  @override
  String get reconcileRun => 'مقارنة';

  @override
  String reconcileMatched(int count) {
    return '$count متطابقة';
  }

  @override
  String get reconcileMissing => 'في الكشف وغير مسجلة في ميزان';

  @override
  String get reconcileExtra => 'في ميزان وغير موجودة في الكشف';

  @override
  String get reconcileDuplicates => 'تكرار محتمل';

  @override
  String reconcileDifference(String amount) {
    return 'الفرق: $amount';
  }

  @override
  String get reconcileBalanced => 'الأرصدة متطابقة.';

  @override
  String get reconcileAddMissing => 'إضافة الناقص';

  @override
  String reconcileAdjust(String amount) {
    return 'تسجيل تسوية بمبلغ $amount';
  }

  @override
  String get reconcileAdjustNote => 'تسوية مطابقة';

  @override
  String get reconcileHistory => 'سجل المطابقة';

  @override
  String get reconcileSaved => 'تم حفظ المطابقة.';

  @override
  String get smartTitle => 'إدخال سريع';

  @override
  String get smartHint => 'مثال: غدا 120 امبارح من الكاش';

  @override
  String get smartContinue => 'مراجعة وحفظ';

  @override
  String get smartNothing => 'لم يتم العثور على مبلغ. أضف رقماً.';

  @override
  String get smartVoice => 'تحدث';

  @override
  String get smartListening => 'جارِ الاستماع…';

  @override
  String get smartVoiceUnavailable => 'الإدخال الصوتي غير متاح على هذا الجهاز.';

  @override
  String get smartVoiceHint => 'يتم التعرف على الصوت على جهازك عندما يدعم ذلك.';

  @override
  String get smartSms => 'لصق رسالة بنكية';

  @override
  String get smartSmsHint =>
      'انسخ رسالة البنك ثم الصقها هنا. ميزان لا يقرأ رسائلك أبداً.';

  @override
  String get smartPaste => 'لصق';

  @override
  String get smartSmsSensitive => 'تبدو هذه رسالة رمز أو كلمة سر، وتم تجاهلها.';

  @override
  String get smartSmsUnknown => 'لم يتم العثور على عملية في هذه الرسالة.';

  @override
  String get smartScan => 'مسح فاتورة';

  @override
  String get smartScanHint =>
      'تُقرأ على جهازك. لا تُحفظ الصورة ولا تُرفع. قد لا يُقرأ النص العربي، لكن المبالغ والتواريخ تُقرأ غالباً.';

  @override
  String get smartScanCamera => 'الكاميرا';

  @override
  String get smartScanGallery => 'المعرض';

  @override
  String get smartScanFailed => 'تعذرت قراءة الفاتورة على هذا الجهاز.';

  @override
  String smartScanResult(String amount) {
    return 'تم العثور على: $amount';
  }

  @override
  String get actionSmart => 'إدخال سريع';

  @override
  String get moreImport => 'استيراد';

  @override
  String get moreReconcile => 'المطابقة';

  @override
  String get moreSearch => 'البحث';

  @override
  String get advisorTitle => 'المستشار المالي';

  @override
  String get advisorLocalNote =>
      'كل ما في هذه الصفحة محسوب على جهازك من سجلاتك فقط.';

  @override
  String advisorNeedData(int months) {
    return 'أضف عمليات $months شهور كاملة على الأقل لعرض التوقعات ومؤشر الصحة المالية.';
  }

  @override
  String get healthTitle => 'مؤشر الصحة المالية';

  @override
  String healthOutOf(int score) {
    return '$score من 100';
  }

  @override
  String healthFactorSavings(int value) {
    return 'نسبة الادخار: $value%';
  }

  @override
  String healthFactorEmergency(String value) {
    return 'تغطية الطوارئ: $value شهر';
  }

  @override
  String healthFactorDebt(int value) {
    return 'أقساط الديون: $value% من الدخل';
  }

  @override
  String healthFactorBudget(int value) {
    return 'شهور داخل الميزانية: $value%';
  }

  @override
  String healthPoints(int points, int max) {
    return '$points من $max نقطة';
  }

  @override
  String get healthFormula => 'طريقة الحساب';

  @override
  String get healthFormulaText =>
      'نسبة الادخار (35 نقطة): كاملة عند 20% أو أكثر. تغطية الطوارئ (30): الأرصدة السائلة مقسومة على متوسط شهر من المصروفات الأساسية، كاملة عند 6 شهور. أقساط الديون (20): كاملة عند 10% من الدخل أو أقل، وصفر عند 50%. الميزانية (15): نسبة الشهور داخل الميزانية الشهرية، وتُحسب فقط عند وجود ميزانية. على أساس آخر الشهور الكاملة.';

  @override
  String get healthTipSavings =>
      'للتحسين: ضع ميزانية شهرية وحوّل مبلغاً ثابتاً لهدف ادخار يوم القبض.';

  @override
  String get healthTipEmergency =>
      'للتحسين: كوّن صندوق الطوارئ حتى يغطي 3 إلى 6 شهور من المصروفات الأساسية.';

  @override
  String get healthTipDebt =>
      'للتحسين: سدّد الدين الأعلى تكلفة أولاً وتجنب أقساطاً جديدة.';

  @override
  String get healthTipBudget =>
      'للتحسين: راجع التصنيفات التي تجاوزت الميزانية الشهر الماضي.';

  @override
  String healthVsLast(int score) {
    return 'الشهر السابق: $score';
  }

  @override
  String get forecastMonthEnd => 'المصروفات المتوقعة حتى نهاية الفترة';

  @override
  String forecastSoFar(String amount) {
    return 'المصروف حتى الآن: $amount';
  }

  @override
  String get forecastBasisHistory =>
      'تقدير: المصروف حتى الآن مضافاً إليه متوسط إنفاقك اليومي المعتاد في الشهور السابقة للأيام المتبقية.';

  @override
  String get forecastBasisPace =>
      'تقدير مبني على وتيرة هذه الفترة فقط، لذا دقته أقل.';

  @override
  String get forecastScenarios => 'توقع الرصيد (تقديرات وليست أرصدة مؤكدة)';

  @override
  String forecastMonths(int months) {
    return '$months شهر';
  }

  @override
  String get forecastOptimistic => 'متفائل';

  @override
  String get forecastMiddle => 'متوسط';

  @override
  String get forecastConservative => 'متحفظ';

  @override
  String forecastAssumptions(int count) {
    return 'الافتراضات: حسابات العملة الأساسية فقط؛ كل شهر قادم يدّخر مثل آخر $count شهور (المتوسط = الوسيط، والمتفائل والمتحفظ = الربع الأفضل والأسوأ). بدون فوائد أو تضخم أو ديون جديدة. عدم اليقين يزيد مع الوقت.';
  }

  @override
  String forecastMonthly(String amount) {
    return 'الصافي الشهري: $amount';
  }

  @override
  String get depletionTitle => 'حسابات قد ينفد رصيدها';

  @override
  String depletionDays(int days) {
    return 'حوالي $days يوماً بوتيرة آخر 90 يوماً';
  }

  @override
  String get depletionNone => 'لا يوجد حساب يتناقص بوتيرته الأخيرة.';

  @override
  String get reviewTitle => 'المراجعة الذكية';

  @override
  String get reviewDuplicate => 'ربما مسجلة مرتين';

  @override
  String get reviewUnusual => 'مبلغ كبير بشكل غير معتاد لتصنيفه';

  @override
  String reviewUncategorized(int count) {
    return '$count عمليات بدون تصنيف';
  }

  @override
  String get reviewNothing => 'لا يوجد ما يحتاج مراجعة.';

  @override
  String get reviewHint => 'اقتراحات فقط. لا يتغير شيء إلا إذا عدّلته بنفسك.';

  @override
  String get spikesTitle => 'إنفاق أعلى من المعتاد';

  @override
  String spikesLine(String category, String now, String avg) {
    return '$category: $now (المعتاد $avg)';
  }

  @override
  String get aiTitle => 'اسأل المساعد الذكي';

  @override
  String get aiOff =>
      'متوقف. فعّله لطرح الأسئلة. لا يُرسل شيء حتى توافق على كل سؤال.';

  @override
  String get aiEnable => 'استخدام المساعد الذكي';

  @override
  String get aiPrivacy =>
      'عند السؤال، بيتبعت سؤالك والأرقام الإجمالية اللي ظاهرة في المعاينة لخادم ميزان، وبعدين لـ Google Gemini (الخطة المجانية). جوجل ممكن تستخدم النص ده في تحسين منتجاتها، ومنه تدريب نماذجها، وممكن موظفين عندها يراجعوه. أسماء الحسابات وأرقام البطاقات والإيصالات والرسائل مش بتتبعت أبداً. ماتكتبش بيانات شخصية في سؤالك.';

  @override
  String get aiQuestionHint => 'مثال: ليه مصروفي زاد الشهر ده؟';

  @override
  String get aiPreview => 'معاينة ما سيُرسل';

  @override
  String get aiSend => 'إرسال';

  @override
  String get aiAnswerNote =>
      'إجابة الذكاء الاصطناعي. تشرح أرقامك ولا تغيّر شيئاً. راجع القرارات المهمة بنفسك.';

  @override
  String aiLeft(int count) {
    return 'متبقي $count أسئلة اليوم';
  }

  @override
  String get aiNotConfigured => 'المساعد الذكي غير مُعد على الخادم بعد.';

  @override
  String get aiOffline => 'لا يوجد اتصال. حاول لاحقاً.';

  @override
  String get aiDailyLimit => 'تم استهلاك حد اليوم وهو 20 سؤالاً.';

  @override
  String get aiBusy => 'المساعد مشغول. حاول بعد دقيقة.';

  @override
  String get aiRefused => 'لم يتمكن المساعد من الإجابة على هذا السؤال.';

  @override
  String get aiFailed => 'حدث خطأ. حاول مرة أخرى.';

  @override
  String get zakatTitle => 'الزكاة';

  @override
  String get zakatPending =>
      'الحساب حسب فتاوى دار الإفتاء المصرية المنشورة. ده تقدير مساعد مش فتوى، ولحالتك الخاصة اسأل دار الإفتاء (رقم 107 من داخل مصر، أو موقعها).';

  @override
  String get zakatAssetsTitle => 'أموالك المسجلة (للعلم فقط)';

  @override
  String get zakatAssetsHint =>
      'هذا مجموع أرصدة حساباتك وليس مبلغ زكاة. اسأل عالماً مختصاً عما يجب عليك.';

  @override
  String get zakatRecordPaid => 'تسجيل زكاة مدفوعة';

  @override
  String get zakatPaidHistory => 'الزكاة المدفوعة';

  @override
  String get zakatNone => 'لا توجد مدفوعات زكاة مسجلة.';

  @override
  String get voiceCloudTitle => 'استخدام التعرف على الكلام عبر الإنترنت؟';

  @override
  String get voiceCloudBody =>
      'التعرف على الجهاز غير متاح هنا. خدمة الكلام في هاتفك (Google أو Apple) قد ترسل صوتك إلى خوادمها لتحويله إلى نص. ميزان لا يستلم الصوت ولا يحتفظ به.';

  @override
  String get voiceCloudAllow => 'سماح';

  @override
  String get lockAfter => 'اقفل التطبيق بعد';

  @override
  String get lockImmediately => 'فوراً';

  @override
  String lockSeconds(int seconds) {
    return '$seconds ثانية';
  }

  @override
  String lockMinutes(int minutes) {
    return '$minutes دقائق';
  }

  @override
  String get secureScreenTitle => 'منع لقطات الشاشة';

  @override
  String get secureScreenHint =>
      'أندرويد بيمنع لقطات الشاشة ويخفي ميزان في التطبيقات الأخيرة. آيفون مفيهوش منع للقطات الشاشة، فميزان بيغطي شاشته في مبدّل التطبيقات بدل كده.';

  @override
  String get lockSetupHint =>
      'لتفعيل قفل التطبيق، حدد رمز PIN من شاشات الإعداد.';

  @override
  String get settingsDataTitle => 'النسخ الاحتياطي والأجهزة';

  @override
  String get backupTitle => 'النسخة الاحتياطية المشفّرة';

  @override
  String get backupIntro =>
      'ملف النسخة فيه كل سجلاتك، ومشفّر بكلمة سر بتختارها. احفظ الملف في أي مكان (درايف، إيميل، كمبيوتر). من غير كلمة السر محدش يقدر يقراه.';

  @override
  String get backupPasswordWarning =>
      'ميزان مايقدرش يرجّع كلمة سر النسخة لو نسيتها. ومفتاح الاسترداد مابيفتحش النسخ.';

  @override
  String get backupCreate => 'إنشاء ملف نسخة';

  @override
  String get backupRestore => 'الاستعادة من ملف';

  @override
  String get backupPassword => 'كلمة سر النسخة';

  @override
  String get backupPasswordAgain => 'كرر كلمة السر';

  @override
  String backupPasswordShort(int min) {
    return 'استخدم $min حروف على الأقل.';
  }

  @override
  String get backupPasswordMismatch => 'كلمتا السر مش متطابقتين.';

  @override
  String get backupWorking => 'جاري التشفير…';

  @override
  String get backupReady => 'تم إنشاء النسخة. اختار مكان حفظها.';

  @override
  String get backupShareText => 'نسخة ميزان المشفّرة';

  @override
  String get backupRestoreWarning =>
      'الاستعادة بتستبدل كل السجلات اللي على الجهاز ده بسجلات الملف. ومينفعش التراجع عنها.';

  @override
  String get backupRestoreConfirm => 'استبدل بياناتي';

  @override
  String get backupRestored => 'تمت الاستعادة.';

  @override
  String get backupWrongPassword => 'كلمة السر غلط، أو الملف اتعدّل.';

  @override
  String get backupBadFile => 'ده مش ملف نسخة من ميزان.';

  @override
  String get backupNewer =>
      'النسخة دي معمولة بإصدار أحدث من ميزان. حدّث التطبيق الأول.';

  @override
  String backupLast(String date) {
    return 'آخر نسخة: $date';
  }

  @override
  String get backupNever => 'لسه مفيش نسخة.';

  @override
  String get backupRemind =>
      'اعمل ملف نسخة مرة في الأسبوع على الأقل واحفظه بعيد عن الموبايل ده. النسخ التلقائي اليومي اللي تحت بيفضل على الموبايل ده بس.';

  @override
  String get syncTitle => 'المزامنة والأجهزة';

  @override
  String get syncIntro =>
      'المزامنة بتخلي سجلاتك واحدة على الموبايل والتابلت. كل حاجة بتتشفّر على الجهاز قبل الرفع، والخادم بيخزّن بيانات مايقدرش يقراها.';

  @override
  String get syncOff => 'المزامنة مقفولة على الجهاز ده.';

  @override
  String get syncOn => 'المزامنة شغالة.';

  @override
  String get syncStart => 'شغّل المزامنة على الجهاز ده';

  @override
  String get syncJoin => 'انضم من جهاز تاني';

  @override
  String get syncRecover => 'استخدم مفتاح الاسترداد';

  @override
  String get syncNow => 'زامن دلوقتي';

  @override
  String syncLast(String date) {
    return 'آخر مزامنة: $date';
  }

  @override
  String syncDone(int sent, int received) {
    return 'تمت المزامنة: اتبعت $sent واستلمنا $received.';
  }

  @override
  String syncSkipped(int count) {
    return '$count تعديلات ماتقرتش واتجاهلت.';
  }

  @override
  String get syncRecoveryTitle => 'مفتاح الاسترداد بتاعك';

  @override
  String get syncRecoveryBody =>
      'اكتب المفتاح ده واحفظه في مكان آمن. هيظهر مرة واحدة بس. لو ضاعت كل أجهزتك وضاع المفتاح، بياناتك على السحابة مش هترجع، لأن مفيش باب خلفي.';

  @override
  String get syncRecoverySaved => 'كتبته';

  @override
  String get syncRecoveryCopy => 'نسخ';

  @override
  String get syncAddDevice => 'إضافة جهاز';

  @override
  String get syncAddScan =>
      'على الجهاز الجديد افتح الأجهزة، واختار \"انضم من جهاز تاني\"، وامسح الكود ده. صالح لمدة 5 دقايق.';

  @override
  String get syncWaiting => 'في انتظار الجهاز التاني…';

  @override
  String syncCheckCode(String code) {
    return 'رمز التحقق: $code';
  }

  @override
  String get syncCheckHint =>
      'اتأكد إن نفس الرمز ظاهر على الجهازين. لو مختلف، ألغِ.';

  @override
  String get syncApprove => 'الرمزين متطابقين، ضيف الجهاز';

  @override
  String get syncScan => 'امسح الكود';

  @override
  String get syncPasteCode => 'أو الصق الكود';

  @override
  String get syncJoinWaiting => 'أكّد على جهازك التاني إنه بيعرض الرمز ده.';

  @override
  String get syncJoined => 'الجهاز ده بقى جزء من الخزنة بتاعتك.';

  @override
  String get syncRecoveryHint => 'اكتب مفتاح الاسترداد زي ما كتبته بالظبط.';

  @override
  String get syncDevices => 'الأجهزة';

  @override
  String get syncThisDevice => 'الجهاز ده';

  @override
  String syncDeviceAdded(String date) {
    return 'اتضاف $date';
  }

  @override
  String get syncRemove => 'إزالة';

  @override
  String get syncRemoveConfirm =>
      'تشيل الجهاز ده؟ هيبطّل يستقبل التعديلات والخزنة هتتنقل لمفتاح جديد. البيانات اللي نزّلها قبل كده مينفعش تتمسح عن بُعد.';

  @override
  String get syncConflicts => 'محتاج اختيارك';

  @override
  String get syncConflictBody =>
      'العملية دي اتعدّلت على جهازين قبل ما يتزامنوا.';

  @override
  String syncConflictTheirs(String text) {
    return 'الجهاز التاني: $text';
  }

  @override
  String get syncKeepMine => 'احتفظ بنسخة الجهاز ده';

  @override
  String get syncTakeTheirs => 'استخدم نسخة الجهاز التاني';

  @override
  String get syncDelete => 'احذف بياناتي من السحابة';

  @override
  String get syncDeleteConfirm =>
      'تحذف بياناتك المشفّرة من الخادم وتوقف المزامنة على كل الأجهزة؟ السجلات اللي على الجهاز ده هتفضل موجودة.';

  @override
  String get syncDeleted => 'اتحذفت البيانات من السحابة.';

  @override
  String get syncErrNotConfigured => 'المزامنة مش متاحة في النسخة دي.';

  @override
  String get syncErrOffline =>
      'مفيش اتصال. بياناتك في أمان على الجهاز، جرّب تاني بعدين.';

  @override
  String get syncErrUnauthorized => 'الجهاز ده مبقاش جزء من الخزنة.';

  @override
  String get syncErrCode => 'الكود أو المفتاح مش صحيح، أو انتهت صلاحيته.';

  @override
  String get syncErrConflict => 'الجهاز ده تابع لخزنة بالفعل.';

  @override
  String get syncErrFailed => 'حصلت مشكلة. جرّب تاني.';

  @override
  String get cameraUnavailable => 'الكاميرا مش متاحة. الصق الكود بدل كده.';

  @override
  String get helpTitle => 'مركز المساعدة';

  @override
  String get helpQ1 => 'بياناتي متخزنة فين؟';

  @override
  String get helpA1 =>
      'على الجهاز ده، في قاعدة بيانات مشفّرة. ومفيش حاجة بتخرج منه إلا لو شغّلت المزامنة أو صدّرت ملف أو سألت المساعد الذكي، وكل واحدة فيهم بتعرّفك الأول.';

  @override
  String get helpQ2 => 'الأرصدة بتتحسب إزاي؟';

  @override
  String get helpA2 =>
      'الرصيد الافتتاحي زائد كل العمليات على الحساب. العمليات المحذوفة بتبطّل تتحسب، ولو استرجعتها بترجع تتحسب.';

  @override
  String get helpQ3 => 'نسيت رمز الـ PIN';

  @override
  String get helpA3 =>
      'علشان أمانك، ميزان مايقدرش يعيد تعيين الرمز. ثبّت التطبيق من جديد واسترجع آخر ملف نسخة، أو انضم للخزنة تاني بمفتاح الاسترداد.';

  @override
  String get helpQ4 => 'إيه الفرق بين كلمة سر النسخة ومفتاح الاسترداد؟';

  @override
  String get helpA4 =>
      'كلمة سر النسخة بتفتح ملفات النسخ بس. ومفتاح الاسترداد بيرجّع الوصول للمزامنة على جهاز جديد. احتفظ بالاتنين، لأن واحد مايغنيش عن التاني.';

  @override
  String get helpQ5 => 'ليه ميزان مابيقراش رسايل البنك؟';

  @override
  String get helpA5 =>
      'الموبايلات مابتسمحش للتطبيقات تقرا الرسايل بحرية. انسخ الرسالة واستخدم الإدخال السريع ← لصق رسالة البنك، وميزان هيملا البيانات وإنت تأكّد.';

  @override
  String get helpQ6 => 'المساعد الذكي بيشوف عملياتي؟';

  @override
  String get helpA6 =>
      'لأ. بيستلم بس إجماليات بتشوفها وتوافق عليها، من غير تفاصيل العمليات أو أرقام الحسابات. ومايقدرش يغيّر بياناتك.';

  @override
  String helpVersion(String version) {
    return 'الإصدار $version';
  }

  @override
  String get zakatCalcTitle => 'حاسبة الزكاة';

  @override
  String get zakatGoldPrice => 'سعر جرام الذهب عيار 21 النهاردة';

  @override
  String get zakatGoldPriceHint =>
      'ميزان مش بيجيب الأسعار من النت. اكتب سعر النهاردة من مصدر بتثق فيه.';

  @override
  String get zakatCash => 'الكاش والبنك والمحافظ';

  @override
  String get zakatCashHint =>
      'متعبّي من حساباتك. بيشمل اللي حوّشته من مرتبك، والمرتب نفسه مفيهوش زكاة.';

  @override
  String get zakatCertificates => 'الشهادات والودائع (الأصل + الأرباح)';

  @override
  String get zakatSavingsGold => 'ذهب للادخار أو التجارة (قيمته)';

  @override
  String get zakatSavingsGoldHint =>
      'ذهب الزينة اللي بيتلبس مفيهوش زكاة حسب دار الإفتاء.';

  @override
  String get zakatShares => 'أسهم بغرض التجارة (القيمة السوقية)';

  @override
  String get zakatSharesHint =>
      'الأسهم طويلة الأجل في شركات صناعية أو خدمية، زكاتها على أرباحها بس، والأرباح دي داخلة في حساباتك.';

  @override
  String get zakatDebts => 'ديون عليك لناس';

  @override
  String get zakatDebtsHint =>
      'متعبّية من ديونك المفتوحة. الديون بتتخصم قبل المقارنة بالنصاب.';

  @override
  String get zakatYear => 'عدّت سنة هجرية كاملة وفلوسي فوق النصاب';

  @override
  String get zakatNisab => 'النصاب (85 جرام ذهب عيار 21)';

  @override
  String get zakatTotal => 'إجمالي المال اللي عليه زكاة';

  @override
  String get zakatBase => 'بعد خصم الديون';

  @override
  String get zakatDue => 'الزكاة المستحقة (2.5%)';

  @override
  String get zakatBelowNisab =>
      'فلوسك بعد خصم الديون أقل من النصاب، فمفيش زكاة.';

  @override
  String get zakatYearNotComplete =>
      'إنت فوق النصاب. الزكاة بتجب لما تعدّي سنة هجرية كاملة.';

  @override
  String get zakatEnterPrice => 'اكتب سعر الذهب علشان نحسب.';

  @override
  String get zakatOtherCurrencies =>
      'الحسابات بعملات تانية مش داخلة. حوّلها وزوّدها بنفسك.';

  @override
  String get zakatAskCases =>
      'اسأل دار الإفتاء في: الفلوس اللي ليك عند الناس، والوديعة اللي بتعيش من عائدها (فيه رأي بإخراج 10% من الأرباح بدل كده)، والتجارة والعقارات، والزراعة.';

  @override
  String get zakatSources => 'المصادر (فتاوى دار الإفتاء)';

  @override
  String get zakatSrcNisab => 'النصاب: 85 جرام عيار 21';

  @override
  String get zakatSrcRate => 'النسبة 2.5% والحول والشهادات';

  @override
  String get zakatSrcDebts => 'خصم الديون';

  @override
  String get zakatSrcJewelry => 'ذهب الزينة';

  @override
  String get zakatSrcSalary => 'المرتب الشهري';

  @override
  String get zakatSrcDeposits => 'الودائع البنكية';

  @override
  String get zakatSrcShares => 'الأسهم';

  @override
  String get zakatPayDue => 'سجّل الزكاة دي كمدفوعة';

  @override
  String get fileWrongType =>
      'نوع الملف ده مش مدعوم. اختار الملف الصحيح وجرّب تاني.';

  @override
  String fileTooBig(int mb) {
    return 'الملف ده فاضي أو أكبر من $mb ميجابايت.';
  }

  @override
  String get autoBackupTitle => 'نسخ احتياطي تلقائي يومي';

  @override
  String get autoBackupSwitch => 'اعمل نسخة تلقائياً كل يوم';

  @override
  String get autoBackupIntro =>
      'مرة كل يوم، والتطبيق مفتوح، ميزان بيحفظ نسخة مشفّرة على الموبايل ده وبيحتفظ بآخر 7 نسخ. بتحميك من الغلطات على نفس الموبايل، لكن مينفعش تتفتح على موبايل تاني: للموبايل الجديد استخدم ملف نسخة أو المزامنة.';

  @override
  String get autoBackupNow => 'اعمل نسخة دلوقتي';

  @override
  String get autoBackupDone => 'النسخة اتحفظت على الموبايل.';

  @override
  String get autoBackupRestore => 'استعادة';
}
