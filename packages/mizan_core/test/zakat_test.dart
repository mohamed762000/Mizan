import 'package:mizan_core/mizan_core.dart';
import 'package:test/test.dart';

Money egp(String v) => Money.parse(v, Currencies.egp);

void main() {
  // Made-up gold price for tests only.
  final price = egp('4000');

  test('nisab is 85 grams of 21-karat gold', () {
    final r = calculateZakat(ZakatInput(
      cashAndBank: egp('0'),
      goldPricePerGram21: price,
      yearCompleted: true,
    ));
    expect(r.nisab, egp('340000'));
    expect(r.status, ZakatStatus.belowNisab);
    expect(r.due, egp('0'));
  });

  test('2.5% of all zakatable money once the year has passed', () {
    final r = calculateZakat(ZakatInput(
      cashAndBank: egp('300000'),
      certificatesAndDeposits: egp('100000'),
      savingsGold: egp('50000'),
      tradingShares: egp('50000'),
      goldPricePerGram21: price,
      yearCompleted: true,
    ));
    expect(r.assets, egp('500000'));
    expect(r.status, ZakatStatus.due);
    expect(r.due, egp('12500'));
  });

  test('exactly at the nisab is due', () {
    final r = calculateZakat(ZakatInput(
      cashAndBank: egp('340000'),
      goldPricePerGram21: price,
      yearCompleted: true,
    ));
    expect(r.status, ZakatStatus.due);
    expect(r.due, egp('8500'));
  });

  test('debts are deducted and can bring the total below nisab', () {
    final r = calculateZakat(ZakatInput(
      cashAndBank: egp('400000'),
      debtsOwed: egp('100000'),
      goldPricePerGram21: price,
      yearCompleted: true,
    ));
    expect(r.base, egp('300000'));
    expect(r.status, ZakatStatus.belowNisab);
    expect(r.due, egp('0'));
  });

  test('debts larger than assets give a zero base, never negative', () {
    final r = calculateZakat(ZakatInput(
      cashAndBank: egp('1000'),
      debtsOwed: egp('5000'),
      goldPricePerGram21: price,
      yearCompleted: true,
    ));
    expect(r.base, egp('0'));
  });

  test('nothing is due before a full hijri year', () {
    final r = calculateZakat(ZakatInput(
      cashAndBank: egp('500000'),
      goldPricePerGram21: price,
      yearCompleted: false,
    ));
    expect(r.status, ZakatStatus.yearNotComplete);
    expect(r.due, egp('0'));
  });

  test('due amount is rounded up to the smallest unit', () {
    final r = calculateZakat(ZakatInput(
      cashAndBank: egp('340000.01'),
      goldPricePerGram21: price,
      yearCompleted: true,
    ));
    // 2.5% of 34,000,001 piasters = 850,000.025 -> 850,001
    expect(r.due, egp('8500.01'));
  });

  test('rejects mixed currencies, negative amounts and a missing price', () {
    final usd = Currencies.all.firstWhere((c) => c.code == 'USD');
    expect(
      () => calculateZakat(ZakatInput(
        cashAndBank: egp('1'),
        savingsGold: Money.parse('1', usd),
        goldPricePerGram21: price,
        yearCompleted: true,
      )),
      throwsArgumentError,
    );
    expect(
      () => calculateZakat(ZakatInput(
        cashAndBank: egp('-1'),
        goldPricePerGram21: price,
        yearCompleted: true,
      )),
      throwsArgumentError,
    );
    expect(
      () => calculateZakat(ZakatInput(
        cashAndBank: egp('1'),
        goldPricePerGram21: egp('0'),
        yearCompleted: true,
      )),
      throwsArgumentError,
    );
  });
}
