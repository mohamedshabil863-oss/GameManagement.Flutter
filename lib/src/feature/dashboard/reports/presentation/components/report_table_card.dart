import 'package:management_app/import_bindings.dart';

/// One report table with a bold TOTAL row. All columns fit the screen width
/// (small text that shrinks to fit, no horizontal scroll).
/// Long tables show [pageSize] rows at a time ("Show more"), so a
/// 31-day × 12-member report does not build 372 rows at once.
class ReportTableCard extends StatefulWidget {
  const ReportTableCard({super.key, required this.table, this.onDelete});

  final ReportTableData table;

  /// Shows a row menu with Delete (Last Sale).
  final ValueChanged<ReportRow>? onDelete;

  static const pageSize = 50;

  @override
  State<ReportTableCard> createState() => _ReportTableCardState();
}

class _ReportTableCardState extends State<ReportTableCard> {
  static const _menuWidth = 36.0;

  int _visible = ReportTableCard.pageSize;

  ReportTableData get table => widget.table;
  ValueChanged<ReportRow>? get onDelete => widget.onDelete;

  @override
  void didUpdateWidget(ReportTableCard old) {
    super.didUpdateWidget(old);
    // New report loaded → start from the first page again.
    if (old.table != widget.table) _visible = ReportTableCard.pageSize;
  }

  @override
  Widget build(BuildContext context) {
    final rows = table.rows.take(_visible).toList();
    final hidden = table.rows.length - rows.length;
    final cols = [for (final c in table.columns) TableCol(c.label, flex: c.flex, align: c.align)];
    final trailing = onDelete == null ? 0.0 : _menuWidth;

    final body = AppTable(
      columns: cols,
      trailingWidth: trailing,
      emptyText: 'No data found',
      bordered: true,
      children: [
        for (final r in rows)
          AppTableRow(
            columns: cols,
            trailingWidth: trailing,
            height: 46,
            bordered: true,
            cells: [for (var i = 0; i < cols.length; i++) _cell(r, i)],
            trailing: onDelete == null || r.id == null ? null : _RowMenu(onDelete: () => onDelete!(r)),
          ),
        if (hidden > 0)
          _ShowMoreRow(
            hidden: hidden,
            onTap: () => setState(() => _visible += ReportTableCard.pageSize),
          ),
        // Totals always cover all rows, not only the visible ones.
        if (table.hasTotals && table.rows.isNotEmpty)
          AppTableRow(
            columns: cols,
            trailingWidth: trailing,
            height: 46,
            bordered: true,
            background: AppColors.tableHeader,
            cells: [
              for (var i = 0; i < cols.length; i++)
                _text(table.columns[i], table.totals[i], bold: true),
            ],
          ),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (table.title != null) ...[
          SectionLabel(table.title!),
          AppStyles.spacing8.verticalSpace,
        ],
        body,
      ],
    );
  }

  Widget _cell(ReportRow r, int i) {
    final text = _text(table.columns[i], r.cells[i], bold: i == 0);
    if (i != 0 || r.subtitle == null) return text;
    // Two lines (ticket + customer): each line shrinks to fit the column.
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: text),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(r.subtitle!, style: AppStyles.text10Px.w500.secondary, maxLines: 1),
        ),
      ],
    );
  }

  Widget _text(ReportColumn col, Object value, {bool bold = false}) {
    var style = AppTable.cellStyle(bold: bold);
    if (col.kind == CellKind.balance && value is num) style = style.balance(value);
    return Text(
      col.format(value),
      style: style,
      textAlign: col.align,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}

/// "Show 50 more  (322 left)" inside the table.
class _ShowMoreRow extends StatelessWidget {
  const _ShowMoreRow({required this.hidden, required this.onTap});

  final int hidden;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final next = min(hidden, ReportTableCard.pageSize);
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(border: Border(top: AppTable.gridSide)),
      child: TextButton.icon(
        onPressed: onTap,
        icon: Icon(Icons.expand_more_rounded, size: 18.r, color: AppColors.primary),
        label: Text('Show $next more  ($hidden left)', style: AppStyles.text13Px.w700.primary),
      ),
    );
  }
}

class _RowMenu extends StatelessWidget {
  const _RowMenu({required this.onDelete});
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<int>(
      padding: EdgeInsets.zero,
      icon: Icon(Icons.more_vert_rounded, size: 18.r, color: AppColors.textSecondary),
      onSelected: (_) => onDelete(),
      itemBuilder: (_) => [
        PopupMenuItem<int>(
          value: 0,
          child: Text('Delete', style: AppStyles.text14Px.w600.danger),
        ),
      ],
    );
  }
}