import 'package:management_app/import_bindings.dart';

/// 2×2 grid of game tiles. Only [allowed] games (parent's own) can be picked.
class GameAllotSelector extends StatelessWidget {
  const GameAllotSelector({
    super.key,
    required this.allowed,
    required this.selected,
    required this.onToggle,
    this.errorText,
  });

  final List<Game> allowed;
  final Set<Game> selected;
  final ValueChanged<Game> onToggle;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    const games = Game.values;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < games.length; i += 2)
          Padding(
            padding: EdgeInsets.only(bottom: 10.h),
            child: Row(
              children: [
                Expanded(child: _tile(games[i])),
                AppStyles.spacing10.horizontalSpace,
                Expanded(child: i + 1 < games.length ? _tile(games[i + 1]) : const SizedBox.shrink()),
              ],
            ),
          ),
        if (errorText != null)
          Padding(
            padding: EdgeInsets.only(left: 4.w),
            child: Text(
              errorText!,
              style: AppStyles.text12Px.w500.danger,
            ),
          ),
      ],
    );
  }

  Widget _tile(Game game) => _GameTile(
        game: game,
        enabled: allowed.contains(game),
        selected: selected.contains(game),
        onTap: () => onToggle(game),
      );
}

class _GameTile extends StatelessWidget {
  const _GameTile({required this.game, required this.enabled, required this.selected, required this.onTap});

  final Game game;
  final bool enabled;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(14.r);
    return Opacity(
      opacity: enabled ? 1 : 0.45,
      child: Material(
        color: selected ? game.light.withValues(alpha: 0.10) : AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: selected ? game.light : AppColors.borderNeutral, width: selected ? 1.5 : 1),
        ),
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: radius,
          child: SizedBox(
            height: 56.h,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 12.w),
              child: Row(
                children: [
                  GameIconTile(game: game, size: 32),
                  AppStyles.spacing10.horizontalSpace,
                  Expanded(
                    child: Text(
                      game.label,
                      style: AppStyles.text14Px.w700.dark,
                    ),
                  ),
                  Container(
                    width: 20.r,
                    height: 20.r,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: selected ? game.dark : AppColors.white,
                      border: Border.all(color: selected ? game.dark : AppColors.borderNeutral, width: 1.5),
                    ),
                    child: selected ? Icon(Icons.check_rounded, size: 13.r, color: Colors.white) : null,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
