import 'package:management_app/import_bindings.dart';

/// White tile: icon square in the game's exact colours + label + chevron.
class FeatureTile extends StatelessWidget {
  const FeatureTile({super.key, required this.feature, required this.onTap});

  /// A little smaller than the default IconTile (44).
  static const double _iconTileSize = 38;

  final AppFeature feature;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppStyles.radiusCard.r);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: AppStyles.cardShadow,
      ),
      child: Material(
        color: AppColors.white,
        shape: RoundedRectangleBorder(borderRadius: radius, side: BorderSide(color: AppColors.border)),
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: SizedBox(
            height: 65.h,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 12.w),
              child: Row(
                children: [
                  _GameIcon(icon: feature.icon, size: _iconTileSize),
                  AppStyles.spacing12.horizontalSpace,
                  Expanded(
                    child: Text(
                      feature.label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppStyles.text14Px.w600.kcolor(AppColors.textBody).copyWith(height: 1.25),
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, size: 18.r, color: AppColors.textSecondary),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Icon square filled with the selected game's own gradient
/// (game.light → game.dark, same as the game card), white icon.
class _GameIcon extends StatelessWidget {
  const _GameIcon({required this.icon, required this.size});

  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size.r,
      height: size.r,
      decoration: BoxDecoration(
        // AppPalette: primaryLight = game.light, primary = game.dark.
        gradient: LinearGradient(
          colors: [AppColors.primaryLight, AppColors.primary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular((size * 0.27).r),
      ),
      child: Icon(icon, size: (size * 0.45).r, color: AppColors.textInverse),
    );
  }
}