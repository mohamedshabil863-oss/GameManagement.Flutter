import 'package:management_app/import_bindings.dart';

/// Read-only: ticket price per digit type for the selected game.
class MyTicketPriceView extends StatelessWidget {
  const MyTicketPriceView({super.key});

  static const _cols = [
    TableCol('TYPE', flex: 6),
    TableCol('PRICE', flex: 4, align: TextAlign.end),
  ];

  @override
  Widget build(BuildContext context) {
    return ProfilePage(
      title: 'My Ticket Price',
      builder: (profile, limits) {
        final p = limits.ticketPrice;
        final rows = [('Single No', '1 Digit', p.single), ('2 Digit No', 'AB / BC / AC', p.double), ('3 Digit No', 'SUPER / BOX', p.triple)];
        final game = context.read<ProfileCubit>().state.game;
        return [
          AppTable(
            columns: _cols,
            children: [
              for (final (title, sub, price) in rows)
                AppTableRow(
                  columns: _cols,
                  height: 64,
                  cells: [
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: AppTable.cellStyle(bold: true)),
                        Text(sub, style: AppStyles.text11Px.w500.secondary),
                      ],
                    ),
                    Text(price.rupee, style: AppStyles.text16Px.w800.kcolor(game.dark)),
                  ],
                ),
            ],
          ),
          AppStyles.spacing16.verticalSpace,
          AppCard(
            child: Row(
              children: [
                GameIconTile(game: game),
                AppStyles.spacing12.horizontalSpace,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(game.label, style: AppStyles.text16Px.w800.dark),
                      Text(game.subtitle, style: AppStyles.text12Px.w500.secondary),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ];
      },
    );
  }
}