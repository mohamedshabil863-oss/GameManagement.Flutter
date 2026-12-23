import 'package:management_app/import_bindings.dart';

/// Live session banner for the selected game, with the ticket count.
class SessionCard extends StatelessWidget {
  const SessionCard({super.key, required this.game, this.tickets});

  final Game game;
  final int? tickets;

  @override
  Widget build(BuildContext context) {
    return GradientCard(
      game: game,
      child: Padding(
        padding: EdgeInsets.all(16.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: StatusPill(
                      label: 'Live Session Active',
                      color: Colors.white,
                      background: Colors.transparent,
                      uppercase: true,
                    ),
                  ),
                ),
                if (tickets != null)
                  StatusPill(
                    label: '${tickets!.grouped} Tickets',
                    color: Colors.white,
                    background: Colors.white.withValues(alpha: 0.15),
                    showDot: false,
                    bordered: true,
                  ),
              ],
            ),
            AppStyles.spacing8.verticalSpace,
            Text(
              '${game.label} Draw Session',
              style: AppStyles.text18Px.w700.light,
            ),
          ],
        ),
      ),
    );
  }
}
