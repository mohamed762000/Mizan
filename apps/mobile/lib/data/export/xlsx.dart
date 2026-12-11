import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:xml/xml.dart';

/// Minimal XLSX writer and reader (PRD §14). Only what MIZAN needs: one
/// sheet of text and numbers. Old binary XLS files are not supported (D11):
/// the user is asked to save them as XLSX or CSV.
abstract final class Xlsx {
  static String _esc(String s) => const HtmlEscape(HtmlEscapeMode.element).convert(s);

  static String _col(int i) {
    var n = i + 1;
    var s = '';
    while (n > 0) {
      final r = (n - 1) % 26;
      s = String.fromCharCode(65 + r) + s;
      n = (n - 1) ~/ 26;
    }
    return s;
  }

  /// Writes [rows] to one sheet named [sheetName]. Numbers stay numbers;
  /// everything else is an inline string (no formulas are ever written).
  static Uint8List encode(List<List<Object?>> rows, {String sheetName = 'MIZAN', bool rightToLeft = false}) {
    final sheet = StringBuffer()
      ..write('<?xml version="1.0" encoding="UTF-8" standalone="yes"?>')
      ..write('<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">')
      ..write('<sheetViews><sheetView workbookViewId="0"${rightToLeft ? ' rightToLeft="1"' : ''}/></sheetViews>')
      ..write('<sheetData>');
    for (var r = 0; r < rows.length; r++) {
      sheet.write('<row r="${r + 1}">');
      for (var c = 0; c < rows[r].length; c++) {
        final v = rows[r][c];
        final ref = '${_col(c)}${r + 1}';
        if (v == null) continue;
        if (v is num) {
          sheet.write('<c r="$ref"><v>$v</v></c>');
        } else {
          sheet.write('<c r="$ref" t="inlineStr"><is><t xml:space="preserve">${_esc(v.toString())}</t></is></c>');
        }
      }
      sheet.write('</row>');
    }
    sheet.write('</sheetData></worksheet>');

    final files = <String, String>{
      '[Content_Types].xml': '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
          '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">'
          '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
          '<Default Extension="xml" ContentType="application/xml"/>'
          '<Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/>'
          '<Override PartName="/xl/worksheets/sheet1.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>'
          '</Types>',
      '_rels/.rels': '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
          '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
          '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/>'
          '</Relationships>',
      'xl/workbook.xml': '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
          '<workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" '
          'xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">'
          '<sheets><sheet name="${_esc(sheetName)}" sheetId="1" r:id="rId1"/></sheets></workbook>',
      'xl/_rels/workbook.xml.rels': '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
          '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
          '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet1.xml"/>'
          '</Relationships>',
      'xl/worksheets/sheet1.xml': sheet.toString(),
    };
    final archive = Archive();
    files.forEach((name, content) {
      final bytes = utf8.encode(content);
      archive.add(ArchiveFile(name, bytes.length, bytes));
    });
    return Uint8List.fromList(ZipEncoder().encode(archive));
  }

  /// Reads the first sheet as text cells. Throws [FormatException] for
  /// files that are not XLSX.
  static List<List<String>> decode(Uint8List bytes) {
    final Archive archive;
    try {
      archive = ZipDecoder().decodeBytes(bytes);
    } catch (_) {
      throw const FormatException('not an xlsx file');
    }
    String? read(String name) {
      final f = archive.findFile(name);
      return f == null ? null : utf8.decode(f.content);
    }

    final shared = <String>[];
    final sst = read('xl/sharedStrings.xml');
    if (sst != null) {
      for (final si in XmlDocument.parse(sst).findAllElements('si')) {
        shared.add(si.findAllElements('t').map((t) => t.innerText).join());
      }
    }
    // First sheet in workbook order.
    var sheetPath = 'xl/worksheets/sheet1.xml';
    final wb = read('xl/workbook.xml');
    final rels = read('xl/_rels/workbook.xml.rels');
    if (wb != null && rels != null) {
      final first = XmlDocument.parse(wb).findAllElements('sheet').firstOrNull;
      final rid = first?.getAttribute('r:id') ?? first?.getAttribute('id');
      for (final rel in XmlDocument.parse(rels).findAllElements('Relationship')) {
        if (rel.getAttribute('Id') == rid) {
          final target = rel.getAttribute('Target')!;
          sheetPath = target.startsWith('/') ? target.substring(1) : 'xl/$target';
        }
      }
    }
    final xml = read(sheetPath);
    if (xml == null) throw const FormatException('no sheet');
    final out = <List<String>>[];
    for (final row in XmlDocument.parse(xml).findAllElements('row')) {
      final cells = <String>[];
      for (final c in row.findElements('c')) {
        final ref = c.getAttribute('r') ?? '';
        final col = _colIndex(ref.replaceAll(RegExp(r'\d'), ''));
        while (cells.length < col) {
          cells.add('');
        }
        final type = c.getAttribute('t');
        final v = c.getElement('v')?.innerText ?? '';
        final text = switch (type) {
          's' => shared.elementAtOrNull(int.tryParse(v) ?? -1) ?? '',
          'inlineStr' => c.findAllElements('t').map((t) => t.innerText).join(),
          _ => v,
        };
        if (col < cells.length) {
          cells[col] = text;
        } else {
          cells.add(text);
        }
      }
      if (cells.any((x) => x.trim().isNotEmpty)) out.add(cells);
    }
    return out;
  }

  static int _colIndex(String letters) {
    if (letters.isEmpty) return 0;
    var n = 0;
    for (final ch in letters.codeUnits) {
      n = n * 26 + (ch - 64);
    }
    return n - 1;
  }
}
