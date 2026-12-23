import 'package:management_app/import_bindings.dart';

/// Column definition for [AppTable] / [AppTableRow].
class TableCol {
  const TableCol(this.label, {this.flex = 1, this.align = TextAlign.start});

  final String label;
  final int flex;
  final TextAlign align;

  Alignment get alignment => switch (align) {
        TextAlign.center => Alignment.center,
        TextAlign.end || TextAlign.right => Alignment.centerRight,
        _ => Alignment.centerLeft,
      };
}

/// Table in a card: a header row followed by [children].
/// Children are usually [AppTableRow] and [AppTableGroup].
///
/// [bordered] draws a full grid: a line under every row and between every
/// column (reports). Pass the same value to the [AppTableRow]s inside.
class AppTable extends StatelessWidget {
  const AppTable({
    super.key,
    required this.columns,
    required this.children,
    this.trailingWidth = 0,
    this.emptyText,
    this.bordered = false,
  });

  final List<TableCol> columns;
  final List<Widget> children;

  /// Extra column at the end (delete / menu button). 0 = none.
  final double trailingWidth;

  /// Shown when [children] is empty.
  final String? emptyText;

  /// Full grid lines.
  final bool bordered;

  /// Line used by bordered tables.
  static const gridSide = BorderSide(color: AppColors.tableGrid);

  /// SL.NO / NUMBER / COUNT header style (small, so every column fits).
  static TextStyle headStyle() => AppStyles.text10Px.w700.secondary.copyWith(letterSpacing: 0.3);

  /// Cell text (small, so every column fits without horizontal scroll).
  static TextStyle cellStyle({bool bold = false, Color? color}) =>
      (bold ? AppStyles.text11Px.w800 : AppStyles.text11Px.w600)
          .kcolor(color ?? (bold ? AppColors.textPrimary : AppColors.textBody));

  /// Text cells shrink to fit their column instead of being cut ("…").
  /// Other cells (fields, pills, buttons) are returned as they are.
  static Widget fit(Widget cell, Alignment alignment) =>
      cell is Text ? FittedBox(fit: BoxFit.scaleDown, alignment: alignment, child: cell) : cell;

  @override
  Widget build(BuildContext context) {
    final headCells = [
      for (final c in columns) Text(c.label, style: headStyle(), textAlign: c.align),
    ];

    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: AppCard.decoration(borderColor: bordered ? AppColors.tableGrid : null),
      child: Column(
        children: [
          if (bordered)
            Container(
              color: AppColors.tableHeader,
              child: _GridRow(columns: columns, cells: headCells, trailingWidth: trailingWidth, minHeight: 42),
            )
          else
            Container(
              color: AppColors.tableHeader,
              padding: EdgeInsets.fromLTRB(
                AppStyles.spacing8.w,
                AppStyles.spacing10.h,
                trailingWidth > 0 ? 0 : AppStyles.spacing8.w,
                AppStyles.spacing10.h,
              ),
              child: Row(
                children: [
                  for (var i = 0; i < columns.length; i++)
                    Expanded(
                      flex: columns[i].flex,
                      child: Align(alignment: columns[i].alignment, child: fit(headCells[i], columns[i].alignment)),
                    ),
                  if (trailingWidth > 0) SizedBox(width: trailingWidth.w),
                ],
              ),
            ),
          if (children.isEmpty && emptyText != null)
            Container(
              width: double.infinity,
              alignment: Alignment.center,
              decoration: bordered ? const BoxDecoration(border: Border(top: gridSide)) : null,
              padding: EdgeInsets.symmetric(vertical: AppStyles.spacing24.h),
              child: Text(emptyText!, style: AppStyles.text13Px.w500.secondary),
            ),
          ...children,
        ],
      ),
    );
  }
}

/// One table row. [cells] line up with [columns].
/// [bordered]: grid lines (use inside a bordered [AppTable]).
class AppTableRow extends StatelessWidget {
  const AppTableRow({
    super.key,
    required this.columns,
    required this.cells,
    this.trailing,
    this.trailingWidth = 0,
    this.height = 54,
    this.background,
    this.bordered = false,
  });

