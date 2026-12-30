import 'package:management_app/import_bindings.dart';

/// Booking number count and blocked number endpoints used by the Manage
/// Admin / Dealer / Sub Dealer limit screens and My Profile.
abstract final class LimitsApi {
  static ApiClient get _api => ApiClient.instance;

  /// Count limits of [userId] for [game]:
  /// GET /game/booking-number-counts/list/?user_id&game_id.
  /// Null when nothing is set. A record without a user is the server's
  /// global default and is used when the user has none of their own.
  static Future<BookingCount?> fetchBookingCount(String userId, Game game) async {
    final data = await _countsCall((base) => _api.get('${base}list/', query: {'user_id': userId, 'game_id': game.apiId}));
    final rows = [
      for (final row in data is List ? data : const [])
        if (row is Map<String, dynamic> && row.str('game') == '${game.apiId}') row,
    ];
    final own = rows.where((r) => r.str('user') == userId).firstOrNull;
    final fallback = rows.where((r) => r['user'] == null).firstOrNull;
    final row = own ?? fallback;
    return row == null ? null : BookingCount.fromServer(row);
  }

  /// POST /game/booking-number-counts/create/ (create or update).
  static Future<void> saveBookingCount(String userId, Game game, BookingCount count) => _countsCall(
        (base) => _api.post(
          '${base}create/',
          body: {
            'user': _id(userId),
            'game': game.apiId,
            ...count.toServer(),
            // TODO(client): should a parent's counts also overwrite the whole downline?
            'propagate_to_downline': false,
          },
        ),
      );

  /// Blocked numbers of [userId] in [game]. GET /game/blocked-numbers/ is
  /// documented to return only the caller's own entries, so a child's list
  /// may come back empty.
  static Future<List<BlockedNumber>> fetchBlockedNumbers(String userId, Game game) async {
    final data = await _api.get(ApiUris.blockedNumbers);
    return [
      for (final row in data is List ? data : const [])
        if (row is Map<String, dynamic> && row.str('user') == userId && row.str('game') == '${game.apiId}')
          BlockedNumber(
            number: row.str('number'),
            superLimit: row.integer('super_limit'),
            boxLimit: row.integer('box_limit'),
          ),
    ];
  }

  /// POST /game/block/booking-number/.
  static Future<void> blockNumber(String userId, Game game, BlockedNumber blocked) => _api.post(
        ApiUris.blockNumber,
        body: {
          'user': _id(userId),
          'game': game.apiId,
          'number': blocked.number,
          'super_limit': blocked.superLimit,
          'box_limit': blocked.boxLimit,
        },
      );

  /// Runs [call] on the first booking-count base path the server knows.
  static Future<dynamic> _countsCall(Future<dynamic> Function(String base) call) async {
    BackendException? notFound;
    for (final base in ApiUris.bookingCountPaths) {
      try {
        return await call(base);
      } on BackendException catch (e) {
        if (e.statusCode != 404) rethrow;
        notFound ??= e;
      }
    }
    throw notFound!;
  }

  static Object _id(String id) => int.tryParse(id) ?? id;
}
