import 'package:management_app/import_bindings.dart';

/// Limits a parent sets for a child user in one game.
///
/// Ticket price (GET/POST /game/lottery/price-view/) and DC
/// (POST /commision/set/commission/) are saved on the server.
// TODO(api): booking count, block numbers and sale limit have no endpoints
// yet and are kept on this device only. DC has no read endpoint, so the
// Set DC screen starts from the client's default DC.
class UserLimitsRepo {
  UserLimitsRepo._();
  static final UserLimitsRepo instance = UserLimitsRepo._();

  final Map<String, UserLimits> _store = {};

  String _key(String userId, Game game) => '${userId}_${game.code}';

  Future<UserLimits> fetch(String userId, Game game) async {
    final cached = _store[_key(userId, game)] ?? UserLimits(dc: GameDc.defaults);
    final price = await PricingApi.fetchPrice(game, userId: userId);
    return _store[_key(userId, game)] = cached.copyWith(ticketPrice: price ?? const TicketPrice());
  }

  Future<UserLimits> save(String userId, Game game, UserLimits limits) async {
    final previous = _store[_key(userId, game)];
    if (previous == null || !_samePrice(previous.ticketPrice, limits.ticketPrice)) {
      await PricingApi.savePrice(game, userId: userId, price: limits.ticketPrice);
    }
    if (previous == null || !_sameDc(previous.dc, limits.dc)) {
      await PricingApi.saveDc(game, userId: userId, dc: limits.dc);
    }
    _store[_key(userId, game)] = limits;
    return limits;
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