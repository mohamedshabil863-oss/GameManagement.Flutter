import 'package:management_app/import_bindings.dart';

/// In-memory data until the API is connected.
/// TODO(api): GET/PUT /limits/:userId/:game, GET /limits/sale?role=, DELETE /limits/sale/:userId/:game
class UserLimitsRepo {
  UserLimitsRepo._();
  static final UserLimitsRepo instance = UserLimitsRepo._();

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
    await _delay();
    return _store.putIfAbsent(_key(userId, game), _defaults);
  }

  Future<UserLimits> save(String userId, Game game, UserLimits limits) async {
    await _delay();
    _store[_key(userId, game)] = limits;
    return limits;
  }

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