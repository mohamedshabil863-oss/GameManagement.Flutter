import 'package:management_app/import_bindings.dart';

/// Game icon + name on the left, GAMES button on the right.
class DashboardTopBar extends StatelessWidget {
  const DashboardTopBar({super.key, required this.game, required this.onGames});

  final Game game;
  final VoidCallback onGames;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 65.h,
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          GameIconTile(game: game, size: 36, shadow: true),
          AppStyles.spacing10.horizontalSpace,
          Text(
            game.label,
            style: AppStyles.text18Px.w800.dark,
          ),
          const Spacer(),
          Button.outlined(
            title: 'GAMES',
            icon: Icons.grid_view_rounded,
            color: game.dark,
            width: 96.w,
            height: 32.h,
            style: AppStyles.text12Px.w700.kcolor(game.dark).copyWith(letterSpacing: 0.4),
            onTap: onGames,
          ),
        ],
      ),
    );
  }
}
