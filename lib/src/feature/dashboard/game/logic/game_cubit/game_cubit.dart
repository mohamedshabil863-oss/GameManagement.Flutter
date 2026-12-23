import 'package:management_app/import_bindings.dart';

part 'game_state.dart';
part 'game_cubit.freezed.dart';

/// Selected game + allotted games.
/// The selected game is kept only while the app is running: every app
/// start opens Choose Game first. Allotted games are cached so the list
/// shows at once (AppGate refreshes them from the logged-in user).
class GameCubit extends HydratedCubit<GameState> {
  GameCubit({GameRepo? repo})
      : _repo = repo ?? GameRepo.instance,
        super(const GameState());

  final GameRepo _repo;

  /// Call after login / me with the user's allotted games.
  void setAllotted(List<Game> games) {
    final keep = games.contains(state.selected) ? state.selected : null;
    emit(state.copyWith(allotted: games, selected: keep));
  }

  void select(Game game) {
    if (!state.visibleGames.contains(game)) return;
    emit(state.copyWith(selected: game));
  }

  Future<void> loadOverview() async {
    emit(state.copyWith(isLoading: true));
    try {
      final list = await _repo.fetchOverview();
      emit(state.copyWith(isLoading: false, overview: {for (final o in list) o.game: o}));
    } catch (e, s) {
      AppLogger.error(e, s);
      emit(state.copyWith(isLoading: false));
    }
  }

  /// Call on logout. (Named `reset` because HydratedCubit already has `clear()`.)
  Future<void> reset() async {
    emit(const GameState());
    await clear();
  }

  /// `selected` is not restored → Choose Game is shown on every app start.
  @override
  GameState? fromJson(Map<String, dynamic> json) {
    final allotted = (json['allotted'] as List<dynamic>? ?? const [])
        .map((e) => Game.fromCode(e as String?))
        .whereType<Game>()
        .toList();
    return GameState(allotted: allotted);
  }

  /// Only allotted games are saved; the selected game is not.
  @override
  Map<String, dynamic>? toJson(GameState state) => {
        'allotted': state.allotted.map((g) => g.code).toList(),
      };
}