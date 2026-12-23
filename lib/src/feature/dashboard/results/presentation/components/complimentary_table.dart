import 'package:management_app/import_bindings.dart';

/// Add Result: SL.NO | COMPLEMENTARY PRICE | NUMBER (editable).
class ComplimentaryTable extends StatelessWidget {
  const ComplimentaryTable({super.key, required this.controllers});

  final List<TextEditingController> controllers;

  static const _cols = [
    TableCol('SL.NO', flex: 3, align: TextAlign.center),
    TableCol('COMPLEMENTARY PRICE', flex: 9),
    TableCol('NUMBER', flex: 5, align: TextAlign.center),
  ];

  @override
  Widget build(BuildContext context) {
    return AppTable(
      columns: _cols,
      children: [
        for (var i = 0; i < controllers.length; i++)
          AppTableRow(
            columns: _cols,
            height: 52,
            cells: [
              Text('${i + 1}', style: AppTable.cellStyle()),
              Text('Complementary ${i + 1}', style: AppTable.cellStyle(bold: true)),
              Padding(
                padding: EdgeInsets.symmetric(vertical: AppStyles.spacing4.h),
                child: TableNumberField(controller: controllers[i]),
              ),
            ],
          ),
      ],
    );
  }
}