/// Cleans text a person typed before it is saved (security checklist).
///
/// MIZAN shows text only in Flutter widgets, which never run it as code, so
/// cleaning is about storage and display safety:
/// - control characters are removed (line breaks are kept in notes);
/// - bidirectional override characters are removed, because they can make
///   text display in a different order than it was saved (for example a
///   name that looks like another amount);
/// - spaces at both ends are trimmed and runs of spaces collapse to one;
/// - the result is cut to a maximum length, without splitting a character.
///
/// Zero-width joiners (U+200C, U+200D) are kept: Arabic and emoji need them.
abstract final class TextSanitizer {
  static const nameMax = 60;
  static const counterpartyMax = 80;
  static const descriptionMax = 200;
  static const noteMax = 1000;

  static final _controlSingleLine = RegExp(r'[\u0000-\u001F\u007F-\u009F]');
  static final _controlMultiLine = RegExp(r'[\u0000-\u0009\u000B-\u001F\u007F-\u009F]');
  static final _bidiOverrides = RegExp(r'[\u202A-\u202E\u2066-\u2069\u200E\u200F\u061C]');
  static final _spaces = RegExp(r'[ \t\u00A0]+');
  static final _blankLines = RegExp(r'\n{3,}');

  /// Cleans [input]. Returns null when nothing is left.
  static String? clean(String? input, {required int maxLength, bool multiline = false}) {
    if (input == null) return null;
    var s = input.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
    s = s.replaceAll(multiline ? _controlMultiLine : _controlSingleLine, multiline ? '' : ' ');
    s = s.replaceAll(_bidiOverrides, '');
    if (multiline) {
      s = s.split('\n').map((line) => line.replaceAll(_spaces, ' ').trim()).join('\n').replaceAll(_blankLines, '\n\n');
    } else {
      s = s.replaceAll(_spaces, ' ');
    }
    s = s.trim();
    if (s.isEmpty) return null;
    final runes = s.runes.toList();
    if (runes.length > maxLength) s = String.fromCharCodes(runes.take(maxLength)).trim();
    return s.isEmpty ? null : s;
  }

  /// A required one-line name. Throws [ArgumentError] when nothing is left.
  static String name(String input, {int maxLength = nameMax}) {
    final s = clean(input, maxLength: maxLength);
    if (s == null) throw ArgumentError.value(input, 'input', 'empty after cleaning');
    return s;
  }

  static String? description(String? input) => clean(input, maxLength: descriptionMax);
  static String? note(String? input) => clean(input, maxLength: noteMax, multiline: true);
}
