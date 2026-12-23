import 'package:management_app/import_bindings.dart';

/// LSK | NUMBER | COUNT | D.AMT | C.AMT | delete
class BookingTable extends StatelessWidget {
  const BookingTable({super.key, required this.entries, required this.onDelete});

  final List<BookingEntry> entries;
  final ValueChanged<BookingEntry> onDelete;

  static const _cols = [
    TableCol('LSK', flex: 7),
    TableCol('NUMBER', flex: 8),
    TableCol('COUNT', flex: 7),
    TableCol('D.AMT', flex: 9),
    TableCol('C.AMT', flex: 9),
  ];
  static const _trailing = 36.0;

  @override
  Widget build(BuildContext context) {
    return AppTable(
      columns: _cols,
      trailingWidth: _trailing,
      emptyText: 'No numbers added',
      children: [
        for (final e in entries.reversed) // newest first
          AppTableRow(
            columns: _cols,
            trailingWidth: _trailing,
            height: 44,
            cells: [
              Text(e.lsk.label, style: AppTable.cellStyle(bold: true)),
              Text(e.number, style: AppTable.cellStyle(bold: true).copyWith(letterSpacing: 1)),
              Text('${e.count}', style: AppTable.cellStyle()),
              Text(e.dAmount.grouped, style: AppTable.cellStyle()),
              Text(e.cAmount.grouped, style: AppTable.cellStyle()),
            ],
            trailing: IconButton(
              onPressed: () => onDelete(e),
              padding: EdgeInsets.zero,
              icon: Icon(Icons.close_rounded, size: 18.r, color: AppColors.danger),
            ),
          ),
      ],
    );
  }
}
