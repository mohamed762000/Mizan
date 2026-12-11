import 'package:decimal/decimal.dart';
import 'package:mizan_core/mizan_core.dart';
import 'package:test/test.dart';

const egp = Currencies.egp;
const usd = Currencies.usd;
Money e(int minor) => Money(minor, egp);
Money u(int minor) => Money(minor, usd);
DraftLeg leg(String id, Money share, {Currency? cur, Money? inAccount}) =>
    DraftLeg(accountId: id, accountCurrency: cur ?? share.currency, share: share, accountAmount: inAccount);

LedgerError? errorOf(TransactionDraft d) {
  try {
    Ledger.post(d);
    return null;
  } on LedgerException catch (x) {
    return x.error;
  }
}

void main() {
  group('expense and income (PRD §29)', () {
    test('expense reduces the right account exactly once', () {
      final p = Ledger.post(TransactionDraft(
        kind: TxKind.expense,
        amount: e(15000),
        legs: [leg('cash', e(15000))],
        splits: [DraftSplit('food', e(15000))],
      ));
      expect(p.postings, hasLength(1));
      expect(p.postings.single.accountId, 'cash');
      expect(p.postings.single.delta, e(-15000));
    });

    test('income increases the right account exactly once', () {
      final p = Ledger.post(TransactionDraft(
        kind: TxKind.income,
        amount: e(500000),
        legs: [leg('bank', e(500000))],
        splits: [DraftSplit('salary', e(500000))],
      ));
      expect(p.postings.single.delta, e(500000));
    });

    test('zero and negative amounts are rejected', () {
      for (final m in [e(0), e(-100)]) {
        expect(
          errorOf(TransactionDraft(kind: TxKind.expense, amount: m, legs: [leg('a', m)], splits: [DraftSplit('c', m)])),
          LedgerError.nonPositiveAmount,
        );
      }
    });

    test('splitting across categories does not double the total', () {
      final p = Ledger.post(TransactionDraft(
        kind: TxKind.expense,
        amount: e(10000),
        legs: [leg('cash', e(10000))],
        splits: [DraftSplit('food', e(6000)), DraftSplit('home', e(4000))],
      ));
      expect(Money.sum(p.splits.map((s) => s.amount), egp), e(10000));
      expect(Money.sum(p.postings.map((x) => x.delta), egp), e(-10000));
    });

    test('splits must add up to the total', () {
      expect(
        errorOf(TransactionDraft(
          kind: TxKind.expense,
          amount: e(10000),
          legs: [leg('cash', e(10000))],
          splits: [DraftSplit('food', e(6000)), DraftSplit('home', e(3000))],
        )),
        LedgerError.splitMismatch,
      );
      expect(
        errorOf(TransactionDraft(kind: TxKind.expense, amount: e(100), legs: [leg('a', e(100))])),
        LedgerError.splitRequired,
      );
    });

    test('paying from several accounts deducts the right parts', () {
      final p = Ledger.post(TransactionDraft(
        kind: TxKind.expense,
        amount: e(30000),
        legs: [leg('cash', e(10000)), leg('card', e(20000))],
        splits: [DraftSplit('shop', e(30000))],
      ));
      expect({for (final x in p.postings) x.accountId: x.delta}, {'cash': e(-10000), 'card': e(-20000)});
    });

    test('account parts must add up to the total', () {
      expect(
        errorOf(TransactionDraft(
          kind: TxKind.expense,
          amount: e(30000),
          legs: [leg('cash', e(10000)), leg('card', e(10000))],
          splits: [DraftSplit('shop', e(30000))],
        )),
        LedgerError.allocationMismatch,
      );
    });
  });

  group('transfers', () {
    test('move money between accounts and are not income or expense', () {
      final p = Ledger.post(TransactionDraft(
        kind: TxKind.transfer,
        amount: e(5000),
        legs: [leg('bank', e(5000)), leg('cash', e(5000))],
      ));
      expect(p.postings.map((x) => x.delta), [e(-5000), e(5000)]);
      final totals = PeriodTotals.of([ReportEntry(kind: TxKind.transfer, baseAmount: p.baseAmount, date: DateTime(2026))], egp);
      expect(totals.income, e(0));
      expect(totals.expenses, e(0));
    });

    test('same account and categories are rejected', () {
      expect(
        errorOf(TransactionDraft(kind: TxKind.transfer, amount: e(1), legs: [leg('a', e(1)), leg('a', e(1))])),
        LedgerError.sameAccountTransfer,
      );
      expect(
        errorOf(TransactionDraft(
          kind: TxKind.transfer,
          amount: e(1),
          legs: [leg('a', e(1)), leg('b', e(1))],
          splits: [DraftSplit('c', e(1))],
        )),
        LedgerError.splitNotAllowed,
      );
    });

    test('cross-currency transfer uses the amount the user typed for each side', () {
      final p = Ledger.post(TransactionDraft(
        kind: TxKind.transfer,
        amount: u(10000),
        legs: [leg('usd', u(10000)), leg('egp', u(10000), cur: egp, inAccount: e(4850000))],
        baseCurrency: egp,
        baseRate: ExchangeRate(from: usd, to: egp, rate: Decimal.parse('48.5'), source: 'manual', asOf: DateTime(2026)),
      ));
      expect(p.postings[0].delta, u(-10000));
      expect(p.postings[1].delta, e(4850000));
    });
  });

  group('refunds', () {
    final original = [DraftSplit('food', e(6000)), DraftSplit('home', e(4000))];
    TransactionDraft refund(int amount, int already) => TransactionDraft(
          kind: TxKind.refund,
          amount: e(amount),
          legs: [leg('cash', e(amount))],
          refund: RefundContext(originalAmount: e(10000), alreadyRefunded: e(already), originalSplits: original),
        );

    test('partial refund adds money back and follows the original categories', () {
      final p = Ledger.post(refund(5000, 0));
      expect(p.postings.single.delta, e(5000));
      expect([for (final s in p.splits) s.amount], [e(3000), e(2000)]);
    });

    test('refunds can never exceed the original expense', () {
      expect(errorOf(refund(10001, 0)), LedgerError.refundExceedsOriginal);
      expect(errorOf(refund(4000, 7000)), LedgerError.refundExceedsOriginal);
      expect(errorOf(refund(3000, 7000)), isNull);
    });

    test('a refund needs its original expense', () {
      expect(
        errorOf(TransactionDraft(kind: TxKind.refund, amount: e(1), legs: [leg('a', e(1))])),
        LedgerError.refundWithoutOriginal,
      );
    });

    test('refunds reduce period expenses', () {
      final t = PeriodTotals.of([
        ReportEntry(kind: TxKind.expense, baseAmount: e(10000), date: DateTime(2026)),
        ReportEntry(kind: TxKind.refund, baseAmount: e(4000), date: DateTime(2026)),
        ReportEntry(kind: TxKind.income, baseAmount: e(20000), date: DateTime(2026)),
      ], egp);
      expect(t.expenses, e(6000));
      expect(t.net, e(14000));
    });
  });

  group('currencies (PRD §13)', () {
    test('foreign amount needs a rate and keeps the historical base value', () {
      final draft = TransactionDraft(
        kind: TxKind.expense,
        amount: u(1000),
        legs: [leg('usd', u(1000))],
        splits: [DraftSplit('travel', u(1000))],
        baseCurrency: egp,
      );
      expect(errorOf(draft), LedgerError.missingRate);

      final rate = ExchangeRate(from: usd, to: egp, rate: Decimal.parse('48.50'), source: 'manual', asOf: DateTime(2026));
      final p = Ledger.post(TransactionDraft(
        kind: draft.kind,
        amount: draft.amount,
        legs: draft.legs,
        splits: draft.splits,
        baseCurrency: egp,
        baseRate: rate,
      ));
      expect(p.amount, u(1000));
      expect(p.baseAmount, e(48500));
      expect(p.baseRate!.rate, Decimal.parse('48.50'));
    });

    test('paying in a foreign currency from a local account uses the charged amount', () {
      final p = Ledger.post(TransactionDraft(
        kind: TxKind.expense,
        amount: u(1000),
        legs: [leg('card', u(1000), cur: egp, inAccount: e(49900))],
        splits: [DraftSplit('online', u(1000))],
        baseCurrency: egp,
        baseRate: ExchangeRate(from: usd, to: egp, rate: Decimal.parse('48.5'), source: 'manual', asOf: DateTime(2026)),
      ));
      expect(p.postings.single.delta, e(-49900));
    });

    test('split base values always add up to the base total', () {
      final p = Ledger.post(TransactionDraft(
        kind: TxKind.expense,
        amount: u(1000),
        legs: [leg('usd', u(1000))],
        splits: [DraftSplit('a', u(333)), DraftSplit('b', u(333)), DraftSplit('c', u(334))],
        baseCurrency: egp,
        baseRate: ExchangeRate(from: usd, to: egp, rate: Decimal.parse('48.37'), source: 'manual', asOf: DateTime(2026)),
      ));
      expect(Money.sum(p.splits.map((s) => s.baseAmount), egp), p.baseAmount);
    });
  });

  group('adjustments and balances', () {
    test('adjustment can be positive or negative but not zero', () {
      expect(Ledger.post(TransactionDraft(kind: TxKind.adjustment, amount: e(-250), legs: [leg('cash', e(250))])).postings.single.delta, e(-250));
      expect(errorOf(TransactionDraft(kind: TxKind.adjustment, amount: e(0), legs: [leg('cash', e(0))])), LedgerError.zeroAdjustment);
    });

    test('balance is opening plus postings', () {
      expect(accountBalance(e(100000), [e(-15000), e(5000), e(-250)]), e(89750));
    });
  });

  group('financial period (PRD §10)', () {
    test('start day 25: the 24th belongs to the previous period', () {
      final p = FinancialPeriod.containing(DateTime(2026, 3, 24), 25);
      expect(p.start, DateTime(2026, 2, 25));
      expect(p.end, DateTime(2026, 3, 25));
      expect(FinancialPeriod.containing(DateTime(2026, 1, 3), 25).start, DateTime(2025, 12, 25));
    });

    test('start day 1 is the calendar month, across years', () {
      final p = FinancialPeriod.containing(DateTime(2026, 12, 31, 23, 59), 1);
      expect(p.start, DateTime(2026, 12, 1));
      expect(p.end, DateTime(2027, 1, 1));
      expect(p.next().start, DateTime(2027, 1, 1));
      expect(p.previous().start, DateTime(2026, 11, 1));
    });

    test('start day outside 1..28 is rejected', () {
      expect(() => FinancialPeriod.containing(DateTime(2026), 29), throwsArgumentError);
      expect(() => FinancialPeriod.containing(DateTime(2026), 0), throwsArgumentError);
    });
  });
}
