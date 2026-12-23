import 'package:management_app/import_bindings.dart';

/// The four games. [apiId] is the Game primary key on the server.
/// Colours come from AppColors; screens use game.light / game.dark / game.gradient.
enum Game {
  dr1(1, 'DR1', 'DR 1', 'Daily Draw', AppColors.dr1Light, AppColors.dr1Dark),
  kl(2, 'KL', 'KL', 'Kerala Special', AppColors.klLight, AppColors.klDark),
  dr6(3, 'DR6', 'DR 6', 'Draw Six', AppColors.dr6Light, AppColors.dr6Dark),
  dr8(4, 'DR8', 'DR 8', 'Draw Eight', AppColors.dr8Light, AppColors.dr8Dark);

  const Game(this.apiId, this.code, this.label, this.subtitle, this.light, this.dark);

  final int apiId;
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

  /// Accepts the server id (1, "1"), an object with an `id`, or a code.
  static Game? fromApi(Object? value) {
    final id = switch (value) {
      final int i => i,
      final String s => int.tryParse(s),
      final Map<String, dynamic> m => int.tryParse('${m['id'] ?? ''}'),
      _ => null,
    };
    if (id != null) {
      for (final game in Game.values) {
        if (game.apiId == id) return game;
      }
      return null;
    }
    return fromCode('$value');
  }

  static Game? fromCode(String? code) {
    for (final game in Game.values) {
      if (game.code == code) return game;
    }
    return null;
  }
}