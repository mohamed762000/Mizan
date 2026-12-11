import 'package:mizan_core/mizan_core.dart';
import 'package:test/test.dart';

void main() {
  group('TextSanitizer', () {
    test('trims and collapses spaces', () {
      expect(TextSanitizer.description('  Coffee   shop \t '), 'Coffee shop');
    });

    test('removes control characters', () {
      expect(TextSanitizer.description('a\u0000b\u0007c'), 'a b c');
    });

    test('removes bidi override characters that could reorder text', () {
      expect(TextSanitizer.description('rent \u202E0001\u202C'), 'rent 0001');
      expect(TextSanitizer.description('\u2066x\u2069'), 'x');
    });

    test('keeps Arabic text and zero-width joiners', () {
      expect(TextSanitizer.description('مصاريف البيت'), 'مصاريف البيت');
      expect(TextSanitizer.description('a\u200Db'), 'a\u200Db');
    });

    test('notes keep line breaks but not long runs of blank lines', () {
      expect(TextSanitizer.note('line 1\r\nline 2\n\n\n\nline 3'), 'line 1\nline 2\n\nline 3');
    });

    test('cuts to the maximum length without splitting characters', () {
      final s = TextSanitizer.clean('😀' * 10, maxLength: 3)!;
      expect(s.runes.length, 3);
      expect(TextSanitizer.description('x' * 500)!.length, TextSanitizer.descriptionMax);
    });

    test('empty input becomes null; a required name throws', () {
      expect(TextSanitizer.description('   '), isNull);
      expect(TextSanitizer.note(null), isNull);
      expect(() => TextSanitizer.name(' \u202E '), throwsArgumentError);
      expect(TextSanitizer.name('  Cash  '), 'Cash');
    });

    test('SQL-looking text is stored as plain text, unchanged', () {
      expect(TextSanitizer.description("x'); DROP TABLE accounts;--"), "x'); DROP TABLE accounts;--");
    });
  });
}
