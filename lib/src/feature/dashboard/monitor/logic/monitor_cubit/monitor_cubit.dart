import 'package:management_app/import_bindings.dart';

part 'monitor_state.dart';
part 'monitor_cubit.freezed.dart';

/// Set Monitor (Master) and Live Monitor (Master, Admin).
class MonitorCubit extends Cubit<MonitorState> {
  MonitorCubit({required Game game, MonitorRepo? repo})
      : _repo = repo ?? MonitorRepo.instance,
        super(MonitorState(game: game));

  final MonitorRepo _repo;
  Timer? _timer;

  /// Live Monitor refreshes itself every 30 seconds.
  static const refreshEvery = Duration(seconds: 30);

  // Set monitor

  Future<void> loadLimits() async {
    emit(state.copyWith(isLoading: true, error: null));
    try {
      final limits = await _repo.fetchLimits(state.game);
      if (!isClosed) emit(state.copyWith(isLoading: false, limits: limits));
    } catch (e, s) {
      AppLogger.error(e, s);
      if (!isClosed) emit(state.copyWith(isLoading: false, error: 'Could not load monitor values'));
    }
  }

  /// [values] = text from each row. Returns an error message or null.
  Future<String?> saveLimits(Map<Lsk, String> values) async {
    for (final v in values.values) {
      if (MonitorLimits.validate(v) != null) return 'Fix the highlighted values';
    }
    final limits = MonitorLimits({for (final e in values.entries) e.key: int.parse(e.value.trim())});

    emit(state.copyWith(isSaving: true));
    try {
      final saved = await _repo.saveLimits(state.game, limits);
      if (isClosed) return null;
      emit(state.copyWith(isSaving: false, limits: saved));
      return null;
    } catch (e, s) {
      AppLogger.error(e, s);
      if (!isClosed) emit(state.copyWith(isSaving: false));
      return 'Could not save monitor values';
    }
  }

  // Live monitor

  Future<void> startLive() async {
    await loadLive();
    _timer?.cancel();
    _timer = Timer.periodic(refreshEvery, (_) => loadLive(silent: true));
  }

  /// [silent]: background refresh, keeps the current rows on screen.
  Future<void> loadLive({bool silent = false}) async {
    if (!silent) emit(state.copyWith(isLoading: true, error: null));
    try {
      final entries = await _repo.fetchLive(state.game, lsk: state.lsk);
      if (isClosed) return;
      emit(state.copyWith(isLoading: false, entries: entries, updatedAt: DateTime.now(), error: null));
    } catch (e, s) {
      AppLogger.error(e, s);
      if (!isClosed && !silent) emit(state.copyWith(isLoading: false, error: 'Could not load monitor'));
    }
  }

   void setLsk(LskFilter lsk) => emit(state.copyWith(lsk: lsk));

  Future<void> resetFilter() async {
    emit(state.copyWith(lsk: LskFilter.all));
    await loadLive();
  }

  /// Returns an error message or null.
  Future<String?> clear() async {
    try {
      await _repo.clear(state.game);
      await loadLive();
      return null;
    } catch (e, s) {
      AppLogger.error(e, s);
      return 'Could not clear the monitor';
    }
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}