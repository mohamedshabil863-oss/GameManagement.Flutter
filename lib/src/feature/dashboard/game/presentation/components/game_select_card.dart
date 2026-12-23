import 'package:management_app/import_bindings.dart';

/// Choose Game card: emblem, title + badge, subtitle, arrow, bottom info strip.
class GameSelectCard extends StatelessWidget {
  const GameSelectCard({super.key, required this.game, required this.onTap, this.overview});

  final Game game;
  final GameOverview? overview;
  final VoidCallback onTap;

  static IconData _watermark(Game game) => switch (game) {
        Game.dr1 => Icons.star_rounded,
        Game.kl => Icons.circle,
        Game.dr6 => Icons.hexagon_rounded,
        Game.dr8 => Icons.bubble_chart_rounded,
      };

  @override
  Widget build(BuildContext context) {
    final o = overview;
    return GradientCard(
      game: game,
      onTap: onTap,
      decoration: Positioned(
        right: -14.w,
        top: 10.h,
        child: Icon(_watermark(game), size: 128.r, color: Colors.white.withValues(alpha: 0.10)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 12.h),
            child: Row(
              children: [
                GameIconTile(game: game, size: 48, style: GameIconStyle.glass),
                AppStyles.spacing14.horizontalSpace,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Text(
                            game.label,
                            style: AppStyles.text24Px.w800.light.copyWith(height: 1.25),
                          ),
                          if (o?.badge != null) ...[
                            AppStyles.spacing8.horizontalSpace,
                            StatusPill(
                              label: o!.badge!,
                              color: Colors.white,
                              background: Colors.white.withValues(alpha: 0.22),
                              showDot: false,
                              uppercase: true,
                            ),
                          ],
                        ],
                      ),
                      AppStyles.spacing4.verticalSpace,
                      Text(
                        game.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppStyles.text14Px.w500.kcolor(Colors.white.withValues(alpha: 0.92)),
                      ),
                    ],
                  ),
                ),
                const ArrowCircle(),
              ],
            ),
          ),
          Container(
            height: 42.h,
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.10),
              border: Border(top: BorderSide(color: Colors.white.withValues(alpha: 0.12))),
            ),
            child: Row(
              children: [
                Container(
                  width: 6.r,
                  height: 6.r,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: 0.9)),
                ),
                AppStyles.spacing6.horizontalSpace,
                Expanded(
                  child: Text(
                    o?.info ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppStyles.text12Px.w500.kcolor(Colors.white.withValues(alpha: 0.92)),
                  ),
                ),
                if (o?.tickets != null)
                  Text(
                    '${o!.tickets!.grouped} Tickets',
                    style: AppStyles.text16Px.w700.light,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
