import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

/// Table export: CSV (opens in Excel / Sheets) and PDF, shared through the
/// phone's own share sheet. Nothing is uploaded anywhere.
class ExportUtil {
  static String _cell(Object? v) {
    final s = (v ?? '').toString().replaceAll('\r', ' ').replaceAll('\n', ' ');
    return s.contains(',') || s.contains('"') ? '"${s.replaceAll('"', '""')}"' : s;
  }

  static Future<void> shareCsv(String fileName, List<String> header, List<List<Object?>> rows) async {
    final sb = StringBuffer()..writeln(header.map(_cell).join(','));
    for (final r in rows) {
      sb.writeln(r.map(_cell).join(','));
    }
    // UTF-8 BOM so Excel shows Bangla text correctly.
    final bytes = Uint8List.fromList([0xEF, 0xBB, 0xBF, ...utf8.encode(sb.toString())]);
    await Share.shareXFiles(
      [XFile.fromData(bytes, mimeType: 'text/csv', name: '$fileName.csv')],
      fileNameOverrides: ['$fileName.csv'],
    );
  }

  static Future<void> sharePdf(String fileName, String title, List<String> header, List<List<Object?>> rows,
      {List<String> footer = const []}) async {
    final font = pw.Font.ttf(await rootBundle.load('assets/fonts/kalpurush.ttf'));
    final doc = pw.Document();
    final data = [for (final r in rows) r.map((e) => (e ?? '').toString()).toList()];
    doc.addPage(pw.MultiPage(
      pageFormat: PdfPageFormat.a4.landscape,
      margin: const pw.EdgeInsets.all(24),
      theme: pw.ThemeData.withFont(base: font, bold: font),
      build: (_) => [
        pw.Text(title, style: pw.TextStyle(font: font, fontSize: 18, fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height: 10),
        pw.TableHelper.fromTextArray(
          headers: header,
          data: data,
          headerStyle: pw.TextStyle(font: font, fontSize: 9, fontWeight: pw.FontWeight.bold),
          cellStyle: pw.TextStyle(font: font, fontSize: 8.5),
          headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
          cellAlignment: pw.Alignment.centerLeft,
        ),
        pw.SizedBox(height: 10),
        for (final f in footer) pw.Text(f, style: pw.TextStyle(font: font, fontSize: 10)),
      ],
    ));
    await Printing.sharePdf(bytes: await doc.save(), filename: '$fileName.pdf');
  }
}
