import 'package:management_app/import_bindings.dart';

/// Limits a parent sets for a child user in one game (Manage Admin, Manage
/// Dealer, Manage Sub Dealer).
///
/// - Ticket price: GET /game/lottery/price-view/, POST /game/lottery/add-rate/
/// - DC: POST /commision/set/commission/
/// - Booking number count: /game/booking-number-counts/list/ and /create/
/// - Block numbers: GET /game/blocked-numbers/, POST /game/block/booking-number/
// TODO(api): no sale limit endpoint yet, so sale limits stay on this device.
// DC has no read endpoint, so Set DC starts from the client's default DC.
class UserLimitsRepo {
  UserLimitsRepo._();
  static final UserLimitsRepo instance = UserLimitsRepo._();

  final Map<String, UserLimits> _store = {};

  String _key(String userId, Game game) => '${userId}_${game.code}';

  Future<UserLimits> fetch(String userId, Game game) async {
    final cached = _store[_key(userId, game)] ?? UserLimits(dc: GameDc.defaults);
    final (price, count, blocked) = await (
      PricingApi.fetchPrice(game, userId: userId),
      LimitsApi.fetchBookingCount(userId, game),
      LimitsApi.fetchBlockedNumbers(userId, game),
    ).wait;
    return _store[_key(userId, game)] = cached.copyWith(
      ticketPrice: price ?? const TicketPrice(),
      bookingCount: count ?? const BookingCount(),
      blockedNumbers: _merge(blocked, cached.blockedNumbers),
    );
  }

  Future<UserLimits> save(String userId, Game game, UserLimits limits) async {
    final previous = _store[_key(userId, game)];
    if (previous == null || !_samePrice(previous.ticketPrice, limits.ticketPrice)) {
      await PricingApi.savePrice(game, userId: userId, price: limits.ticketPrice);
    }
    if (previous == null || !_sameDc(previous.dc, limits.dc)) {
      await PricingApi.saveDc(game, userId: userId, dc: limits.dc);
    }
    if (previous == null || !previous.bookingCount.sameAs(limits.bookingCount)) {
      await LimitsApi.saveBookingCount(userId, game, limits.bookingCount);
    }
    await _saveBlocked(userId, game, previous?.blockedNumbers ?? const [], limits.blockedNumbers);
    _store[_key(userId, game)] = limits;
    return limits;
  }

  /// Posts each new or changed blocked number.
  Future<void> _saveBlocked(String userId, Game game, List<BlockedNumber> before, List<BlockedNumber> after) async {
    final kept = {for (final b in after) b.number};
    if (before.any((b) => !kept.contains(b.number))) {
      // TODO(api): no endpoint removes a blocked number yet.
      throw const AppException('Removing a blocked number is not available yet.');
    }
    final old = {for (final b in before) b.number: b};
    for (final blocked in after) {
      final prior = old[blocked.number];
      if (prior != null && prior.superLimit == blocked.superLimit && prior.boxLimit == blocked.boxLimit) continue;
      await LimitsApi.blockNumber(userId, game, blocked);
    }
  }

  /// Server entries first, then ones saved in this session that the
  /// server list does not return.
  static List<BlockedNumber> _merge(List<BlockedNumber> server, List<BlockedNumber> session) {
    final numbers = {for (final b in server) b.number};
    return [...server, for (final b in session) if (!numbers.contains(b.number)) b];
  }

  static bool _samePrice(TicketPrice a, TicketPrice b) =>
      a.single == b.single && a.double == b.double && a.triple == b.triple;

  static bool _sameDc(GameDc a, GameDc b) => DcRate.values.every((r) => a.amount(r) == b.amount(r));

  Future<List<SaleLimit>> fetchSaleLimits(List<ManagedUser> users) async {
    return [
      for (final u in users)
        for (final g in u.games)
          if (_store[_key(u.id, g)]?.saleLimit != null)
            SaleLimit(userId: u.id, username: u.username, game: g, amount: _store[_key(u.id, g)]!.saleLimit!),
    ];
  }
}