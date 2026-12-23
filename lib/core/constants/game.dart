import 'package:management_app/import_bindings.dart';

/// The four games. `code` matches the backend value.
/// Colours come from AppColors; screens use game.light / game.dark / game.gradient.
enum Game {
  dr1('DR1', 'DR 1', 'Daily Draw', AppColors.dr1Light, AppColors.dr1Dark),
  kl('KL', 'KL', 'Kerala Special', AppColors.klLight, AppColors.klDark),
  dr6('DR6', 'DR 6', 'Draw Six', AppColors.dr6Light, AppColors.dr6Dark),
  dr8('DR8', 'DR 8', 'Draw Eight', AppColors.dr8Light, AppColors.dr8Dark);

  const Game(this.code, this.label, this.subtitle, this.light, this.dark);

  final String code;

  /// "DR 1"
  final String label;

  /// "Daily Draw" (Choose Game card)
  final String subtitle;
  final Color light;
  final Color dark;

  /// Session card, Choose Game card, top bar icon.
  LinearGradient get gradient => LinearGradient(
        colors: [light, dark],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );

  /// Soft background for icon tiles and chips.
  Color get tint => light.withValues(alpha: 0.12);

  /// Border for icon tiles.
  Color get tintBorder => light.withValues(alpha: 0.22);

  static Game? fromCode(String? code) {
    for (final game in Game.values) {
      if (game.code == code) return game;
    }
    return null;
  }
}