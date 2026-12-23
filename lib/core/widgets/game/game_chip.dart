import 'package:management_app/import_bindings.dart';

/// Small pill with the game name in the game's colour.
class GameChip extends StatelessWidget {
  const GameChip({super.key, required this.game});
  final Game game;

  @override
  Widget build(BuildContext context) {
    return StatusPill(
      label: game.label,
      color: game.dark,
      background: game.light.withValues(alpha: 0.15),
    );
  }
}
