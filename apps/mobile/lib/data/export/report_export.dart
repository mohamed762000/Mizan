import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:mizan_core/mizan_core.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

import 'xlsx.dart';

enum ExportFormat { pdf, xlsx, csv }

/// A report ready to export: labels already localized, amounts already
/// formatted (Western digits, PRD §2).
class ReportDocument {
  const ReportDocument({
    required this.title,
    required this.subtitle,
    required this.rtl,
    required this.summary,
    required this.sections,
    required this.table,
  });
  final String title;
  final String subtitle;
  final bool rtl;

  /// Label → value lines at the top.
  final List<(String, String)> summary;

  /// Titled lists, e.g. top categories.
  final List<(String, List<(String, String)>)> sections;

  /// Detailed rows (first row is the header). Amount cells may be numbers.
  final List<List<Object?>> table;
}

abstract final class ReportExporter {
  static Future<Uint8List> bytes(ReportDocument doc, ExportFormat format) async => switch (format) {
        ExportFormat.csv => Uint8List.fromList(utf8.encode('﻿${Csv.encode(doc.table)}')),
        ExportFormat.xlsx => Xlsx.encode(doc.table, rightToLeft: doc.rtl),
        ExportFormat.pdf => await _pdf(doc),
      };

  static Future<Uint8List> _pdf(ReportDocument doc) async {
    final regular = pw.Font.ttf(await rootBundle.load('assets/fonts/NotoSansArabic-Regular.ttf'));
    final bold = pw.Font.ttf(await rootBundle.load('assets/fonts/NotoSansArabic-Bold.ttf'));
    final theme = pw.ThemeData.withFont(
      base: regular,
      bold: bold,
      fontFallback: [pw.Font.helvetica()],
    );
    final dir = doc.rtl ? pw.TextDirection.rtl : pw.TextDirection.ltr;
    final pdf = pw.Document(title: doc.title, creator: 'MIZAN');
    const blue = PdfColor.fromInt(0xFF2563EB);
    const navy = PdfColor.fromInt(0xFF172C46);
    pw.Widget kv(String k, String v) => pw.Padding(
          padding: const pw.EdgeInsets.symmetric(vertical: 2),
          child: pw.Row(children: [
            pw.Expanded(child: pw.Text(k)),
            pw.Text(v, textDirection: pw.TextDirection.ltr),
          ]),
        );
    pdf.addPage(pw.MultiPage(
      theme: theme,
      textDirection: dir,
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(28),
      header: (_) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(doc.title, style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold, color: navy)),
          pw.Text(doc.subtitle, style: const pw.TextStyle(color: PdfColors.grey700)),
          pw.Divider(color: blue),
        ],
      ),
      footer: (c) => pw.Align(
        alignment: pw.Alignment.center,
        child: pw.Text('MIZAN · ${c.pageNumber}/${c.pagesCount}', style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey600)),
      ),
      build: (_) => [
        for (final (k, v) in doc.summary) kv(k, v),
        for (final (title, items) in doc.sections) ...[
          pw.SizedBox(height: 12),
          pw.Text(title, style: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: navy)),
          for (final (k, v) in items) kv(k, v),
        ],
        if (doc.table.length > 1) ...[
          pw.SizedBox(height: 12),
          pw.TableHelper.fromTextArray(
            headers: doc.table.first.map((c) => '$c').toList(),
            data: [for (final r in doc.table.skip(1)) r.map((c) => c == null ? '' : '$c').toList()],
            headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white),
            headerDecoration: const pw.BoxDecoration(color: navy),
            cellStyle: const pw.TextStyle(fontSize: 8),
            headerCellDecoration: null,
            cellAlignment: doc.rtl ? pw.Alignment.centerRight : pw.Alignment.centerLeft,
          ),
        ],
      ],
    ));
    return pdf.save();
  }

  /// Writes the file to a private temporary folder and opens the share
  /// sheet. Nothing is uploaded by MIZAN itself. Files from the previous
  /// export are deleted first (the receiving app may still be reading the
  /// current one when the sheet closes).
  static Future<void> share(Uint8List data, String baseName, ExportFormat format) async {
    final dir = Directory('${(await getTemporaryDirectory()).path}/exports');
    await clearTemp(dir);
    await dir.create(recursive: true);
    final file = File('${dir.path}/$baseName.${format.name}');
    await file.writeAsBytes(data, flush: true);
    await SharePlus.instance.share(ShareParams(files: [XFile(file.path)], subject: baseName));
  }

  static Future<void> clearTemp([Directory? dir]) async {
    final d = dir ?? Directory('${(await getTemporaryDirectory()).path}/exports');
    if (await d.exists()) await d.delete(recursive: true);
  }
}
