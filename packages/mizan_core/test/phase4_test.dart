import 'package:mizan_core/mizan_core.dart';
import 'package:test/test.dart';

const egp = Currencies.egp;
Money m(int minor) => Money(minor, egp);

ReportLine line(TxKind kind, int minor, DateTime date, {String? cat, String? payee}) =>
    ReportLine(txId: '$kind$minor$date', kind: kind, date: date, base: m(minor), categoryId: cat, payee: payee);

void main() {
  group('reports (PRD §14)', () {
    final range = DateRange(DateTime(2026, 3, 1), DateTime(2026, 4, 1));
    final lines = [
      line(TxKind.income, 1000000, DateTime(2026, 3, 1), cat: 'salary'),
      line(TxKind.expense, 30000, DateTime(2026, 3, 2), cat: 'food', payee: 'Cafe'),
      line(TxKind.expense, 50000, DateTime(2026, 3, 3), cat: 'bills', payee: 'Power'),
      line(TxKind.refund, 10000, DateTime(2026, 3, 4), cat: 'food', payee: 'Cafe'),
      line(TxKind.transfer, 99999, DateTime(2026, 3, 5)),
      line(TxKind.adjustment, 12345, DateTime(2026, 3, 5)),
      line(TxKind.expense, 77777, DateTime(2026, 4, 1), cat: 'food'),
    ];

    test('totals exclude transfers, adjustments and other periods; refunds reduce spending', () {
      final r = PeriodReport(range, lines, egp);
      expect(r.income, m(1000000));
      expect(r.expenses, m(70000));
      expect(r.net, m(930000));
      expect(r.savingsRate, 93);
    });

    test('top categories and payees are ranked with shares', () {
      final r = PeriodReport(range, lines, egp);
      expect(r.topCategories.map((x) => (x.key, x.amount.minor, x.share)), [('bills', 50000, 71), ('food', 20000, 28)]);
      expect(r.topPayees.first.key, 'Power');
    });

    test('buckets by day put every line in its day', () {
      final b = bucketize(DateRange(DateTime(2026, 3, 1), DateTime(2026, 3, 4)), lines, egp, monthly: false);
      expect(b.map((x) => x.expenses.minor), [0, 30000, 50000]);
      expect(b.first.income.minor, 1000000);
    });

    test('monthly buckets align to calendar months', () {
      final b = bucketize(DateRange(DateTime(2026, 1, 1), DateTime(2027, 1, 1)), lines, egp, monthly: true);
      expect(b, hasLength(12));
      expect(b[2].expenses, m(70000));
      expect(b[3].expenses, m(77777));
    });

    test('previous range of a month is the previous calendar month', () {
      expect(range.previous(), DateRange(DateTime(2026, 2, 1), DateTime(2026, 3, 1)));
      expect(DateRange(DateTime(2026, 3, 10), DateTime(2026, 3, 17)).previous(),
          DateRange(DateTime(2026, 3, 3), DateTime(2026, 3, 10)));
    });

    test('presets: week starts Saturday, month honours the start day', () {
      final w = DateRange.of(ReportRange.week, DateTime(2026, 3, 4)); // Wednesday
      expect(w.start, DateTime(2026, 2, 28));
      expect(w.days, 7);
      final mo = DateRange.of(ReportRange.month, DateTime(2026, 3, 4), monthStartDay: 25);
      expect(mo.start, DateTime(2026, 2, 25));
    });

    test('percent change and balance trend', () {
      expect(percentChange(m(100), m(150)), 50);
      expect(percentChange(m(0), m(150)), isNull);
      final t = balanceTrend(DateRange(DateTime(2026, 3, 1), DateTime(2026, 3, 4)), m(1000), {DateTime(2026, 3, 2): -300});
      expect(t.map((x) => x.$2.minor), [1000, 700, 700]);
    });
  });

  group('CSV', () {
    test('round trip with commas, quotes, new lines and Arabic', () {
      final rows = [
        ['التاريخ', 'الوصف', 'المبلغ'],
        ['2026-03-01', 'Cafe, "Nile"', '12.50'],
        ['2026-03-02', 'line\nbreak', '-3'],
      ];
      expect(Csv.decode(Csv.encode(rows)), rows);
    });

    test('formula cells are neutralised on export', () {
      final out = Csv.encode([
        ['=HYPERLINK("x")', '-12.5', '+1'],
      ]);
      expect(out, startsWith("\"'=HYPERLINK(\"\"x\"\")\",-12.5,'+1"));
    });

    test('detects semicolons and strips BOM', () {
      expect(Csv.decode('﻿a;b\n1;2\n'), [
        ['a', 'b'],
        ['1', '2'],
      ]);
    });
  });

  group('smart input (PRD §15)', () {
    final now = DateTime(2026, 3, 10, 14);

    test('Egyptian Arabic note with yesterday and account', () {
      final p = parseNaturalEntry('غدا ١٢٠ امبارح من الكاش', now: now, accounts: {'a1': 'الكاش', 'a2': 'البنك'});
      expect(p.kind, TxKind.expense);
      expect(p.amount, '120');
      expect(p.date, DateTime(2026, 3, 9));
      expect(p.categoryKey, 'food');
      expect(p.accountId, 'a1');
    });

    test('income words and thousands separators', () {
      final p = parseNaturalEntry('salary 15,000.50 EGP', now: now);
      expect(p.kind, TxKind.income);
      expect(p.amount, '15000.50');
      expect(p.currencyCode, 'EGP');
      expect(p.categoryKey, 'salary');
    });

    test('explicit date is not taken as the amount', () {
      final p = parseNaturalEntry('بنزين 5/3 350', now: now);
      expect(p.date, DateTime(2026, 3, 5));
      expect(p.amount, '350');
      expect(p.categoryKey, 'fuel');
    });

    test('bank SMS purchase becomes an expense suggestion', () {
      final r = parseBankSms('Your card **1234 was charged EGP 1,250.00 at CARREFOUR MAADI on 05/03/2026.', now: now);
      expect(r, isA<SmsSuggestion>());
      final s = r as SmsSuggestion;
      expect(s.entry.kind, TxKind.expense);
      expect(s.entry.amount, '1250.00');
      expect(s.entry.currencyCode, 'EGP');
      expect(s.cardLast4, '1234');
      expect(s.entry.date, DateTime(2026, 3, 5));
      expect(s.entry.description, 'CARREFOUR MAADI');
    });

    test('Arabic credit message becomes income', () {
      final r = parseBankSms('تم إيداع مبلغ ٥٠٠٠ جنيه في حسابكم', now: now) as SmsSuggestion;
      expect(r.entry.kind, TxKind.income);
      expect(r.entry.amount, '5000');
    });

    test('one-time codes and passwords are never parsed', () {
      expect(parseBankSms('Your OTP for purchase of EGP 500 is 123456', now: now), isA<SmsSensitive>());
      expect(parseBankSms('رمز التحقق الخاص بك 4821 لعملية شراء', now: now), isA<SmsSensitive>());
    });

    test('messages without direction are not recognized', () {
      expect(parseBankSms('Hello, your statement is ready', now: now), isA<SmsNotRecognized>());
    });
  });

  group('import and reconciliation (PRD §14)', () {
    final table = [
      ['Date', 'Description', 'Debit', 'Credit'],
      ['01/03/2026', 'Salary', '', '10,000.00'],
      ['02/03/2026', 'Cafe', '120.50', ''],
      ['bad', 'x', '1', ''],
      ['03/03/2026', 'Nothing', '', ''],
    ];

    test('guesses columns and reads debit/credit rows', () {
      final map = ColumnMap.guess(table.first);
      expect(map.date, 0);
      expect(map.description, 1);
      expect(map.debit, 2);
      expect(map.credit, 3);
      final s = readStatement(table, map, egp);
      expect(s.rows.map((r) => r.amount.minor), [1000000, -12050]);
      expect(s.errors.map((e) => e.reason), ['date', 'amount']);
    });

    test('amount formats: brackets, DR/CR, extra decimals, Excel dates', () {
      expect(parseStatementAmount('(1,200.00)', egp), m(-120000));
      expect(parseStatementAmount('50.00 DR', egp), m(-5000));
      expect(parseStatementAmount('٧٥٫٢٥', egp), m(7525));
      expect(parseStatementAmount('10.005', egp), m(1001));
      expect(parseStatementDate('46082'), DateTime(2026, 3, 1));
      expect(parseStatementDate('2026-02-30'), isNull);
    });

    test('dedupe key ignores case and spaces', () {
      final a = StatementRow(index: 1, date: DateTime(2026, 3, 1), amount: m(-100), description: 'Cafe  Nile');
      final b = StatementRow(index: 2, date: DateTime(2026, 3, 1), amount: m(-100), description: 'cafe nile');
      expect(a.dedupeKey, b.dedupeKey);
    });

    test('reconcile finds matches, missing, extra, duplicates and the difference', () {
      final statement = [
        StatementRow(index: 1, date: DateTime(2026, 3, 1), amount: m(-5000)),
        StatementRow(index: 2, date: DateTime(2026, 3, 5), amount: m(-2000)),
        StatementRow(index: 3, date: DateTime(2026, 3, 9), amount: m(100000)),
      ];
      final ledger = [
        LedgerLine(txId: 't1', date: DateTime(2026, 3, 2), delta: m(-5000)),
        LedgerLine(txId: 't2', date: DateTime(2026, 3, 9), delta: m(100000)),
        LedgerLine(txId: 't3', date: DateTime(2026, 3, 7), delta: m(-700)),
        LedgerLine(txId: 't4', date: DateTime(2026, 3, 7), delta: m(-700)),
      ];
      final r = reconcile(statement: statement, ledger: ledger, statementBalance: m(50000), appBalance: m(51400));
      expect(r.matched, {1: 't1', 3: 't2'});
      expect(r.missing.single.index, 2);
      expect(r.extra.map((l) => l.txId), ['t3', 't4']);
      expect(r.duplicates.single.map((l) => l.txId), ['t3', 't4']);
      expect(r.difference, m(-1400));
      expect(r.balanced, isFalse);
    });
  });

  group('receipt OCR text', () {
    final now = DateTime(2026, 5, 20);
    test('prefers the total line over subtotal and larger codes', () {
      const text = 'SHOP 01001234567\nItem A 40.00\nItem B 60.50\nSubtotal 100.50\nVAT 14.07\nTotal 114.57\n12/05/2026';
      final r = parseReceiptText(text, now: now)!;
      expect(r.amount, '114.57');
      expect(r.date, DateTime(2026, 5, 12));
    });
    test('Arabic total with Arabic digits', () {
      final r = parseReceiptText('الإجمالي ٢٥٠٫٠٠\nشكرا', now: now);
      expect(r, isNotNull);
    });
    test('falls back to the largest decimal amount', () {
      expect(parseReceiptText('Coffee 35.00\nCake 50.00', now: now)!.amount, '50.00');
    });
    test('nothing readable', () {
      expect(parseReceiptText('Thank you', now: now), isNull);
    });
  });
}
