import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mizan_core/mizan_core.dart';

/// Text field for an amount: decimal keyboard, left-to-right digits, exact
/// parsing with [Money.parse] (never floating point).
class AmountField extends StatelessWidget {
  const AmountField({
    super.key,
    required this.controller,
    required this.label,
    this.currency,
    this.onChanged,
    this.validator,
    this.autofocus = false,
    this.allowNegative = false,
  });

  final TextEditingController controller;
  final String label;
  final Currency? currency;
  final ValueChanged<String>? onChanged;
  final FormFieldValidator<String>? validator;
  final bool autofocus;
  final bool allowNegative;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      autofocus: autofocus,
      textDirection: TextDirection.ltr,
      keyboardType: TextInputType.numberWithOptions(decimal: true, signed: allowNegative),
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(allowNegative ? r'[-0-9٠-٩.,٫٬]' : r'[0-9٠-٩.,٫٬]')),
      ],
      decoration: InputDecoration(labelText: label, suffixText: currency?.code),
      onChanged: onChanged,
      validator: validator,
    );
  }
}

/// Parses [text] as money, or null when empty or invalid.
Money? tryParseMoney(String text, Currency currency) {
  if (text.trim().isEmpty) return null;
  try {
    return Money.parse(text, currency);
  } on InvalidAmountException {
    return null;
  }
}
