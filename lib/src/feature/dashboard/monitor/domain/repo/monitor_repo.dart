import 'package:management_app/import_bindings.dart';

/// In-memory data until the API is connected.
/// TODO(api): GET/PUT /monitor/limits?game=, GET /monitor/live?game=&lsk=,
/// DELETE /monitor/live?game= (Master only).
/// The server must aggregate bookings of the whole hierarchy below the caller.
class MonitorRepo {
  MonitorRepo._();
  static final MonitorRepo instance = MonitorRepo._();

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
    await _delay();
    return _limits[game] = limits;
  }

  /// Numbers at or above their limit, highest count first.
  /// Numbers at or above their limit, highest count first.
  Future<List<MonitorEntry>> fetchLive(Game game, {LskFilter lsk = LskFilter.all}) async {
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

  Future<void> clear(Game game) async {
    await _delay();
    _cleared[game] = DateTime.now();
  }
}