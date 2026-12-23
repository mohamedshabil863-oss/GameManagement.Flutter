import 'package:management_app/import_bindings.dart';

/// In-memory data until the API is connected.
/// TODO(api): GET /games
class GameRepo {
  GameRepo._();
  static final GameRepo instance = GameRepo._();

  Future<List<GameOverview>> fetchOverview() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return const [
      GameOverview(game: Game.dr1, info: 'Cutoff in 00:14:22', tickets: 32490),
      GameOverview(game: Game.kl, badge: 'ACTIVE', info: 'Scheduled 15:00 IST'),
      GameOverview(game: Game.dr6, badge: 'READY', info: '6 Digit Matrix Mode'),
      GameOverview(game: Game.dr8, badge: 'ACTIVE', info: 'Auto-Reconciliation On'),
    ];
  }
}
