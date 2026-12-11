import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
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
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'MIZAN'**
  String get appName;

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'Your money, in balance'**
  String get appTagline;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navTransactions.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get navTransactions;

  /// No description provided for @navBudgets.
  ///
  /// In en, this message translates to:
  /// **'Budgets'**
  String get navBudgets;

  /// No description provided for @navDebts.
  ///
  /// In en, this message translates to:
  /// **'Debts'**
  String get navDebts;

  /// No description provided for @navMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get navMore;

  /// No description provided for @quickAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get quickAdd;

  /// No description provided for @actionExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get actionExpense;

  /// No description provided for @actionIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get actionIncome;

  /// No description provided for @actionTransfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get actionTransfer;

  /// No description provided for @actionPayInstallment.
  ///
  /// In en, this message translates to:
  /// **'Pay installment'**
  String get actionPayInstallment;

  /// No description provided for @actionCollectDebt.
  ///
  /// In en, this message translates to:
  /// **'Collect debt'**
  String get actionCollectDebt;

  /// No description provided for @commonNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get commonNext;

  /// No description provided for @commonBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get commonBack;

  /// No description provided for @commonSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get commonSkip;

  /// No description provided for @commonDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get commonDone;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get commonRequired;

  /// No description provided for @commonInvalidAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid amount'**
  String get commonInvalidAmount;

  /// No description provided for @commonError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get commonError;

  /// No description provided for @comingSoonTitle.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoonTitle;

  /// No description provided for @comingSoonBody.
  ///
  /// In en, this message translates to:
  /// **'This part of MIZAN is being built and will arrive in an upcoming update.'**
  String get comingSoonBody;

  /// No description provided for @introTitle1.
  ///
  /// In en, this message translates to:
  /// **'All your money in one place'**
  String get introTitle1;

  /// No description provided for @introBody1.
  ///
  /// In en, this message translates to:
  /// **'Cash, bank accounts and wallets, with an accurate total.'**
  String get introBody1;

  /// No description provided for @introTitle2.
  ///
  /// In en, this message translates to:
  /// **'Plan with confidence'**
  String get introTitle2;

  /// No description provided for @introBody2.
  ///
  /// In en, this message translates to:
  /// **'Budgets, debts, bills and savings goals, with timely reminders.'**
  String get introBody2;

  /// No description provided for @introTitle3.
  ///
  /// In en, this message translates to:
  /// **'Private by design'**
  String get introTitle3;

  /// No description provided for @introBody3.
  ///
  /// In en, this message translates to:
  /// **'Your data stays encrypted on your device. Nothing is sent without your consent.'**
  String get introBody3;

  /// No description provided for @introStart.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get introStart;

  /// No description provided for @setupLanguageTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get setupLanguageTitle;

  /// No description provided for @languageArabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get languageArabic;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @setupCurrencyTitle.
  ///
  /// In en, this message translates to:
  /// **'Base currency'**
  String get setupCurrencyTitle;

  /// No description provided for @setupCurrencyBody.
  ///
  /// In en, this message translates to:
  /// **'Totals and reports are shown in this currency.'**
  String get setupCurrencyBody;

  /// No description provided for @setupAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Create your first account'**
  String get setupAccountTitle;

  /// No description provided for @setupAccountBody.
  ///
  /// In en, this message translates to:
  /// **'You can add more accounts later.'**
  String get setupAccountBody;

  /// No description provided for @accountName.
  ///
  /// In en, this message translates to:
  /// **'Account name'**
  String get accountName;

  /// No description provided for @accountNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. My wallet'**
  String get accountNameHint;

  /// No description provided for @accountType.
  ///
  /// In en, this message translates to:
  /// **'Account type'**
  String get accountType;

  /// No description provided for @accountCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get accountCurrency;

  /// No description provided for @openingBalance.
  ///
  /// In en, this message translates to:
  /// **'Opening balance'**
  String get openingBalance;

  /// No description provided for @accountTypeCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get accountTypeCash;

  /// No description provided for @accountTypeBank.
  ///
  /// In en, this message translates to:
  /// **'Bank account'**
  String get accountTypeBank;

  /// No description provided for @accountTypeVodafoneCash.
  ///
  /// In en, this message translates to:
  /// **'Vodafone Cash'**
  String get accountTypeVodafoneCash;

  /// No description provided for @accountTypeInstapay.
  ///
  /// In en, this message translates to:
  /// **'InstaPay'**
  String get accountTypeInstapay;

  /// No description provided for @accountTypeCard.
  ///
  /// In en, this message translates to:
  /// **'Bank card'**
  String get accountTypeCard;

  /// No description provided for @accountTypeOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get accountTypeOther;

  /// No description provided for @setupAppearanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get setupAppearanceTitle;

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

  /// No description provided for @setupLockTitle.
  ///
  /// In en, this message translates to:
  /// **'Protect MIZAN'**
  String get setupLockTitle;

  /// No description provided for @setupLockBody.
  ///
  /// In en, this message translates to:
  /// **'Choose a PIN to open the app. It is stored only as a secure hash.'**
  String get setupLockBody;

  /// No description provided for @pinLength4.
  ///
  /// In en, this message translates to:
  /// **'4 digits'**
  String get pinLength4;

  /// No description provided for @pinLength6.
  ///
  /// In en, this message translates to:
  /// **'6 digits'**
  String get pinLength6;

  /// No description provided for @pinEnter.
  ///
  /// In en, this message translates to:
  /// **'Enter PIN'**
  String get pinEnter;

  /// No description provided for @pinConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm PIN'**
  String get pinConfirm;

  /// No description provided for @pinMismatch.
  ///
  /// In en, this message translates to:
  /// **'PINs do not match. Try again.'**
  String get pinMismatch;

  /// No description provided for @pinWrong.
  ///
  /// In en, this message translates to:
  /// **'Wrong PIN'**
  String get pinWrong;

  /// No description provided for @pinLockedOut.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again in {seconds} s.'**
  String pinLockedOut(int seconds);

  /// No description provided for @useBiometrics.
  ///
  /// In en, this message translates to:
  /// **'Unlock with fingerprint or Face ID'**
  String get useBiometrics;

  /// No description provided for @biometricReason.
  ///
  /// In en, this message translates to:
  /// **'Unlock MIZAN'**
  String get biometricReason;

  /// No description provided for @setupLockSkip.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get setupLockSkip;

  /// No description provided for @setupFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get setupFinish;

  /// No description provided for @unlockTitle.
  ///
  /// In en, this message translates to:
  /// **'MIZAN is locked'**
  String get unlockTitle;

  /// No description provided for @dashboardTitle.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get dashboardTitle;

  /// No description provided for @dashboardCustomize.
  ///
  /// In en, this message translates to:
  /// **'Customize'**
  String get dashboardCustomize;

  /// No description provided for @dashboardRestoreDefaults.
  ///
  /// In en, this message translates to:
  /// **'Restore default layout'**
  String get dashboardRestoreDefaults;

  /// No description provided for @dashboardHideBalances.
  ///
  /// In en, this message translates to:
  /// **'Hide balances'**
  String get dashboardHideBalances;

  /// No description provided for @dashboardShowBalances.
  ///
  /// In en, this message translates to:
  /// **'Show balances'**
  String get dashboardShowBalances;

  /// No description provided for @dashboardEditHint.
  ///
  /// In en, this message translates to:
  /// **'Drag to reorder. Use the switch to show or hide a card.'**
  String get dashboardEditHint;

  /// No description provided for @cardTotalBalance.
  ///
  /// In en, this message translates to:
  /// **'Total balance'**
  String get cardTotalBalance;

  /// No description provided for @cardMonthlyIncome.
  ///
  /// In en, this message translates to:
  /// **'Income this month'**
  String get cardMonthlyIncome;

  /// No description provided for @cardMonthlyExpenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses this month'**
  String get cardMonthlyExpenses;

  /// No description provided for @cardBudgetRemaining.
  ///
  /// In en, this message translates to:
  /// **'Budget remaining'**
  String get cardBudgetRemaining;

  /// No description provided for @cardUpcomingDebts.
  ///
  /// In en, this message translates to:
  /// **'Upcoming debts & installments'**
  String get cardUpcomingDebts;

  /// No description provided for @cardDueBills.
  ///
  /// In en, this message translates to:
  /// **'Bills due'**
  String get cardDueBills;

  /// No description provided for @cardSavingsGoals.
  ///
  /// In en, this message translates to:
  /// **'Savings goals'**
  String get cardSavingsGoals;

  /// No description provided for @cardEmergencyFund.
  ///
  /// In en, this message translates to:
  /// **'Emergency fund'**
  String get cardEmergencyFund;

  /// No description provided for @cardCharts.
  ///
  /// In en, this message translates to:
  /// **'Charts'**
  String get cardCharts;

  /// No description provided for @cardHealthScore.
  ///
  /// In en, this message translates to:
  /// **'Financial health'**
  String get cardHealthScore;

  /// No description provided for @cardAlerts.
  ///
  /// In en, this message translates to:
  /// **'Alerts'**
  String get cardAlerts;

  /// No description provided for @cardAccountsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No accounts} =1{1 account} other{{count} accounts}}'**
  String cardAccountsCount(int count);

  /// No description provided for @cardEmptyTransactions.
  ///
  /// In en, this message translates to:
  /// **'Appears once you record transactions.'**
  String get cardEmptyTransactions;

  /// No description provided for @cardEmptyBudget.
  ///
  /// In en, this message translates to:
  /// **'Set a budget to track what\'s left.'**
  String get cardEmptyBudget;

  /// No description provided for @cardEmptyDebts.
  ///
  /// In en, this message translates to:
  /// **'No upcoming debts or installments.'**
  String get cardEmptyDebts;

  /// No description provided for @cardEmptyBills.
  ///
  /// In en, this message translates to:
  /// **'No bills due.'**
  String get cardEmptyBills;

  /// No description provided for @cardEmptyGoals.
  ///
  /// In en, this message translates to:
  /// **'No savings goals yet.'**
  String get cardEmptyGoals;

  /// No description provided for @cardEmptyEmergency.
  ///
  /// In en, this message translates to:
  /// **'No emergency fund target yet.'**
  String get cardEmptyEmergency;

  /// No description provided for @cardEmptyHealth.
  ///
  /// In en, this message translates to:
  /// **'Not enough data for a reliable score yet.'**
  String get cardEmptyHealth;

  /// No description provided for @cardEmptyAlerts.
  ///
  /// In en, this message translates to:
  /// **'You\'re all caught up.'**
  String get cardEmptyAlerts;

  /// No description provided for @moreAccounts.
  ///
  /// In en, this message translates to:
  /// **'Accounts & wallets'**
  String get moreAccounts;

  /// No description provided for @moreZakat.
  ///
  /// In en, this message translates to:
  /// **'Zakat'**
  String get moreZakat;

  /// No description provided for @moreReports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get moreReports;

  /// No description provided for @moreAiAdvisor.
  ///
  /// In en, this message translates to:
  /// **'AI advisor'**
  String get moreAiAdvisor;

  /// No description provided for @moreSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get moreSettings;

  /// No description provided for @moreHelp.
  ///
  /// In en, this message translates to:
  /// **'Help center'**
  String get moreHelp;

  /// No description provided for @moreBackup.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get moreBackup;

  /// No description provided for @moreDevices.
  ///
  /// In en, this message translates to:
  /// **'Devices'**
  String get moreDevices;

  /// No description provided for @moreAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get moreAbout;

  /// No description provided for @accountsArchived.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get accountsArchived;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @settingsBaseCurrency.
  ///
  /// In en, this message translates to:
  /// **'Base currency'**
  String get settingsBaseCurrency;

  /// No description provided for @settingsBaseCurrencyLocked.
  ///
  /// In en, this message translates to:
  /// **'Changing the base currency arrives with multi-currency support.'**
  String get settingsBaseCurrencyLocked;

  /// No description provided for @settingsSecurity.
  ///
  /// In en, this message translates to:
  /// **'App lock'**
  String get settingsSecurity;

  /// No description provided for @settingsLockOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get settingsLockOn;

  /// No description provided for @settingsLockOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get settingsLockOff;

  /// No description provided for @aboutVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String aboutVersion(String version);

  /// No description provided for @aboutDeveloper.
  ///
  /// In en, this message translates to:
  /// **'Developer'**
  String get aboutDeveloper;

  /// No description provided for @aboutPrivacy.
  ///
  /// In en, this message translates to:
  /// **'No ads. No tracking. Your financial data is never sold.'**
  String get aboutPrivacy;

  /// No description provided for @balanceHidden.
  ///
  /// In en, this message translates to:
  /// **'Hidden'**
  String get balanceHidden;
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
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
