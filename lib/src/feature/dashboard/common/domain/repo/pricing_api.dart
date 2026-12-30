import 'package:management_app/import_bindings.dart';

/// Ticket price and DC endpoints shared by booking, settings and Set DC.
abstract final class PricingApi {
  static ApiClient get _api => ApiClient.instance;

  /// Price of [game] for [userId] (the signed-in user when null), or null
  /// when none is set. GET /game/lottery/price-view/.
  static Future<TicketPrice?> fetchPrice(Game game, {String? userId}) async {
    final me = AuthRepo.instance.currentUser;
    final id = userId ?? (me?.id.isNotEmpty ?? false ? me!.id : null);
    final data = await _api.get(ApiUris.lotteryPrice, query: {'game_id': game.apiId, if (id != null) 'user_id': id});
    final rows = data is Map<String, dynamic> ? data.list('results') : const <Map<String, dynamic>>[];
    // Without an id (login sent none) the caller's own row is found by username.
    bool isTarget(Map<String, dynamic> r) =>
        id != null ? r.str('user_id') == id : r.str('username') == me?.username;
    final row = rows.where((r) => isTarget(r) && r.str('game_id') == '${game.apiId}').firstOrNull;
    if (row == null) return null;
    return switch (row['price']) {
      // {"single_price": "10.00", "double_price": "20.00", "triple_price": "30.00"}
      final Map<String, dynamic> p => TicketPrice(
          single: p.decimal('single_price'),
          double: p.decimal('double_price'),
          triple: p.decimal('triple_price'),
        ),
      // Older servers: one price for every digit group.
      _ => TicketPrice(single: row.decimal('price'), double: row.decimal('price'), triple: row.decimal('price')),
    };
  }

  /// Creates or updates all three prices of [userId] for [game].
  /// POST /game/lottery/add-rate/.
  static Future<void> savePrice(Game game, {required String userId, required TicketPrice price}) =>
      _api.post(
        ApiUris.addLotteryRate,
        body: {
          'game_id': game.apiId,
          'user_id': _id(userId),
          'single_price': _money(price.single),
          'double_price': _money(price.double),
          'triple_price': _money(price.triple),
        },
      );

  static Future<void> saveDc(Game game, {required String userId, required GameDc dc}) => _api.post(
        ApiUris.setCommission,
        body: {'user_id': _id(userId), 'game_id': game.apiId, 'rates': dc.toApiRates()},
      );

  static String _money(num value) => value.toStringAsFixed(2);

  static Object _id(String id) => int.tryParse(id) ?? id;
}
