import 'package:management_app/import_bindings.dart';

/// How a column's values are shown.
enum CellKind {
  text,
  count,
  money,

  /// Money that turns red when negative (BAL).
  balance;

  bool get isNumber => this != text;
}

class ReportColumn {
  const ReportColumn(this.label, {this.flex = 1, this.kind = CellKind.text, this.total = false});

  final String label;
  final int flex;
  final CellKind kind;

  /// Summed in the total row.
  final bool total;

  TextAlign get align => kind.isNumber ? TextAlign.end : TextAlign.start;

  /// 17500 → 17,500. Text as is.
  String format(Object? value) => switch (value) {
        null => '',
        final num n => n.grouped,
        _ => '$value',
      };
}

class ReportRow {
  const ReportRow(this.cells, {this.id, this.subtitle});

  /// One value per column: String or num.
  final List<Object> cells;

  /// Bill id for row actions (Last Sale delete).
  final String? id;

  /// Small text under the first cell (customer name under ticket).
  final String? subtitle;
}

class ReportTableData {
  const ReportTableData({
    required this.columns,
    required this.rows,
    this.title,
  });

  final String? title;
  final List<ReportColumn> columns;
  final List<ReportRow> rows;

  bool get hasTotals => columns.any((c) => c.total);

  /// 'TOTAL' in the first column, sums in the [ReportColumn.total] columns.
  List<Object> get totals => [
        for (var i = 0; i < columns.length; i++)
          if (i == 0)
            'TOTAL'
          else if (columns[i].total)
            rows.fold<num>(0, (s, r) => s + _num(r.cells[i]))
          else
            '',
      ];

  static num _num(Object v) => v is num ? v : 0;

  /// Same table for the PDF export (core/services/pdf).
  PdfTable toPdf() => PdfTable(
        title: title,
        headers: [for (final c in columns) c.label],
        rows: [
          for (final r in rows)
            [
              for (var i = 0; i < columns.length; i++)
                i == 0 && r.subtitle != null
                    ? '${columns[i].format(r.cells[i])}\n${r.subtitle}'
                    : columns[i].format(r.cells[i]),
            ],
        ],
        numberColumns: {
          for (var i = 0; i < columns.length; i++)
            if (columns[i].kind.isNumber) i,
        },
        totals: hasTotals ? [for (var i = 0; i < columns.length; i++) columns[i].format(totals[i])] : null,
      );

  ReportTableData withoutRow(String id) => ReportTableData(
        columns: columns,
        rows: rows.where((r) => r.id != id).toList(),
        title: title,
      );
}

class ReportMetric {
  const ReportMetric(this.label, this.value, {this.sub});

  final String label;
  final String value;
  final String? sub;
}

class ReportResult {
  const ReportResult({this.metricsTitle, this.metrics = const [], this.tables = const []});

  /// Shown above the metrics (Today: draw date).
  final String? metricsTitle;
  final List<ReportMetric> metrics;
  final List<ReportTableData> tables;

  bool get isEmpty => tables.every((t) => t.rows.isEmpty);

  List<PdfMetric> get pdfMetrics => [for (final m in metrics) PdfMetric(m.label, m.value)];
}