import 'package:management_app/import_bindings.dart';

/// Limits a parent sets for a child user in one game.
///
/// With the API configured, ticket price (GET/POST /game/lottery/price-view/)
/// and DC (POST /commision/set/commission/) go to the server.
/// TODO(api): booking count, block numbers and sale limit have no
/// endpoints yet and stay on this device.
class UserLimitsRepo {
  UserLimitsRepo._();
  static final UserLimitsRepo instance = UserLimitsRepo._();

  final _api = ApiClient.instance;

  final Map<String, UserLimits> _store = {};
  bool _seeded = false;

  String _key(String userId, Game game) => '${userId}_${game.code}';

  Future<void> _delay() => Future<void>.delayed(const Duration(milliseconds: 300));

  UserLimits _defaults() => UserLimits(
        ticketPrice: const TicketPrice(single: 12, double: 10, triple: 10),
        dc: GameDc.defaults,
        bookingCount: const BookingCount(
          superCount: 100, box: 100,
          ab: 500, bc: 500, ac: 500,
          a: 5000, b: 5000, c: 5000,
        ),
        blockedNumbers: [
          for (var d = 0; d <= 9; d++) BlockedNumber(number: '$d$d$d', superLimit: 5, boxLimit: 5),
        ],
      );

  Future<UserLimits> fetch(String userId, Game game) async {
    final cached = _store.putIfAbsent(_key(userId, game), _defaults);
    if (!_api.isConfigured) {
      await _delay();
      return cached;
    }
    final price = await PricingApi.fetchPrice(game, userId: userId);
    if (price == null) return cached;
    return _store[_key(userId, game)] = cached.copyWith(ticketPrice: price);
  }

  Future<UserLimits> save(String userId, Game game, UserLimits limits) async {
    final previous = _store[_key(userId, game)];
    if (_api.isConfigured) {
      if (previous == null || !_samePrice(previous.ticketPrice, limits.ticketPrice)) {
        await PricingApi.savePrice(game, userId: userId, price: limits.ticketPrice);
      }
      if (previous == null || !_sameDc(previous.dc, limits.dc)) {
        await PricingApi.saveDc(game, userId: userId, dc: limits.dc);
      }
    } else {
      await _delay();
    }
    _store[_key(userId, game)] = limits;
    return limits;
  }

  static bool _samePrice(TicketPrice a, TicketPrice b) =>
      a.single == b.single && a.double == b.double && a.triple == b.triple;

  static bool _sameDc(GameDc a, GameDc b) => DcRate.values.every((r) => a.amount(r) == b.amount(r));

  Future<List<SaleLimit>> fetchSaleLimits(List<ManagedUser> users) async {
    await _delay();
    if (!_seeded && users.isNotEmpty) {
      _seeded = true;
      for (final u in users.take(3)) {
        if (u.games.isEmpty) continue;
        final k = _key(u.id, u.games.first);
        _store[k] = (_store[k] ?? _defaults()).copyWith(saleLimit: 50000);
      }
    }
    return [
      for (final u in users)
        for (final g in u.games)
          if (_store[_key(u.id, g)]?.saleLimit != null)
            SaleLimit(userId: u.id, username: u.username, game: g, amount: _store[_key(u.id, g)]!.saleLimit!),
    ];
  }
}