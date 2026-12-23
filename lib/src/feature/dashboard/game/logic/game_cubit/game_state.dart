part of 'game_cubit.dart';

@freezed
abstract class GameState with _$GameState {
  const GameState._();

  const factory GameState({
    /// Currently selected game (applies to all game-specific screens).
    Game? selected,

    /// Games allotted to the logged-in user. Empty = not loaded yet.
    @Default(<Game>[]) List<Game> allotted,

    /// Live card info, keyed by game. Not cached.
    @Default(<Game, GameOverview>{}) Map<Game, GameOverview> overview,
    @Default(false) bool isLoading,
  }) = _GameState;

  bool get hasGame => selected != null;

  /// Games to show on Choose Game. Until login sends allotted games,
  /// all 4 are shown. The backend still blocks unallotted games.
  List<Game> get visibleGames => allotted.isEmpty ? Game.values : allotted;
}