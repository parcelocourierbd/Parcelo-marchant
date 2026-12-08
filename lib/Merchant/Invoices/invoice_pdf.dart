import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'invoice_repo.dart';

/// Builds an invoice PDF and opens the system share/save sheet.
/// No storage permission needed. Uses the bundled Kalpurush font so Bangla
/// recipient names render; amounts use "Tk" because that font lacks the ৳ glyph.
Future<void> shareInvoicePdf(InvoiceSummary s) async {
  final font = pw.Font.ttf(await rootBundle.load('assets/fonts/kalpurush.ttf'));
  final doc = pw.Document(theme: pw.ThemeData.withFont(base: font, bold: font));
  final f = NumberFormat.decimalPattern();
  final date = DateTime.tryParse(s.payment.createdAt ?? '');

  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(28),
      build: (ctx) => [
        pw.Text('Invoice #${s.payment.id}', style: const pw.TextStyle(fontSize: 22)),
        if (date != null) pw.Text(DateFormat('dd MMM yyyy').format(date)),
        pw.SizedBox(height: 14),
        pw.Text('Receivable: Tk ${f.format(s.receivable)}'),
        pw.Text('Collected: Tk ${f.format(s.collected)}'),
        pw.Text('Fee: Tk ${f.format(s.fee)}'),
        pw.Text('Parcels: ${s.lines.length}'),
        pw.SizedBox(height: 14),
        pw.TableHelper.fromTextArray(
          headers: ['Tracking', 'Recipient', 'COD', 'Fee', 'Receivable'],
          data: [
            for (final l in s.lines)
              [
                l.trackingCode,
                l.recipient,
                f.format(l.cod),
                f.format(l.fee),
                f.format(l.receivable),
              ],
          ],
          cellStyle: const pw.TextStyle(fontSize: 9),
          headerStyle: const pw.TextStyle(fontSize: 9),
          headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
          cellAlignments: {
            2: pw.Alignment.centerRight,
            3: pw.Alignment.centerRight,
            4: pw.Alignment.centerRight,
          },
        ),
      ],
    ),
  );

  await Printing.sharePdf(bytes: await doc.save(), filename: 'Invoice_${s.payment.id}.pdf');
}
