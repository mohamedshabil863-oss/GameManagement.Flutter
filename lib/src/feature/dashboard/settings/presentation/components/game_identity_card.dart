import 'package:management_app/import_bindings.dart';

/// Card: game icon + name + subtitle, and an Open / Closed pill.
class GameIdentityCard extends StatelessWidget {
  const GameIdentityCard({super.key, required this.game, this.bookingEnabled});

  final Game game;

  /// Null hides the status pill.
  final bool? bookingEnabled;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.all(12.r),
      child: Row(
        children: [
          GameIconTile(game: game, size: 40),
          AppStyles.spacing12.horizontalSpace,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  game.label,
                  style: AppStyles.text16Px.w800.dark,
                ),
                Text(
                  game.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppStyles.text12Px.w500.secondary,
                ),
              ],
            ),
          ),
          if (bookingEnabled != null)
            StatusPill(
              label: bookingEnabled! ? 'Open' : 'Closed',
              color: bookingEnabled! ? AppColors.success : AppColors.danger,
              large: true,
            ),
        ],
      ),
    );
  }
}
