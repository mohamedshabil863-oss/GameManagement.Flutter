import 'package:management_app/import_bindings.dart';

/// Read-only: restricted numbers with SUPER / BOX limits.
class MyBlockNumbersView extends StatelessWidget {
  const MyBlockNumbersView({super.key});

  static const _cols = [
    TableCol('NUMBER', flex: 4),
    TableCol('SUPER', flex: 3, align: TextAlign.center),
    TableCol('BOX', flex: 3, align: TextAlign.center),
  ];

  Widget _limit(int value) => value == 0
      ? const StatusPill(label: 'Blocked', color: AppColors.danger, showDot: false)
      : Text(value.grouped, style: AppTable.cellStyle());

  @override
  Widget build(BuildContext context) {
    return ProfilePage(
      title: 'My Block Numbers',
      builder: (profile, limits) => [
        SectionLabel('${profile.parentLabel} Restricted Numbers'),
        AppStyles.spacing8.verticalSpace,
        AppTable(
          columns: _cols,
          emptyText: 'No blocked numbers',
          children: [
            for (final b in limits.blockedNumbers)
              AppTableRow(
                columns: _cols,
                height: 46,
                cells: [
                  Text(b.number, style: AppTable.cellStyle(bold: true).copyWith(letterSpacing: 1.5)),
                  _limit(b.superLimit),
                  _limit(b.boxLimit),
                ],
              ),
          ],
        ),
      ],
    );
  }
}