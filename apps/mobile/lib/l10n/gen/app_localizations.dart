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

  /// No description provided for @txTitle.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get txTitle;

  /// No description provided for @txSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search description or note'**
  String get txSearchHint;

  /// No description provided for @txEmpty.
  ///
  /// In en, this message translates to:
  /// **'No transactions yet. Tap + to add one.'**
  String get txEmpty;

  /// No description provided for @txNoResults.
  ///
  /// In en, this message translates to:
  /// **'No transactions match these filters.'**
  String get txNoResults;

  /// No description provided for @txAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get txAll;

  /// No description provided for @txKindExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get txKindExpense;

  /// No description provided for @txKindIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get txKindIncome;

  /// No description provided for @txKindTransfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get txKindTransfer;

  /// No description provided for @txKindRefund.
  ///
  /// In en, this message translates to:
  /// **'Refund'**
  String get txKindRefund;

  /// No description provided for @txKindAdjustment.
  ///
  /// In en, this message translates to:
  /// **'Balance adjustment'**
  String get txKindAdjustment;

  /// No description provided for @txTip.
  ///
  /// In en, this message translates to:
  /// **'Tip'**
  String get txTip;

  /// No description provided for @txNewExpense.
  ///
  /// In en, this message translates to:
  /// **'New expense'**
  String get txNewExpense;

  /// No description provided for @txNewIncome.
  ///
  /// In en, this message translates to:
  /// **'New income'**
  String get txNewIncome;

  /// No description provided for @txNewTransfer.
  ///
  /// In en, this message translates to:
  /// **'New transfer'**
  String get txNewTransfer;

  /// No description provided for @txEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit transaction'**
  String get txEdit;

  /// No description provided for @txDetails.
  ///
  /// In en, this message translates to:
  /// **'Transaction details'**
  String get txDetails;

  /// No description provided for @txAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get txAmount;

  /// No description provided for @txCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get txCurrency;

  /// No description provided for @txAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get txAccount;

  /// No description provided for @txFromAccount.
  ///
  /// In en, this message translates to:
  /// **'From account'**
  String get txFromAccount;

  /// No description provided for @txToAccount.
  ///
  /// In en, this message translates to:
  /// **'To account'**
  String get txToAccount;

  /// No description provided for @txCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get txCategory;

  /// No description provided for @txSplitCategories.
  ///
  /// In en, this message translates to:
  /// **'Split across categories'**
  String get txSplitCategories;

  /// No description provided for @txSplitAccounts.
  ///
  /// In en, this message translates to:
  /// **'Pay from several accounts'**
  String get txSplitAccounts;

  /// No description provided for @txAddLine.
  ///
  /// In en, this message translates to:
  /// **'Add line'**
  String get txAddLine;

  /// No description provided for @txRemaining.
  ///
  /// In en, this message translates to:
  /// **'Remaining to assign: {amount}'**
  String txRemaining(String amount);

  /// No description provided for @txDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get txDate;

  /// No description provided for @txTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get txTime;

  /// No description provided for @txDescription.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get txDescription;

  /// No description provided for @txNote.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get txNote;

  /// No description provided for @txNecessity.
  ///
  /// In en, this message translates to:
  /// **'How necessary?'**
  String get txNecessity;

  /// No description provided for @necessityEssential.
  ///
  /// In en, this message translates to:
  /// **'Essential'**
  String get necessityEssential;

  /// No description provided for @necessityImportant.
  ///
  /// In en, this message translates to:
  /// **'Important'**
  String get necessityImportant;

  /// No description provided for @necessityLuxury.
  ///
  /// In en, this message translates to:
  /// **'Luxury'**
  String get necessityLuxury;

  /// No description provided for @txTipAmount.
  ///
  /// In en, this message translates to:
  /// **'Tip (optional)'**
  String get txTipAmount;

  /// No description provided for @txRate.
  ///
  /// In en, this message translates to:
  /// **'Exchange rate: 1 {from} = ? {to}'**
  String txRate(String from, String to);

  /// No description provided for @txRateHint.
  ///
  /// In en, this message translates to:
  /// **'Saved with this transaction and never changed later.'**
  String get txRateHint;

  /// No description provided for @txAccountAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount charged to the account ({currency})'**
  String txAccountAmount(String currency);

  /// No description provided for @txReceivedAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount received ({currency})'**
  String txReceivedAmount(String currency);

  /// No description provided for @txSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get txSaved;

  /// No description provided for @txDelete.
  ///
  /// In en, this message translates to:
  /// **'Move to trash'**
  String get txDelete;

  /// No description provided for @txDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Move this transaction to the trash? You can restore it within 30 days.'**
  String get txDeleteConfirm;

  /// No description provided for @txDeleted.
  ///
  /// In en, this message translates to:
  /// **'Moved to trash'**
  String get txDeleted;

  /// No description provided for @txUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get txUndo;

  /// No description provided for @txRefund.
  ///
  /// In en, this message translates to:
  /// **'Record a refund'**
  String get txRefund;

  /// No description provided for @txRefundable.
  ///
  /// In en, this message translates to:
  /// **'Refundable: {amount}'**
  String txRefundable(String amount);

  /// No description provided for @txRefunds.
  ///
  /// In en, this message translates to:
  /// **'Refunds and tips'**
  String get txRefunds;

  /// No description provided for @txRateInfo.
  ///
  /// In en, this message translates to:
  /// **'Rate {rate} ({source}, {date})'**
  String txRateInfo(String rate, String source, String date);

  /// No description provided for @txInBase.
  ///
  /// In en, this message translates to:
  /// **'In base currency: {amount}'**
  String txInBase(String amount);

  /// No description provided for @txNoAccounts.
  ///
  /// In en, this message translates to:
  /// **'Add an account first.'**
  String get txNoAccounts;

  /// No description provided for @txLinkedHint.
  ///
  /// In en, this message translates to:
  /// **'Created by a bill or debt. Undo it from there.'**
  String get txLinkedHint;

  /// No description provided for @periodThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get periodThisMonth;

  /// No description provided for @periodLastMonth.
  ///
  /// In en, this message translates to:
  /// **'Last month'**
  String get periodLastMonth;

  /// No description provided for @periodAll.
  ///
  /// In en, this message translates to:
  /// **'All time'**
  String get periodAll;

  /// No description provided for @errNonPositiveAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount greater than zero.'**
  String get errNonPositiveAmount;

  /// No description provided for @errZeroAdjustment.
  ///
  /// In en, this message translates to:
  /// **'The adjustment cannot be zero.'**
  String get errZeroAdjustment;

  /// No description provided for @errNoAccount.
  ///
  /// In en, this message translates to:
  /// **'Choose an account.'**
  String get errNoAccount;

  /// No description provided for @errAllocationMismatch.
  ///
  /// In en, this message translates to:
  /// **'Account amounts must add up to the total.'**
  String get errAllocationMismatch;

  /// No description provided for @errSplitMismatch.
  ///
  /// In en, this message translates to:
  /// **'Category amounts must add up to the total.'**
  String get errSplitMismatch;

  /// No description provided for @errSplitRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose a category.'**
  String get errSplitRequired;

  /// No description provided for @errSameAccountTransfer.
  ///
  /// In en, this message translates to:
  /// **'Choose two different accounts.'**
  String get errSameAccountTransfer;

  /// No description provided for @errMissingRate.
  ///
  /// In en, this message translates to:
  /// **'Enter the exchange rate and the account amount.'**
  String get errMissingRate;

  /// No description provided for @errRefundExceeds.
  ///
  /// In en, this message translates to:
  /// **'Refunds cannot exceed the original expense.'**
  String get errRefundExceeds;

  /// No description provided for @errNegativePart.
  ///
  /// In en, this message translates to:
  /// **'Each part must be greater than zero.'**
  String get errNegativePart;

  /// No description provided for @errAccountArchived.
  ///
  /// In en, this message translates to:
  /// **'This account is archived.'**
  String get errAccountArchived;

  /// No description provided for @errPeriodClosed.
  ///
  /// In en, this message translates to:
  /// **'This date is in a closed period. Reopen it first.'**
  String get errPeriodClosed;

  /// No description provided for @errParentMissing.
  ///
  /// In en, this message translates to:
  /// **'The original expense is missing or in the trash.'**
  String get errParentMissing;

  /// No description provided for @errCategoryInUse.
  ///
  /// In en, this message translates to:
  /// **'This category is used. Archive it instead.'**
  String get errCategoryInUse;

  /// No description provided for @categoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categoriesTitle;

  /// No description provided for @categoryAdd.
  ///
  /// In en, this message translates to:
  /// **'Add category'**
  String get categoryAdd;

  /// No description provided for @categoryName.
  ///
  /// In en, this message translates to:
  /// **'Category name'**
  String get categoryName;

  /// No description provided for @categoryParent.
  ///
  /// In en, this message translates to:
  /// **'Parent category (optional)'**
  String get categoryParent;

  /// No description provided for @categoryNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get categoryNone;

  /// No description provided for @categoryRename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get categoryRename;

  /// No description provided for @categoryArchive.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get categoryArchive;

  /// No description provided for @categoryUnarchive.
  ///
  /// In en, this message translates to:
  /// **'Unarchive'**
  String get categoryUnarchive;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @commonEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get commonEdit;

  /// No description provided for @commonAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get commonAdd;

  /// No description provided for @commonConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get commonConfirm;

  /// No description provided for @commonArchived.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get commonArchived;

  /// No description provided for @commonShowArchived.
  ///
  /// In en, this message translates to:
  /// **'Show archived'**
  String get commonShowArchived;

  /// No description provided for @accountAdd.
  ///
  /// In en, this message translates to:
  /// **'Add account'**
  String get accountAdd;

  /// No description provided for @accountEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit account'**
  String get accountEdit;

  /// No description provided for @accountBalance.
  ///
  /// In en, this message translates to:
  /// **'Current balance'**
  String get accountBalance;

  /// No description provided for @accountArchive.
  ///
  /// In en, this message translates to:
  /// **'Archive account'**
  String get accountArchive;

  /// No description provided for @accountUnarchive.
  ///
  /// In en, this message translates to:
  /// **'Unarchive account'**
  String get accountUnarchive;

  /// No description provided for @accountArchiveHint.
  ///
  /// In en, this message translates to:
  /// **'Archived accounts keep their history and balance.'**
  String get accountArchiveHint;

  /// No description provided for @accountAdjust.
  ///
  /// In en, this message translates to:
  /// **'Adjust balance'**
  String get accountAdjust;

  /// No description provided for @accountAdjustHint.
  ///
  /// In en, this message translates to:
  /// **'Enter the real balance. The difference is saved as a logged adjustment.'**
  String get accountAdjustHint;

  /// No description provided for @accountActualBalance.
  ///
  /// In en, this message translates to:
  /// **'Actual balance'**
  String get accountActualBalance;

  /// No description provided for @accountTransactions.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get accountTransactions;

  /// No description provided for @trashTitle.
  ///
  /// In en, this message translates to:
  /// **'Trash'**
  String get trashTitle;

  /// No description provided for @trashEmpty.
  ///
  /// In en, this message translates to:
  /// **'The trash is empty.'**
  String get trashEmpty;

  /// No description provided for @trashHint.
  ///
  /// In en, this message translates to:
  /// **'Items are deleted for good after 30 days.'**
  String get trashHint;

  /// No description provided for @trashRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get trashRestore;

  /// No description provided for @trashPurge.
  ///
  /// In en, this message translates to:
  /// **'Delete for good'**
  String get trashPurge;

  /// No description provided for @trashPurgeConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete for good? This cannot be undone.'**
  String get trashPurgeConfirm;

  /// No description provided for @trashDaysLeft.
  ///
  /// In en, this message translates to:
  /// **'{days} days left'**
  String trashDaysLeft(int days);

  /// No description provided for @activityTitle.
  ///
  /// In en, this message translates to:
  /// **'Activity log'**
  String get activityTitle;

  /// No description provided for @activityEmpty.
  ///
  /// In en, this message translates to:
  /// **'No activity yet.'**
  String get activityEmpty;

  /// No description provided for @activityBefore.
  ///
  /// In en, this message translates to:
  /// **'Before'**
  String get activityBefore;

  /// No description provided for @activityAfter.
  ///
  /// In en, this message translates to:
  /// **'After'**
  String get activityAfter;

  /// No description provided for @ratesTitle.
  ///
  /// In en, this message translates to:
  /// **'Exchange rates'**
  String get ratesTitle;

  /// No description provided for @ratesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No rates yet. Add one manually.'**
  String get ratesEmpty;

  /// No description provided for @ratesAdd.
  ///
  /// In en, this message translates to:
  /// **'Add rate'**
  String get ratesAdd;

  /// No description provided for @ratesFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get ratesFrom;

  /// No description provided for @ratesTo.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get ratesTo;

  /// No description provided for @ratesValue.
  ///
  /// In en, this message translates to:
  /// **'Rate'**
  String get ratesValue;

  /// No description provided for @ratesManual.
  ///
  /// In en, this message translates to:
  /// **'Manual'**
  String get ratesManual;

  /// No description provided for @ratesHint.
  ///
  /// In en, this message translates to:
  /// **'Updating a rate never changes past transactions.'**
  String get ratesHint;

  /// No description provided for @moreCategories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get moreCategories;

  /// No description provided for @moreTrash.
  ///
  /// In en, this message translates to:
  /// **'Trash'**
  String get moreTrash;

  /// No description provided for @moreActivity.
  ///
  /// In en, this message translates to:
  /// **'Activity log'**
  String get moreActivity;

  /// No description provided for @moreRates.
  ///
  /// In en, this message translates to:
  /// **'Exchange rates'**
  String get moreRates;

  /// No description provided for @cardNet.
  ///
  /// In en, this message translates to:
  /// **'Net: {amount}'**
  String cardNet(String amount);

  /// No description provided for @cardOtherCurrencies.
  ///
  /// In en, this message translates to:
  /// **'Other currencies (no rate yet):'**
  String get cardOtherCurrencies;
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
