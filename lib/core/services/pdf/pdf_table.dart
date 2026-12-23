/// One table in an exported PDF (report or result).
class PdfTable {
  const PdfTable({
    required this.headers,
    required this.rows,
    this.title,
    this.numberColumns = const {},
    this.totals,
  });

  final String? title;
  final List<String> headers;

  /// Already formatted cell text, one list per row.
  final List<List<String>> rows;

  /// Column indexes aligned right (counts, amounts).
  final Set<int> numberColumns;

  /// Optional bold last row (TOTAL ...).
  final List<String>? totals;
}

/// A summary box at the top of the PDF (TOTAL BILLS, TOTAL D.AMT …).
class PdfMetric {
  const PdfMetric(this.label, this.value);

  final String label;
  final String value;
}