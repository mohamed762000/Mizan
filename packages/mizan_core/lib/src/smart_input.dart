import 'ledger.dart';

/// What the local parser understood from a sentence or a pasted message.
/// Nothing is saved from this: the editor opens prefilled for review
/// (PRD §15: "suggest only, the user approves").
final class ParsedEntry {
  const ParsedEntry({
    required this.kind,
    this.amount,
    this.currencyCode,
    this.date,
    this.categoryKey,
    this.accountId,
    this.description,
  });

  final TxKind kind;

  /// Amount in Western digits with `.` decimals, e.g. `1250.50`.
  final String? amount;
  final String? currencyCode;
  final DateTime? date;

  /// System category key such as `food` (see the seed list).
  final String? categoryKey;
  final String? accountId;
  final String? description;
}

const _arabicDigits = '٠١٢٣٤٥٦٧٨٩';
const _persianDigits = '۰۱۲۳۴۵۶۷۸۹';

/// Western digits, `.` decimals and no thousands separators.
String normalizeNumerals(String s) {
  final b = StringBuffer();
  for (final r in s.runes) {
    final c = String.fromCharCode(r);
    final a = _arabicDigits.indexOf(c);
    final p = _persianDigits.indexOf(c);
    if (a >= 0) {
      b.write(a);
    } else if (p >= 0) {
      b.write(p);
    } else if (c == '٫') {
      b.write('.');
    } else if (c == '٬') {
      b.write(',');
    } else {
      b.write(c);
    }
  }
  return b.toString();
}

/// Keywords that point to a built-in category (Arabic, Egyptian Arabic and
/// English). Lower-case; matched as whole words or word starts.
const categoryKeywords = <String, List<String>>{
  'food': ['اكل', 'أكل', 'غدا', 'غداء', 'عشا', 'عشاء', 'فطار', 'فطور', 'food', 'lunch', 'dinner', 'breakfast'],
  'dining': ['مطعم', 'كافيه', 'قهوة', 'قهوه', 'restaurant', 'cafe', 'coffee'],
  'groceries': ['سوبرماركت', 'سوبر', 'بقالة', 'بقاله', 'خضار', 'فاكهة', 'grocery', 'groceries', 'supermarket'],
  'transport': ['اوبر', 'أوبر', 'تاكسي', 'مواصلات', 'مترو', 'اتوبيس', 'uber', 'careem', 'taxi', 'bus', 'metro'],
  'fuel': ['بنزين', 'سولار', 'fuel', 'petrol', 'gasoline'],
  'bills': ['كهربا', 'كهرباء', 'مياه', 'مايه', 'فاتورة', 'فاتوره', 'نت', 'انترنت', 'bill', 'electricity', 'water', 'internet'],
  'housing': ['ايجار', 'إيجار', 'rent'],
  'health': ['دكتور', 'صيدلية', 'صيدليه', 'دوا', 'دواء', 'علاج', 'doctor', 'pharmacy', 'medicine'],
  'education': ['مدرسة', 'مدرسه', 'كورس', 'دروس', 'جامعة', 'school', 'course', 'tuition'],
  'shopping': ['لبس', 'هدوم', 'ملابس', 'جزمة', 'shopping', 'clothes', 'shoes'],
  'entertainment': ['سينما', 'خروجة', 'خروجه', 'نتفليكس', 'cinema', 'movie', 'netflix'],
  'charity': ['صدقة', 'صدقه', 'تبرع', 'charity', 'donation'],
  'gifts': ['هدية', 'هديه', 'gift'],
  'salary': ['مرتب', 'راتب', 'salary', 'payroll'],
  'freelance': ['فريلانس', 'freelance'],
};

const _incomeCategories = {'salary', 'freelance', 'gifts', 'projects', 'extra'};

const _incomeWords = ['دخل', 'قبضت', 'استلمت', 'جالي', 'وصلني', 'income', 'received', 'earned', 'got paid'];

const _currencyWords = <String, String>{
  'egp': 'EGP', 'le': 'EGP', 'l.e': 'EGP', 'ج.م': 'EGP', 'جنيه': 'EGP', 'جنية': 'EGP', 'ج': 'EGP',
  'usd': 'USD', r'$': 'USD', 'دولار': 'USD',
  'eur': 'EUR', '€': 'EUR', 'يورو': 'EUR',
  'sar': 'SAR', 'ريال': 'SAR', 'ر.س': 'SAR',
  'aed': 'AED', 'درهم': 'AED', 'د.إ': 'AED',
  'kwd': 'KWD', 'دينار': 'KWD',
  'gbp': 'GBP', '£': 'GBP', 'استرليني': 'GBP',
};

final _amountRe = RegExp(r'(\d{1,3}(?:,\d{3})+|\d+)(?:\.(\d+))?');
final _dateRe = RegExp(r'\b(\d{1,2})[/\-.](\d{1,2})(?:[/\-.](\d{2,4}))?\b');