  final List<TableCol> columns;
  final List<Widget> cells;
  final Widget? trailing;
  final double trailingWidth;
  final double height;
  final Color? background;
  final bool bordered;

  @override
  Widget build(BuildContext context) {
    if (bordered) {
      return Container(
        decoration: BoxDecoration(color: background, border: const Border(top: AppTable.gridSide)),
        child: _GridRow(
          columns: columns,
          cells: cells,
          trailing: trailing,
          trailingWidth: trailingWidth,
          minHeight: height,
        ),
      );
    }

    return Container(
      constraints: BoxConstraints(minHeight: height.h),
      padding: EdgeInsets.only(
        left: AppStyles.spacing8.w,
        right: trailingWidth > 0 ? 0 : AppStyles.spacing8.w,
      ),
      decoration: BoxDecoration(
        color: background,
        border: const Border(top: BorderSide(color: AppColors.borderNeutral)),
      ),
      child: Row(
        children: [
          for (var i = 0; i < cells.length; i++)
            Expanded(
              flex: columns[i].flex,
              child: Align(alignment: columns[i].alignment, child: AppTable.fit(cells[i], columns[i].alignment)),
            ),
          if (trailingWidth > 0) SizedBox(width: trailingWidth.w, child: trailing),
        ],
      ),
    );
  }
}

/// Row with a vertical line between every cell (bordered tables).
/// IntrinsicHeight makes every cell (and its line) as tall as the tallest one.
class _GridRow extends StatelessWidget {
  const _GridRow({
    required this.columns,
    required this.cells,
    required this.minHeight,
    this.trailing,
    this.trailingWidth = 0,
  });

  final List<TableCol> columns;
  final List<Widget> cells;
  final double minHeight;
  final Widget? trailing;
  final double trailingWidth;

  @override
  Widget build(BuildContext context) {
    final hasTrailing = trailingWidth > 0;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < cells.length; i++)
            Expanded(
              flex: columns[i].flex,
              child: Container(
                constraints: BoxConstraints(minHeight: minHeight.h),
                alignment: columns[i].alignment,
                padding: EdgeInsets.symmetric(horizontal: AppStyles.spacing4.w, vertical: AppStyles.spacing6.h),
                decoration: i < cells.length - 1 || hasTrailing
                    ? const BoxDecoration(border: Border(right: AppTable.gridSide))
                    : null,
                child: AppTable.fit(cells[i], columns[i].alignment),
              ),
            ),
          if (hasTrailing) SizedBox(width: trailingWidth.w, child: Center(child: trailing)),
        ],
      ),
    );
  }
}

/// Tinted group header inside a table ("FIRST PRIZE").
class AppTableGroup extends StatelessWidget {
  const AppTableGroup(this.label, {super.key});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppColors.primaryTint,
      padding: EdgeInsets.symmetric(horizontal: AppStyles.spacing12.w, vertical: AppStyles.spacing8.h),
      child: Text(label.toUpperCase(), style: AppStyles.text11Px.w800.primary.copyWith(letterSpacing: 0.8)),
    );
  }
}

/// Digits-only field sized for table cells (WordField.number, compact padding).
class TableNumberField extends StatelessWidget {
  const TableNumberField({
    super.key,
    required this.controller,
    this.textAlign = TextAlign.center,
    this.decimal = false,
  });

  final TextEditingController controller;
  final TextAlign textAlign;

  /// true = allows up to 2 decimals (prices).
  final bool decimal;

  @override
  Widget build(BuildContext context) {
    final padding = EdgeInsets.symmetric(horizontal: AppStyles.spacing8.w, vertical: AppStyles.spacing10.h);
    return decimal
        ? WordField.decimal(
            controller: controller,
            hintText: '0',
            textAlign: textAlign,
            textInputAction: TextInputAction.next,
            contentPadding: padding,
          )
        : WordField.number(
            controller: controller,
            hintText: '0',
            textAlign: textAlign,
            textInputAction: TextInputAction.next,
            contentPadding: padding,
          );
  }
}