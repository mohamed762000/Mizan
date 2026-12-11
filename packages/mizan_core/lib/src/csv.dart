/// Minimal RFC 4180 CSV reading and writing (PRD §14 import and export).
abstract final class Csv {
  /// Encodes [rows]. Cells with commas, quotes or line breaks are quoted.
  /// Cells starting with `= + - @` are prefixed with `'` so spreadsheet
  /// apps do not run them as formulas (CSV injection).
  static String encode(List<List<Object?>> rows, {bool guardFormulas = true}) {
    final b = StringBuffer();
    for (final row in rows) {
      b.write(row.map((c) => _cell(c, guardFormulas)).join(','));
      b.write('\r\n');
    }
    return b.toString();
  }

  static String _cell(Object? value, bool guard) {
    var s = value?.toString() ?? '';
    if (guard && s.isNotEmpty && value is String && '=+-@\t\r'.contains(s[0])) {
      // Plain negative numbers stay numbers.
      if (!RegExp(r'^-\d+([.,]\d+)?$').hasMatch(s)) s = "'$s";
    }
    if (s.contains(RegExp('[",\r\n]'))) return '"${s.replaceAll('"', '""')}"';
    return s;
  }

  /// Decodes CSV text. Detects `;` or tab separators when the first line
  /// has more of them than commas. Strips a UTF-8 byte order mark.
  static List<List<String>> decode(String text, {String? separator}) {
    var t = text.startsWith('﻿') ? text.substring(1) : text;
    t = t.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
    final sep = separator ?? _detect(t);
    final rows = <List<String>>[];
    var row = <String>[];
    final cell = StringBuffer();
    var quoted = false;
    for (var i = 0; i < t.length; i++) {
      final c = t[i];
      if (quoted) {
        if (c == '"') {
          if (i + 1 < t.length && t[i + 1] == '"') {
            cell.write('"');
            i++;
          } else {
            quoted = false;
          }
        } else {
          cell.write(c);
        }
      } else if (c == '"') {
        quoted = true;
      } else if (c == sep) {
        row.add(cell.toString());
        cell.clear();
      } else if (c == '\n') {
        row.add(cell.toString());
        cell.clear();
        if (row.any((v) => v.trim().isNotEmpty)) rows.add(row);
        row = <String>[];
      } else {
        cell.write(c);
      }
    }
    row.add(cell.toString());
    if (row.any((v) => v.trim().isNotEmpty)) rows.add(row);
    return rows;
  }

  static String _detect(String t) {
    final first = t.split('\n').first;
    int count(String s) => s.allMatches(first).length;
    final options = {',': count(','), ';': count(';'), '\t': count('\t')};
    return options.entries.reduce((a, b) => b.value > a.value ? b : a).key;
  }
}