String? _findCategory(String lower, {required bool income}) {
  final words = lower.split(RegExp(r'[\s,.،؛:!?()\-]+')).where((w) => w.isNotEmpty).toList();
  for (final e in categoryKeywords.entries) {
    if (income != _incomeCategories.contains(e.key)) continue;
    for (final k in e.value) {
      if (k.contains(' ') ? lower.contains(k) : words.any((w) => w == k || (k.length > 3 && w.startsWith(k)))) {
        return e.key;
      }
    }
  }
  return null;
}

/// Parses a short note such as "غدا 120 امبارح من الكاش" or
/// "salary 15000" (PRD §15 natural input). [accounts] maps account id to
/// its name, to recognize "from cash".
ParsedEntry parseNaturalEntry(String input, {required DateTime now, Map<String, String> accounts = const {}}) {
  var text = normalizeNumerals(input).trim();
  final lower = text.toLowerCase();

  DateTime? date;
  final today = DateTime(now.year, now.month, now.day);
  if (RegExp(r'(أول|اول) ?امبارح').hasMatch(lower)) {
    date = today.subtract(const Duration(days: 2));
  } else if (RegExp(r'امبارح|أمس|امس|yesterday').hasMatch(lower)) {
    date = today.subtract(const Duration(days: 1));
  } else if (RegExp(r'النهارده|النهاردة|اليوم|today').hasMatch(lower)) {
    date = today;
  }
  final dm = _dateRe.firstMatch(text);
  if (dm != null) {
    final day = int.parse(dm.group(1)!);
    final month = int.parse(dm.group(2)!);
    var year = dm.group(3) == null ? today.year : int.parse(dm.group(3)!);
    if (year < 100) year += 2000;
    if (day >= 1 && day <= 31 && month >= 1 && month <= 12) {
      date = DateTime(year, month, day);
      text = text.replaceRange(dm.start, dm.end, ' ');
    }
  }

  String? amount;
  final am = _amountRe.firstMatch(text);
  if (am != null) {
    amount = am.group(1)!.replaceAll(',', '') + (am.group(2) == null ? '' : '.${am.group(2)}');
  }

  String? currency;
  for (final e in _currencyWords.entries) {
    if (RegExp('(^|[\\s\\d])${RegExp.escape(e.key)}(\$|[\\s.,])').hasMatch(lower)) {
      currency = e.value;
      break;
    }
  }

  String? accountId;
  for (final e in accounts.entries) {
    if (e.value.trim().isNotEmpty && lower.contains(e.value.toLowerCase())) {
      accountId = e.key;
      break;
    }
  }

  final incomeCat = _findCategory(lower, income: true);
  final income = incomeCat != null || _incomeWords.any(lower.contains);
  final category = income ? incomeCat : _findCategory(lower, income: false);

  final description = text
      .replaceAll(_amountRe, ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  return ParsedEntry(
    kind: income ? TxKind.income : TxKind.expense,
    amount: amount,
    currencyCode: currency,
    date: date,
    categoryKey: category,
    accountId: accountId,
    description: description.isEmpty ? null : description,
  );
}

/// Words that mark one-time codes and passwords. Such messages are never
/// parsed (PRD §15).
const sensitiveSmsWords = [
  'otp', 'one-time', 'one time', 'verification code', 'password', 'passcode', 'pin code', 'cvv',
  'رمز التحقق', 'كلمة السر', 'كلمة المرور', 'الرمز السري', 'كود التفعيل', 'رمز التفعيل', 'رقم سري', 'كود',
];

const _debitWords = [
  'debited', 'withdrawn', 'withdrawal', 'purchase', 'spent', 'paid', 'payment', 'charged', 'pos',
  'خصم', 'سحب', 'شراء', 'مدين', 'دفع', 'سداد',
];

const _creditWords = [
  'credited', 'deposited', 'deposit', 'received', 'added', 'refund', 'transfer in',
  'إيداع', 'ايداع', 'إضافة', 'اضافة', 'دائن', 'وارد', 'استلام', 'استرداد',
];

/// Result of reading one pasted bank message.
sealed class SmsResult {
  const SmsResult();
}

/// The message looks like a one-time code or password: ignored.
final class SmsSensitive extends SmsResult {
  const SmsSensitive();
}

/// No amount or direction was found.
final class SmsNotRecognized extends SmsResult {
  const SmsNotRecognized();
}

final class SmsSuggestion extends SmsResult {
  const SmsSuggestion(this.entry, {this.cardLast4});
  final ParsedEntry entry;
  final String? cardLast4;
}

/// Reads a bank message the user pasted or shared (never read from the
/// inbox). Suggests an expense or income for review.
SmsResult parseBankSms(String message, {required DateTime now}) {
  final text = normalizeNumerals(message);
  final lower = text.toLowerCase();
  if (sensitiveSmsWords.any(lower.contains)) return const SmsSensitive();

  final credit = _creditWords.any(lower.contains);
  final debit = _debitWords.any(lower.contains);
  if (!credit && !debit) return const SmsNotRecognized();

  // Prefer the number next to a currency word.
  String? amount;
  String? currency;
  final cur = RegExp(
    r'(egp|le|l\.e|usd|eur|sar|aed|kwd|gbp|ج\.م|جنيه|جنية|دولار|ريال|درهم)\s*([0-9][0-9,]*(?:\.[0-9]+)?)'
    r'|([0-9][0-9,]*(?:\.[0-9]+)?)\s*(egp|le|l\.e|usd|eur|sar|aed|kwd|gbp|ج\.م|جنيه|جنية|دولار|ريال|درهم)',
  ).firstMatch(lower);
  if (cur != null) {
    amount = (cur.group(2) ?? cur.group(3))!.replaceAll(',', '');
    currency = _currencyWords[(cur.group(1) ?? cur.group(4))!];
  } else {
    final am = _amountRe.firstMatch(text);
    if (am != null) amount = am.group(1)!.replaceAll(',', '') + (am.group(2) == null ? '' : '.${am.group(2)}');
  }
  if (amount == null) return const SmsNotRecognized();

  final card = RegExp(r'(?:\*{2,}|x{2,}|ending|ending in|ينتهي ب|المنتهية ب)\s*(\d{4})').firstMatch(lower);
  final payee = RegExp(r'(?:\bat\b|\bto\b|\bfrom\b|لدى|لدي|عند)\s+([^\s,.،0-9][^,.،\n]{1,40}?)(?=\s+(?:on|في|بتاريخ|يوم)\b|[,.،\n]|$)')
      .firstMatch(text);
  final dm = _dateRe.firstMatch(text);
  DateTime? date;
  if (dm != null) {
    final day = int.parse(dm.group(1)!);
    final month = int.parse(dm.group(2)!);
    var year = dm.group(3) == null ? now.year : int.parse(dm.group(3)!);
    if (year < 100) year += 2000;
    if (day >= 1 && day <= 31 && month >= 1 && month <= 12) date = DateTime(year, month, day);
  }
  final isIncome = credit && !debit;
  final description = payee?.group(1)?.trim();
  return SmsSuggestion(
    ParsedEntry(
      kind: isIncome ? TxKind.income : TxKind.expense,
      amount: amount,
      currencyCode: currency,
      date: date,
      categoryKey: description == null ? null : _findCategory(description.toLowerCase(), income: isIncome),
      description: description,
    ),
    cardLast4: card?.group(1),
  );
}

final _totalWords = ['grand total', 'total', 'amount due', 'net', 'الإجمالي', 'الاجمالي', 'إجمالي', 'اجمالي', 'المجموع', 'الصافي', 'المطلوب'];
final _receiptAmountRe = RegExp(r'(\d{1,3}(?:,\d{3})+|\d+)[.,](\d{2})\b|(\d{1,3}(?:,\d{3})+|\d+)');

/// Reads a receipt's text (from on-device OCR). Prefers the amount on a
/// "total" line; otherwise the largest amount with decimals. Never guesses
/// from phone numbers or long codes (more than 7 integer digits).
ParsedEntry? parseReceiptText(String raw, {required DateTime now}) {
  final lines = normalizeNumerals(raw).split(RegExp(r'[\r\n]+'));
  String? best;
  BigInt? bestValue;
  String? fromTotal;
  String? amountIn(String line, {required bool needDecimals}) {
    String? found;
    BigInt? foundValue;
    for (final m in _receiptAmountRe.allMatches(line)) {
      final whole = (m.group(1) ?? m.group(3))!.replaceAll(',', '');
      final frac = m.group(2);
      if (needDecimals && frac == null) continue;
      if (whole.length > 7) continue;
      final text = frac == null ? whole : '$whole.$frac';
      final value = BigInt.parse(whole) * BigInt.from(100) + BigInt.parse(frac ?? '0');
      if (foundValue == null || value > foundValue) {
        found = text;
        foundValue = value;
      }
    }
    return found;
  }

  for (final line in lines) {
    final lower = line.toLowerCase();
    if (fromTotal == null && _totalWords.any(lower.contains) && !lower.contains('subtotal') && !lower.contains('sub total')) {
      fromTotal = amountIn(line, needDecimals: false);
    }
    final a = amountIn(line, needDecimals: true);
    if (a != null) {
      final parts = a.split('.');
      final v = BigInt.parse(parts[0]) * BigInt.from(100) + BigInt.parse(parts[1]);
      if (bestValue == null || v > bestValue) {
        best = a;
        bestValue = v;
      }
    }
  }
  final amount = fromTotal ?? best;
  if (amount == null) return null;
  DateTime? date;
  for (final dm in _dateRe.allMatches(lines.join(' '))) {
    if (dm.group(3) == null) continue; // "40.00" is an amount, not a date.
    final y = int.parse(dm.group(3)!.length == 2 ? '20${dm.group(3)}' : dm.group(3)!);
    final d = int.parse(dm.group(1)!), m = int.parse(dm.group(2)!);
    if (m < 1 || m > 12 || d < 1 || d > 31) continue;
    final candidate = DateTime(y, m, d);
    if (candidate.month == m && !candidate.isAfter(now)) {
      date = candidate;
      break;
    }
  }
  return ParsedEntry(kind: TxKind.expense, amount: amount, date: date);
}
