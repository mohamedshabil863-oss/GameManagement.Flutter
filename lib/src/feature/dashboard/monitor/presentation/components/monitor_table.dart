import 'package:management_app/import_bindings.dart';

/// Live Monitor table: SL NO | NUMBER | LSK | COUNT + total footer.
class MonitorTable extends StatelessWidget {
  const MonitorTable({super.key, required this.entries, required this.color});

  final List<MonitorEntry> entries;
  final Color color;

  static const _cols = [
    TableCol('SL NO', flex: 3),
    TableCol('NUMBER', flex: 5),
    TableCol('LSK', flex: 4),
    TableCol('COUNT', flex: 4, align: TextAlign.end),
  ];

  @override
  Widget build(BuildContext context) {
    final total = entries.fold<int>(0, (s, e) => s + e.count);
    return AppTable(
      columns: _cols,
      emptyText: 'No number has reached its monitor value',
      children: [
        for (final (i, e) in entries.indexed)
          AppTableRow(
            columns: _cols,
            height: 52,
            cells: [
              Text('${i + 1}', style: AppTable.cellStyle()),
              Container(
                padding: EdgeInsets.symmetric(horizontal: AppStyles.spacing8.w, vertical: AppStyles.spacing4.h),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppStyles.radiusChip.r),
                ),
                child: Text(e.number, style: AppStyles.text14Px.w800.kcolor(color).copyWith(letterSpacing: 1)),
              ),
              StatusPill(label: e.lsk.label, color: AppColors.primary, showDot: false),
              Text(
                e.count.grouped,
                style: AppTable.cellStyle(bold: true, color: e.isOverLimit ? AppColors.danger : null),
              ),
            ],
          ),
        if (entries.isNotEmpty)
          AppTableRow(
            columns: _cols,
            height: 44,
            background: AppColors.tableHeader,
            cells: [
              Text('TOTAL', style: AppTable.cellStyle(bold: true)),
              Text('${entries.length} numbers', style: AppTable.cellStyle()),
              const SizedBox.shrink(),
              Text(total.grouped, style: AppTable.cellStyle(bold: true)),
            ],
          ),
      ],
    );
  }
}