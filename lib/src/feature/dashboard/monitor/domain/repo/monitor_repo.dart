import 'package:management_app/import_bindings.dart';

/// Set Monitor values and the Live Monitor list.
///
/// API: POST /game/set-monitor/ (one call per changed category),
/// GET /game/monitor/.
// TODO(api): no endpoint reads the saved values back yet, so the Set Monitor
// screen shows what was saved in this session.
class MonitorRepo {
  MonitorRepo._();
  static final MonitorRepo instance = MonitorRepo._();

  final _api = ApiClient.instance;

  final _limits = <Game, MonitorLimits>{};

  Future<MonitorLimits> fetchLimits(Game game) async => _limits[game] ?? const MonitorLimits({});

  Future<MonitorLimits> saveLimits(Game game, MonitorLimits limits) async {
    final previous = _limits[game];
    for (final lsk in MonitorLimits.order) {
      final value = limits.of(lsk);
      // The server needs a count of at least 1.
      if (value <= 0 || previous?.of(lsk) == value) continue;
      await _api.post(
        ApiUris.setMonitor,
        body: {'game_id': game.apiId, 'category': lsk.apiValue, 'min_count': value},
      );
    }
    return _limits[game] = limits;
  }

  /// Today's numbers at or above their limit, highest count first.
  Future<List<MonitorEntry>> fetchLive(Game game, {LskFilter lsk = LskFilter.all}) async {
    final data = await _api.get(ApiUris.monitor, query: {'game_id': game.apiId});
    // With no limits saved the server answers {"detail": "..."} and no data.
    final rows = data is Map<String, dynamic> ? data.list('data') : const <Map<String, dynamic>>[];
    return [
      for (final row in rows)
        if (Lsk.fromApi(row.str('category').toUpperCase()) case final type? when lsk.includes(type))
          MonitorEntry(
            number: row.str('number'),
            lsk: type,
            count: row.integer('count'),
            limit: row.integer('threshold'),
          ),
    ]..sort((a, b) => b.count.compareTo(a.count));
  }

  // TODO(api): no clear endpoint yet.
  Future<void> clear(Game game) async =>
      throw const AppException('Clearing the monitor is not available yet.');
}
