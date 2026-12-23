import 'package:management_app/import_bindings.dart';

/// Full-width gradient card at the bottom of the dashboard.
class ChooseGameCard extends StatelessWidget {
  const ChooseGameCard({super.key, required this.game, required this.onTap});

  final Game game;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GradientCard(
      game: game,
      onTap: onTap,
      child: SizedBox(
        height: 78.h,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Row(
            children: [
              GameIconTile(game: game, style: GameIconStyle.glass),
              AppStyles.spacing12.horizontalSpace,
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Choose Game',
                      style: AppStyles.text16Px.w700.light,
                    ),
                    AppStyles.spacing2.verticalSpace,
                    Text(
                      'Switch active lottery game (Return to selection)',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppStyles.text12Px.w500.kcolor(Colors.white.withValues(alpha: 0.85)),
                    ),
                  ],
                ),
              ),
              AppStyles.spacing8.horizontalSpace,
              const ArrowCircle(size: 36),
            ],
          ),
        ),
      ),
    );
  }
}
