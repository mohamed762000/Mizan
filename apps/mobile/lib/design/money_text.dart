import 'package:intl/intl.dart' show NumberFormat;
import 'package:material_ui/material_ui.dart';
import 'package:mizan_core/mizan_core.dart';

/// Formats [money] with Western digits in every locale (PRD §2).
String formatMoney(Money money, {required bool arabic}) {
  final formatter = NumberFormat.decimalPatternDigits(
    locale: 'en',
    decimalDigits: money.currency.minorDigits,
  );
  final number = formatter.format(money.toDecimal().toDouble().abs());
  // toDouble is display-only; stored values stay exact integers.
  final sign = money.isNegative ? '-' : '';
  final symbol = currencySymbol(money.currency, arabic: arabic);
  return arabic ? '$sign$number $symbol' : '$symbol $sign$number';
}

String currencySymbol(Currency currency, {required bool arabic}) {
  if (!arabic) return currency.code;
  return switch (currency.code) {
    'EGP' => 'ج.م',
    'SAR' => 'ر.س',
    'AED' => 'د.إ',
    'KWD' => 'د.ك',
    'USD' => r'$',
    'EUR' => '€',
    'GBP' => '£',
    _ => currency.code,
  };
}

/// Shows an amount, or a mask when balances are hidden.
class MoneyText extends StatelessWidget {
  const MoneyText(this.money, {super.key, this.hidden = false, this.style});

  final Money money;
  final bool hidden;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final arabic = Localizations.localeOf(context).languageCode == 'ar';
    final text = hidden ? '••••••' : formatMoney(money, arabic: arabic);
    return Text(
      text,
      style: style,
      // Amounts read left-to-right even inside Arabic text.
      textDirection: TextDirection.ltr,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}

/// [money] as text for the current locale, or a mask when [hidden].
String moneyLabel(BuildContext context, Money money, {bool hidden = false}) =>
    hidden ? '••••' : formatMoney(money, arabic: Localizations.localeOf(context).languageCode == 'ar');
