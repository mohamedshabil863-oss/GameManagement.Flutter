import 'package:management_app/import_bindings.dart';

/// White row: tinted icon tile + title + chevron (Manage menu, Settings, My Profile).
class MenuRow extends StatelessWidget {
  const MenuRow({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.tint,
    this.color,
    this.trailing,
  });

  final IconData icon;
  final String title;

  /// Small grey line under the title.
  final String? subtitle;
  final VoidCallback? onTap;

  /// Icon tile background. Default: the selected game's tint.
  final Color? tint;

  /// Icon colour. Default: the selected game's colour.
  final Color? color;

  /// Replaces the chevron (e.g. a Switch).
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppStyles.radiusCard.r);
    return Material(
      color: AppColors.white,
      shape: RoundedRectangleBorder(borderRadius: radius, side: BorderSide(color: AppColors.border)),
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: SizedBox(
          height: 76.h,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: AppStyles.cardPadding.w),
            child: Row(
              children: [
                IconTile(icon: icon, tint: tint, color: color),
                AppStyles.spacing12.horizontalSpace,
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppStyles.text14Px.w600.kcolor(AppColors.textBody),
                      ),
                      if (subtitle != null) ...[
                        AppStyles.spacing2.verticalSpace,
                        Text(
                          subtitle!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppStyles.text12Px.w500.secondary,
                        ),
                      ],
                    ],
                  ),
                ),
                trailing ?? Icon(Icons.chevron_right_rounded, size: 20.r, color: AppColors.textSecondary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Tinted square with an icon (iconTileSize 44, radiusButton).
class IconTile extends StatelessWidget {
  const IconTile({
    super.key,
    required this.icon,
    this.tint,
    this.color,
    this.size = AppStyles.iconTileSize,
  });

  final IconData icon;

  /// Default: the selected game's tint.
  final Color? tint;

  /// Default: the selected game's colour.
  final Color? color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size.r,
      height: size.r,
      decoration: BoxDecoration(
        color: tint ?? AppColors.primaryTint,
        borderRadius: BorderRadius.circular((size * 0.27).r),
      ),
      child: Icon(icon, size: (size * 0.45).r, color: color ?? AppColors.primary),
    );
  }
}