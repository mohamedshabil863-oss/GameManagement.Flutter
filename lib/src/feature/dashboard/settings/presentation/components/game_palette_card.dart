import 'package:management_app/import_bindings.dart';

/// One game row on Set Game Color: gradient emblem + name + subtitle + swatch.
class GamePaletteCard extends StatelessWidget {
  const GamePaletteCard({
    super.key,
    required this.game,
    required this.palette,
    required this.isActive,
    required this.onTap,
  });

  final Game game;
  final GamePalette palette;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppStyles.radiusCard.r);
    return Material(
      color: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: isActive ? palette.dark : AppColors.border, width: isActive ? 2 : 1),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: SizedBox(
          height: 80.h,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Row(
              children: [
                GameIconTile(game: game, size: 48, light: palette.light, dark: palette.dark),
                AppStyles.spacing12.horizontalSpace,
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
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
                _Swatch(palette: palette, size: 28),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({required this.palette, required this.size, this.selected = false});
  final GamePalette palette;
  final double size;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size.r,
      height: size.r,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: palette.gradient,
        border: Border.all(color: selected ? AppColors.textPrimary : AppColors.white, width: 3),
        boxShadow: const [BoxShadow(color: AppColors.shadowBlack, blurRadius: 6)],
      ),
      child: selected ? Icon(Icons.check_rounded, size: 18.r, color: Colors.white) : null,
    );
  }
}

/// 12 preset shades in a 6-column grid.
class ColorPresetGrid extends StatelessWidget {
  const ColorPresetGrid({super.key, required this.selected, required this.onSelect});

  final GamePalette selected;
  final ValueChanged<GamePalette> onSelect;

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 6,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12.h,
      crossAxisSpacing: 12.w,
      children: [
        for (final p in GamePalette.presets)
          GestureDetector(
            onTap: () => onSelect(p),
            child: _Swatch(palette: p, size: 44, selected: p.sameAs(selected)),
          ),
      ],
    );
  }
}
