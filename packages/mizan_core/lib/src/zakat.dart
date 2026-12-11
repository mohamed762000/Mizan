import 'money.dart';

/// Zakat on money for individuals, following the published fatwas of
/// Egypt's Dar al-Ifta (decision D13, chosen by the owner). Each rule below
/// names the fatwa it comes from; MIZAN adds no ruling of its own. Questions
/// these fatwas do not settle are shown to the person, not calculated.
///
/// Rules:
/// - Nisab = value of 85 grams of 21-karat gold (fatwa 21692 / no. 8426).
/// - Due rate = a quarter of a tenth, 2.5% (fatwa 18453).
/// - A full lunar (hijri) year must pass while at or above the nisab
///   (fatwas 18453, 15598).
/// - Debts the person owes to people are deducted; if what remains is below
///   the nisab, nothing is due (fatwa 15928, the Hanafi view it adopts).
/// - Gold kept for wearing is excluded; gold kept for saving or trade is
///   included (fatwas 22484, 20631).
/// - Salaries: no zakat on the salary itself, only on what is saved from it
///   (fatwa 15598) — saved money is simply part of cash and bank.
/// - Bank deposits and investment certificates: principal plus profits at
///   2.5% (fatwas 18453, 12354).
/// - Shares held for trading: market value at year end (fatwa 22181).
abstract final class DarAlIftaZakat {
  static const nisabGoldGrams = 85;
  static const nisabGoldKarat = 21;

  /// 2.5% expressed in basis points.
  static const rateBasisPoints = 250;

  static const sources = <String, String>{
    'nisab': 'https://www.dar-alifta.org/ar/fatwa/details/21692',
    'rate': 'https://www.dar-alifta.org/ar/fatwa/details/18453',
    'debts': 'https://www.dar-alifta.org/ar/fatwa/details/15928',
    'jewelry': 'https://www.dar-alifta.org/ar/fatwa/details/22484',
    'salary': 'https://www.dar-alifta.org/ar/fatwa/details/15598',
    'deposits': 'https://www.dar-alifta.org/ar/fatwa/details/12354',
    'shares': 'https://www.dar-alifta.org/ar/fatwa/details/22181',
  };
}

enum ZakatStatus {
  /// Assets after debts are below the nisab.
  belowNisab,

  /// At or above the nisab, but a full hijri year has not passed.
  yearNotComplete,

  /// Zakat is due.
  due,
}

class ZakatInput {
  const ZakatInput({
    required this.cashAndBank,
    required this.goldPricePerGram21,
    this.certificatesAndDeposits,
    this.savingsGold,
    this.tradingShares,
    this.debtsOwed,
    required this.yearCompleted,
  });

  /// Cash, bank and wallet balances, including money saved from salary.
  final Money cashAndBank;

  /// Principal plus profits.
  final Money? certificatesAndDeposits;

  /// Value of gold kept for saving or trade (not jewelry worn).
  final Money? savingsGold;

  /// Market value of shares held for trading.
  final Money? tradingShares;

  /// Debts the person owes to people.
  final Money? debtsOwed;

  /// Today's price of one gram of 21-karat gold, entered by the person.
  final Money goldPricePerGram21;

  /// The person confirms a full hijri year has passed at or above nisab.
  final bool yearCompleted;
}

class ZakatResult {
  const ZakatResult({
    required this.nisab,
    required this.assets,
    required this.base,
    required this.due,
    required this.status,
  });

  final Money nisab;

  /// All zakatable assets before debts.
  final Money assets;

  /// Assets minus debts (never below zero).
  final Money base;

  /// Amount due; zero unless [status] is [ZakatStatus.due].
  final Money due;
  final ZakatStatus status;
}

/// Calculates zakat on money. All amounts must share one currency.
ZakatResult calculateZakat(ZakatInput input) {
  final currency = input.cashAndBank.currency;
  Money check(Money? m) {
    if (m == null) return Money.zero(currency);
    if (m.currency != currency) {
      throw ArgumentError('All zakat amounts must be in ${currency.code}');
    }
    if (m.minor < 0) throw ArgumentError('Zakat amounts cannot be negative');
    return m;
  }

  final price = check(input.goldPricePerGram21);
  if (price.minor <= 0) throw ArgumentError('Gold price must be positive');

  final assets = check(input.cashAndBank) +
      check(input.certificatesAndDeposits) +
      check(input.savingsGold) +
      check(input.tradingShares);
  final debts = check(input.debtsOwed);
  final net = assets - debts;
  final base = net.minor < 0 ? Money.zero(currency) : net;
  final nisab = Money(price.minor * DarAlIftaZakat.nisabGoldGrams, currency);

  ZakatStatus status;
  if (base < nisab) {
    status = ZakatStatus.belowNisab;
  } else if (!input.yearCompleted) {
    status = ZakatStatus.yearNotComplete;
  } else {
    status = ZakatStatus.due;
  }

  // 2.5%, rounded up to the smallest unit so the amount is never short.
  final due = status == ZakatStatus.due
      ? Money(
          (base.minor * DarAlIftaZakat.rateBasisPoints + 9999) ~/ 10000,
          currency,
        )
      : Money.zero(currency);

  return ZakatResult(
    nisab: nisab,
    assets: assets,
    base: base,
    due: due,
    status: status,
  );
}
