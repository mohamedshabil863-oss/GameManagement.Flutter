import 'package:management_app/import_bindings.dart';

/// Result Type | Category | DC table, one colour per result type
///. Used by [DcTableEditor] and My DC (read-only).
class DcTable extends StatelessWidget {
  const DcTable({super.key, this.controllers, this.values});

  /// Editable: one controller per row.
  final Map<DcRate, TextEditingController>? controllers;

  /// Read-only values (when [controllers] is null).
  final GameDc? values;

  static const rowColors = {
    DcResultType.first: Color(0xFFC8E6C9), // green
    DcResultType.second: Color(0xFFB2DFDB), // teal
    DcResultType.third: Color(0xFFBBDEFB), // blue
    DcResultType.fourth: Color(0xFFD1C4E9), // purple
    DcResultType.fifth: Color(0xFFE1BEE7), // pink
    DcResultType.complimentary: Color(0xFFF1F5F9), // grey
  };

  static const _cols = [
    TableCol('Result Type', flex: 4),
    TableCol('Category', flex: 4),
    TableCol('DC', flex: 4, align: TextAlign.center),
  ];

  @override
  Widget build(BuildContext context) {
    return AppTable(
      columns: _cols,
      bordered: true,
      children: [for (final r in DcRate.values) _row(r)],
    );
  }

  Widget _row(DcRate r) {
    final color = rowColors[r.resultType]!;
    final ctrl = controllers?[r];
    final textStyle = AppStyles.text13Px.w600.kcolor(AppColors.textBody);

    Widget cell(Widget child, {required Color background, bool last = false, Alignment? align}) => Container(
          constraints: BoxConstraints(minHeight: 52.h),
          alignment: align ?? Alignment.centerLeft,
          padding: EdgeInsets.symmetric(horizontal: AppStyles.spacing8.w, vertical: AppStyles.spacing6.h),
          decoration: BoxDecoration(
            color: background,
            border: last ? null : const Border(right: AppTable.gridSide),
          ),
          child: child,
        );

    return Container(
      decoration: const BoxDecoration(border: Border(top: AppTable.gridSide)),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              flex: 4,
              child: cell(
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(r.resultType.label, style: textStyle.w700.kcolor(AppColors.textPrimary)),
                ),
                background: color,
              ),
            ),
            Expanded(
              flex: 4,
              child: cell(Text(r.category, style: textStyle), background: color),
            ),
            Expanded(
              flex: 4,
              child: cell(
                ctrl != null
                    ? TableNumberField(controller: ctrl, textAlign: TextAlign.start)
                    : Text('${values?.amount(r) ?? 0}', style: textStyle.w700),
                background: AppColors.white,
                last: true,
                align: ctrl != null ? Alignment.center : Alignment.centerLeft,
              ),
            ),
          ],
        ),
      ),
    );
  }
}