import 'package:decimal/decimal.dart';
import 'package:mizan_core/mizan_core.dart';
import 'package:test/test.dart';

void main() {
  const egp = Currencies.egp;
  const usd = Currencies.usd;

  group('Money.parse', () {
    test('parses whole and fractional amounts into minor units', () {
      expect(Money.parse('12', egp).minor, 1200);
      expect(Money.parse('12.5', egp).minor, 1250);
      expect(Money.parse('0.01', egp).minor, 1);
      expect(Money.parse('1,250.75', egp).minor, 125075);
    });

    test('accepts Arabic-Indic digits and separators', () {
      expect(Money.parse('١٢٫٥٠', egp).minor, 1250);
      expect(Money.parse('١٬٠٠٠', egp).minor, 100000);
    });

    test('respects each currency minor digits', () {
      expect(Money.parse('1.234', Currencies.kwd).minor, 1234);
      expect(() => Money.parse('1.234', egp), throwsA(isA<InvalidAmountException>()));
    });

    test('rejects empty and non-numeric input', () {
      expect(() => Money.parse('', egp), throwsA(isA<InvalidAmountException>()));
      expect(() => Money.parse('abc', egp), throwsA(isA<InvalidAmountException>()));
    });

    test('0.1 + 0.2 is exactly 0.3 (no floating point drift)', () {
      final sum = Money.parse('0.1', egp) + Money.parse('0.2', egp);
      expect(sum, Money.parse('0.3', egp));
    });
  });

  group('Money arithmetic', () {
    test('adds, subtracts and negates', () {
      const a = Money(1000, egp);
      const b = Money(250, egp);
      expect(a + b, const Money(1250, egp));
      expect(a - b, const Money(750, egp));
      expect(-a, const Money(-1000, egp));
      expect((b - a).abs(), const Money(750, egp));
    });

    test('refuses to mix currencies', () {
      expect(() => const Money(1, egp) + const Money(1, usd), throwsA(isA<CurrencyMismatchError>()));
      expect(() => const Money(1, egp) < const Money(1, usd), throwsA(isA<CurrencyMismatchError>()));
    });

    test('sum of nothing is zero', () {
      expect(Money.sum(const [], egp), const Money.zero(egp));
    });

    test('formats with fixed minor digits', () {
      expect(const Money(1250, egp).toFixedString(), '12.50');
      expect(const Money(-5, egp).toFixedString(), '-0.05');
      expect(const Money(1000, Currencies.kwd).toFixedString(), '1.000');
    });
  });

  group('ExchangeRate', () {
    test('converts and rounds half away from zero', () {
      final rate = ExchangeRate(
        from: usd,
        to: egp,
        rate: Decimal.parse('48.555'),
        source: 'manual',
        asOf: DateTime.utc(2026, 1, 1),
      );
      // 1.00 USD * 48.555 = 48.555 -> 48.56
      expect(rate.convert(const Money(100, usd)), const Money(4856, egp));
    });

    test('rejects non-positive rates and wrong source currency', () {
      expect(
        () => ExchangeRate(from: usd, to: egp, rate: Decimal.zero, source: 'manual', asOf: DateTime.utc(2026)),
        throwsArgumentError,
      );
      final rate = ExchangeRate(from: usd, to: egp, rate: Decimal.one, source: 'manual', asOf: DateTime.utc(2026));
      expect(() => rate.convert(const Money(1, egp)), throwsA(isA<CurrencyMismatchError>()));
    });
  });
}
