import 'package:management_app/import_bindings.dart';

/// Ticket price and DC endpoints shared by booking, settings and Set DC.
abstract final class PricingApi {
  static ApiClient get _api => ApiClient.instance;

  /// Price of [game] for [userId] (the signed-in user when null), or null
  /// when none is set. The server keeps one price per user and game, so it
  /// fills all three digit groups.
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
    final price = row.decimal('price');
    return TicketPrice(single: price, double: price, triple: price);
  }

  /// Saves the price for [userId]; the server passes it down that user's tree.
  // TODO(api): the server takes one price; confirm which digit group it is.
  static Future<void> savePrice(Game game, {required String userId, required TicketPrice price}) =>
      _api.post(
        ApiUris.lotteryPrice,
        body: {'game_id': game.apiId, 'user_id': _id(userId), 'price': price.triple},
      );

  static Future<void> saveDc(Game game, {required String userId, required GameDc dc}) => _api.post(
        ApiUris.setCommission,
        body: {'user_id': _id(userId), 'game_id': game.apiId, 'rates': dc.toApiRates()},
      );

  static Object _id(String id) => int.tryParse(id) ?? id;
}
