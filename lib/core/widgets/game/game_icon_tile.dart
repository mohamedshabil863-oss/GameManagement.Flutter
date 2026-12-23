import 'package:management_app/import_bindings.dart';

/// Icon for each game (DR 1 ticket, KL leaf, DR 6 dice, DR 8 infinity).
extension GameIconX on Game {
  IconData get icon => switch (this) {
        Game.dr1 => Icons.confirmation_number_outlined,
        Game.kl => Icons.eco_outlined,
        Game.dr6 => Icons.casino_outlined,
        Game.dr8 => Icons.all_inclusive_rounded,
      };
}

enum GameIconStyle {
  /// Game gradient background (on white surfaces).
  gradient,

  /// Translucent white (on top of a gradient card).
  glass,
}

/// Square tile with the game icon. Used by top bar, cards, selectors.
class GameIconTile extends StatelessWidget {
  const GameIconTile({
    super.key,
    required this.game,
    this.size = 44,
    this.style = GameIconStyle.gradient,
    this.light,
    this.dark,
    this.shadow = false,
  });

  final Game game;
  final double size;
  final GameIconStyle style;

  /// Override colours (Set Game Color preview).
  final Color? light;
  final Color? dark;
  final bool shadow;

  @override
  Widget build(BuildContext context) {
    final l = light ?? game.light;
    final d = dark ?? game.dark;
    final radius = BorderRadius.circular((size * 0.27).r);

    return Container(
      width: size.r,
      height: size.r,
      decoration: style == GameIconStyle.gradient
          ? BoxDecoration(
              borderRadius: radius,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [l, d],
              ),
              boxShadow: shadow
                  ? [BoxShadow(color: d.withValues(alpha: 0.25), blurRadius: 8, offset: const Offset(0, 3))]
                  : null,
            )
          : BoxDecoration(
              borderRadius: radius,
              color: Colors.white.withValues(alpha: 0.18),
              border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
            ),
      child: Icon(game.icon, size: (size * 0.46).r, color: Colors.white),
    );
  }
}
