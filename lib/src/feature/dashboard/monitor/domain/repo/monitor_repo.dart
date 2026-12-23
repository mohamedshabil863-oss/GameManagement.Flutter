import 'package:management_app/import_bindings.dart';

/// Set Monitor values and the Live Monitor list.
///
/// API: POST /game/set-monitor/ (one call per category), GET /game/monitor/.
/// There is no read endpoint for the saved values yet, so the last saved
/// values are kept for the session.
class MonitorRepo {
  MonitorRepo._();
  static final MonitorRepo instance = MonitorRepo._();

  final _api = ApiClient.instance;

  final _limits = <Game, MonitorLimits>{};
  final _cleared = <Game, DateTime>{};
  final _random = Random();

  Future<void> _delay() => Future<void>.delayed(const Duration(milliseconds: 350));

  Future<MonitorLimits> fetchLimits(Game game) async {
    await _delay();
    return _limits[game] ??
        const MonitorLimits({
          Lsk.superNo: 50, Lsk.box: 50,
          Lsk.ab: 100, Lsk.bc: 100, Lsk.ac: 100,
          Lsk.a: 500, Lsk.b: 500, Lsk.c: 500,
        });
  }

  Future<MonitorLimits> saveLimits(Game game, MonitorLimits limits) async {
    if (!_api.isConfigured) {
      await _delay();
      return _limits[game] = limits;
    }

    final previous = _limits[game];
    for (final lsk in MonitorLimits.order) {
      final value = limits.of(lsk);
      if (value <= 0 || previous?.of(lsk) == value) continue;
      await _api.post(
        ApiUris.setMonitor,
        body: {'game_id': game.apiId, 'category': lsk.apiValue, 'min_count': value},
      );
    }
    return _limits[game] = limits;
  }

  /// Numbers at or above their limit, highest count first.
  Future<List<MonitorEntry>> fetchLive(Game game, {LskFilter lsk = LskFilter.all}) async {
    if (_api.isConfigured) return _fetchLiveFromServer(game, lsk);

    await _delay();
    final cleared = _cleared[game];
    if (cleared != null && DateTime.now().difference(cleared).inMinutes < 1) return const [];

    final limits = await fetchLimits(game);
    final lsks = MonitorLimits.order.where(lsk.includes).toList();
    final list = <MonitorEntry>[];
    for (final l in lsks) {
      for (var i = 0; i < 1 + _random.nextInt(2); i++) {
        final limit = limits.of(l);
        list.add(MonitorEntry(
          number: List.generate(l.digits, (_) => _random.nextInt(10)).join(),
          lsk: l,
          count: limit + _random.nextInt(limit),
          limit: limit,
        ));
      }
    }
    return list..sort((a, b) => b.count.compareTo(a.count));
  }

  Future<List<MonitorEntry>> _fetchLiveFromServer(Game game, LskFilter filter) async {
    final data = await _api.get(ApiUris.monitor, query: {'game_id': game.apiId});
    final rows = data is Map<String, dynamic> ? data.list('data') : const <Map<String, dynamic>>[];
    return [
      for (final row in rows)
        if (Lsk.fromApi(row.str('category').toUpperCase()) case final lsk? when filter.includes(lsk))
          MonitorEntry(
            number: row.str('number'),
            lsk: lsk,
            count: row.integer('count'),
            limit: row.integer('threshold'),
          ),
    ]..sort((a, b) => b.count.compareTo(a.count));
  }

  Future<void> clear(Game game) async {
    // TODO(api): no clear endpoint yet.
    if (_api.isConfigured) throw const AppException('Clearing the monitor is not available yet.');
    await _delay();
    _cleared[game] = DateTime.now();
  }
}