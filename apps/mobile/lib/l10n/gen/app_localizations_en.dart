// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'MIZAN';

  @override
  String get appTagline => 'Your money, in balance';

  @override
  String get navHome => 'Home';

  @override
  String get navTransactions => 'Transactions';

  @override
  String get navBudgets => 'Budgets';

  @override
  String get navDebts => 'Debts';

  @override
  String get navMore => 'More';

  @override
  String get quickAdd => 'Add';

  @override
  String get actionExpense => 'Expense';

  @override
  String get actionIncome => 'Income';

  @override
  String get actionTransfer => 'Transfer';

  @override
  String get actionPayInstallment => 'Pay installment';

  @override
  String get actionCollectDebt => 'Collect debt';

  @override
  String get commonNext => 'Next';

  @override
  String get commonBack => 'Back';

  @override
  String get commonSkip => 'Skip';

  @override
  String get commonDone => 'Done';

  @override
  String get commonSave => 'Save';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonRequired => 'Required';

  @override
  String get commonInvalidAmount => 'Enter a valid amount';

  @override
  String get commonError => 'Something went wrong. Please try again.';

  @override
  String get comingSoonTitle => 'Coming soon';

  @override
  String get comingSoonBody =>
      'This part of MIZAN is being built and will arrive in an upcoming update.';

  @override
  String get introTitle1 => 'All your money in one place';

  @override
  String get introBody1 =>
      'Cash, bank accounts and wallets, with an accurate total.';

  @override
  String get introTitle2 => 'Plan with confidence';

  @override
  String get introBody2 =>
      'Budgets, debts, bills and savings goals, with timely reminders.';

  @override
  String get introTitle3 => 'Private by design';

  @override
  String get introBody3 =>
      'Your data stays encrypted on your device. Nothing is sent without your consent.';

  @override
  String get introStart => 'Get started';

  @override
  String get setupLanguageTitle => 'Choose your language';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageEnglish => 'English';

  @override
  String get setupCurrencyTitle => 'Base currency';

  @override
  String get setupCurrencyBody =>
      'Totals and reports are shown in this currency.';

  @override
  String get setupAccountTitle => 'Create your first account';

  @override
  String get setupAccountBody => 'You can add more accounts later.';

  @override
  String get accountName => 'Account name';

  @override
  String get accountNameHint => 'e.g. My wallet';

  @override
  String get accountType => 'Account type';

  @override
  String get accountCurrency => 'Currency';

  @override
  String get openingBalance => 'Opening balance';

  @override
  String get accountTypeCash => 'Cash';

  @override
  String get accountTypeBank => 'Bank account';

  @override
  String get accountTypeVodafoneCash => 'Vodafone Cash';

  @override
  String get accountTypeInstapay => 'InstaPay';

  @override
  String get accountTypeCard => 'Bank card';

  @override
  String get accountTypeOther => 'Other';

  @override
  String get setupAppearanceTitle => 'Appearance';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get setupLockTitle => 'Protect MIZAN';

  @override
  String get setupLockBody =>
      'Choose a PIN to open the app. It is stored only as a secure hash.';

  @override
  String get pinLength4 => '4 digits';

  @override
  String get pinLength6 => '6 digits';

  @override
  String get pinEnter => 'Enter PIN';

  @override
  String get pinConfirm => 'Confirm PIN';

  @override
  String get pinMismatch => 'PINs do not match. Try again.';

  @override
  String get pinWrong => 'Wrong PIN';

  @override
  String pinLockedOut(int seconds) {
    return 'Too many attempts. Try again in $seconds s.';
  }

  @override
  String get useBiometrics => 'Unlock with fingerprint or Face ID';

  @override
  String get biometricReason => 'Unlock MIZAN';

  @override
  String get setupLockSkip => 'Not now';

  @override
  String get setupFinish => 'Finish';

  @override
  String get unlockTitle => 'MIZAN is locked';

  @override
  String get dashboardTitle => 'Overview';

  @override
  String get dashboardCustomize => 'Customize';

  @override
  String get dashboardRestoreDefaults => 'Restore default layout';

  @override
  String get dashboardHideBalances => 'Hide balances';

  @override
  String get dashboardShowBalances => 'Show balances';

  @override
  String get dashboardEditHint =>
      'Drag to reorder. Use the switch to show or hide a card.';

  @override
  String get cardTotalBalance => 'Total balance';

  @override
  String get cardMonthlyIncome => 'Income this month';

  @override
  String get cardMonthlyExpenses => 'Expenses this month';

  @override
  String get cardBudgetRemaining => 'Budget remaining';

  @override
  String get cardUpcomingDebts => 'Upcoming debts & installments';

  @override
  String get cardDueBills => 'Bills due';

  @override
  String get cardSavingsGoals => 'Savings goals';

  @override
  String get cardEmergencyFund => 'Emergency fund';

  @override
  String get cardCharts => 'Charts';

  @override
  String get cardHealthScore => 'Financial health';

  @override
  String get cardAlerts => 'Alerts';

  @override
  String cardAccountsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count accounts',
      one: '1 account',
      zero: 'No accounts',
    );
    return '$_temp0';
  }

  @override
  String get cardEmptyTransactions => 'Appears once you record transactions.';

  @override
  String get cardEmptyBudget => 'Set a budget to track what\'s left.';

  @override
  String get cardEmptyDebts => 'No upcoming debts or installments.';

  @override
  String get cardEmptyBills => 'No bills due.';

  @override
  String get cardEmptyGoals => 'No savings goals yet.';

  @override
  String get cardEmptyEmergency => 'No emergency fund target yet.';

  @override
  String get cardEmptyHealth => 'Not enough data for a reliable score yet.';

  @override
  String get cardEmptyAlerts => 'You\'re all caught up.';

  @override
  String get moreAccounts => 'Accounts & wallets';

  @override
  String get moreZakat => 'Zakat';

  @override
  String get moreReports => 'Reports';

  @override
  String get moreAiAdvisor => 'AI advisor';

  @override
  String get moreSettings => 'Settings';

  @override
  String get moreHelp => 'Help center';

  @override
  String get moreBackup => 'Backup';

  @override
  String get moreDevices => 'Devices';

  @override
  String get moreAbout => 'About';

  @override
  String get accountsArchived => 'Archived';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsBaseCurrency => 'Base currency';

  @override
  String get settingsBaseCurrencyLocked =>
      'Changing the base currency arrives with multi-currency support.';

  @override
  String get settingsSecurity => 'App lock';

  @override
  String get settingsLockOn => 'On';

  @override
  String get settingsLockOff => 'Off';

  @override
  String aboutVersion(String version) {
    return 'Version $version';
  }

  @override
  String get aboutDeveloper => 'Developer';

  @override
  String get aboutPrivacy =>
      'No ads. No tracking. Your financial data is never sold.';

  @override
  String get balanceHidden => 'Hidden';
}
