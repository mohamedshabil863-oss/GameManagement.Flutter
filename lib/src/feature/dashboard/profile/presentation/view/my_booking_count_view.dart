import 'package:management_app/import_bindings.dart';

/// Read-only: booking count per category, grouped 3 / 2 / 1 digit.
class MyBookingCountView extends StatelessWidget {
  const MyBookingCountView({super.key});

  static const _cols = [
    TableCol('CATEGORY', flex: 6),
    TableCol('COUNT', flex: 4, align: TextAlign.end),
  ];

  Widget _section(String title, List<(String, int)> rows, int total) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionLabel(title),
        AppStyles.spacing8.verticalSpace,
        AppTable(
          columns: _cols,
          children: [
            for (final (label, value) in rows)
              AppTableRow(
                columns: _cols,
                height: 46,
                cells: [
                  Text(label, style: AppTable.cellStyle(bold: true)),
                  Text(value.grouped, style: AppTable.cellStyle()),
                ],
              ),
            AppTableRow(
              columns: _cols,
              height: 46,
              background: AppColors.tableHeader,
              cells: [
                Text('TOTAL', style: AppTable.cellStyle(bold: true)),
                Text(total.grouped, style: AppTable.cellStyle(bold: true)),
              ],
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return ProfilePage(
      title: 'My Booking Number Count',
      builder: (profile, limits) {
        final c = limits.bookingCount;
        return [
          _section('3 Digit Count', [('SUPER', c.superCount), ('BOX', c.box)], c.total3),
          AppStyles.spacing16.verticalSpace,
          _section('2 Digit Count', [('AB', c.ab), ('BC', c.bc), ('AC', c.ac)], c.total2),
          AppStyles.spacing16.verticalSpace,
          _section('1 Digit Count', [('A', c.a), ('B', c.b), ('C', c.c)], c.total1),
        ];
      },
    );
  }
}