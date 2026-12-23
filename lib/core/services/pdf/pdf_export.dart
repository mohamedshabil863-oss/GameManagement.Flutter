import 'package:management_app/import_bindings.dart';
import 'package:pdf/pdf.dart' show PdfColor, PdfColors, PdfPageFormat;
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart' show Printing;

/// Data sent to the background isolate (plain values only).
typedef _PdfJob = ({
  String title,
  String subtitle,
  int accent,
  List<PdfTable> tables,
  List<PdfMetric> metrics,
});

/// Shared PDF export for every report and the Result screen.
/// Needs: flutter pub add pdf printing
class PdfExport {
  const PdfExport._();

  /// Builds the PDF and opens the share sheet (save / WhatsApp / print).
  static Future<void> share({
    required String title,
    required String subtitle,
    required Game game,
    required String fileName,
    required List<PdfTable> tables,
    List<PdfMetric> metrics = const [],
  }) async {
    final bytes = await build(title: title, subtitle: subtitle, game: game, tables: tables, metrics: metrics);
    final stamp = DateFormat('yyyyMMdd_HHmm').format(DateTime.now());
    await Printing.sharePdf(bytes: bytes, filename: '${fileName}_${game.code}_$stamp.pdf');
  }

  /// Runs in a background isolate, so big reports (hundreds of rows)
  /// do not freeze the screen while the PDF is built.
  static Future<Uint8List> build({
    required String title,
    required String subtitle,
    required Game game,
    required List<PdfTable> tables,
    List<PdfMetric> metrics = const [],
  }) {
    return compute(_buildDocument, (
      title: title,
      subtitle: subtitle,
      accent: game.dark.toARGB32(),
      tables: tables,
      metrics: metrics,
    ));
  }

  /// Max pages per PDF (pdf package default is 20, too low for long ranges).
  static const _maxPages = 500;

  static Future<Uint8List> _buildDocument(_PdfJob job) async {
    final accent = PdfColor.fromInt(job.accent);
    final doc = pw.Document(title: job.title, author: 'Management App');

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        maxPages: _maxPages,
        header: (_) => _header(job.title, job.subtitle, accent),
        footer: (ctx) => pw.Align(
          alignment: pw.Alignment.centerRight,
          child: pw.Text(
            'Page ${ctx.pageNumber} of ${ctx.pagesCount}',
            style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey600),
          ),
        ),
        build: (_) => [
          if (job.metrics.isNotEmpty) _metrics(job.metrics, accent),
          for (final t in job.tables) ..._table(t, accent),
        ],
      ),
    );
    return doc.save();
  }

  /// Built-in PDF fonts have no ₹ sign.
  static String _safe(String text) => text.replaceAll('₹', 'Rs ');

  static pw.Widget _header(String title, String subtitle, PdfColor accent) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 14),
      padding: const pw.EdgeInsets.only(bottom: 8),
      decoration: pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: accent, width: 2))),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        crossAxisAlignment: pw.CrossAxisAlignment.end,
        children: [
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(title, style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold, color: accent)),
              pw.SizedBox(height: 2),
              pw.Text(_safe(subtitle), style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700)),
            ],
          ),
          pw.Text(
            DateFormat('dd MMM yyyy, hh:mm a').format(DateTime.now()),
            style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey600),
          ),
        ],
      ),
    );
  }

  static pw.Widget _metrics(List<PdfMetric> metrics, PdfColor accent) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 14),
      child: pw.Row(
        children: [
          for (final m in metrics)
            pw.Expanded(
              child: pw.Container(
                margin: const pw.EdgeInsets.only(right: 8),
                padding: const pw.EdgeInsets.all(8),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: PdfColors.grey300),
                  borderRadius: const pw.BorderRadius.all(pw.Radius.circular(6)),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(m.label.toUpperCase(), style: const pw.TextStyle(fontSize: 7, color: PdfColors.grey700)),
                    pw.SizedBox(height: 3),
                    pw.Text(
                      _safe(m.value),
                      style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold, color: accent),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  static List<pw.Widget> _table(PdfTable t, PdfColor accent) {
    final rows = [
      for (final r in t.rows) [for (final c in r) _safe(c)],
      if (t.totals != null) [for (final c in t.totals!) _safe(c)],
    ];
    final right = {for (final i in t.numberColumns) i: pw.Alignment.centerRight};

    return [
      if (t.title != null)
        pw.Padding(
          padding: const pw.EdgeInsets.only(bottom: 6),
          child: pw.Text(t.title!, style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold)),
        ),
      if (t.rows.isEmpty)
        pw.Text('No data', style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600))
      else
        pw.TableHelper.fromTextArray(
          headers: t.headers,
          data: rows,
          headerStyle: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold, color: PdfColors.white),
          headerDecoration: pw.BoxDecoration(color: accent),
          headerAlignments: right,
          cellStyle: const pw.TextStyle(fontSize: 8),
          cellAlignment: pw.Alignment.centerLeft,
          cellAlignments: right,
          oddRowDecoration: const pw.BoxDecoration(color: PdfColors.grey100),
          border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
          // Header is row 0, so the totals row is rows.length.
          textStyleBuilder: t.totals == null
              ? null
              : (_, _, row) => row == rows.length ? pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold) : null,
        ),
      pw.SizedBox(height: 16),
    ];
  }
}