import 'package:management_app/import_bindings.dart';

/// Game cards on the dashboard: the games allotted to the signed-in user.
// TODO(api): GET /game/list/ for live status (cutoff time, tickets today).
class GameRepo {
  GameRepo._();
  static final GameRepo instance = GameRepo._();

  Future<List<GameOverview>> fetchOverview() async {
    final games = AuthRepo.instance.currentUser?.games ?? const <Game>[];
    return [for (final game in games) GameOverview(game: game, info: game.subtitle)];
  }
}
