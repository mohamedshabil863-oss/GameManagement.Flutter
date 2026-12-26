import 'package:management_app/import_bindings.dart';

/// Master's per-game settings.
///
/// The ticket price is read and saved through /game/lottery/price-view/ for
/// the signed-in Master, which the server passes down the whole hierarchy.
// TODO(api): booking time, booking count, block numbers, win prices,
// tomorrow count and security settings have no endpoints yet and are kept on
// this device only. Game colours are a device setting by design.
class SettingsRepo {
  SettingsRepo._();
  static final SettingsRepo instance = SettingsRepo._();

  final Map<Game, GameSettings> _store = {};
  final Map<Game, GamePalette> _palettes = {
    for (final g in Game.values) g: GamePalette.of(g),
  };
  SecuritySettings _security = const SecuritySettings();

  Future<void> _delay() =>
      Future<void>.delayed(const Duration(milliseconds: 300));

  GameSettings _defaults() => GameSettings(
    bookingTime: const BookingTime(
      firstBlock: TimeOfDay(hour: 10, minute: 30),
      finalBlock: TimeOfDay(hour: 12, minute: 0),
      reopen: TimeOfDay(hour: 17, minute: 0),
      countBetween: 121,
    ),
    bookingCount: const BookingCount(
      superCount: 100,
      box: 100,
      ab: 500,
      bc: 500,
      ac: 500,
      a: 5000,
      b: 5000,
      c: 5000,
    ),
    blockedNumbers: [
      for (var d = 0; d <= 9; d++)
        BlockedNumber(number: '$d$d$d', superLimit: 5, boxLimit: 5),
    ],
    winPrices: const WinPrices({
      PrizeTier.first: {
        DcCategory.superNo: 5000,
        DcCategory.boxStraight: 3000,
        DcCategory.boxOpposite: 800,
        DcCategory.ab: 700,
        DcCategory.bc: 700,
        DcCategory.ac: 700,
        DcCategory.a: 100,
        DcCategory.b: 100,
        DcCategory.c: 100,
      },
      PrizeTier.second: {DcCategory.superNo: 500},
      PrizeTier.third: {DcCategory.superNo: 250},
      PrizeTier.fourth: {DcCategory.superNo: 100},
      PrizeTier.fifth: {DcCategory.superNo: 50},
      PrizeTier.complimentary: {DcCategory.superNo: 20},
    }),
    tomorrowCount: const DigitCount(single: 5000, double: 500, triple: 100),
    dc: GameDc.defaults,
  );

  Future<GameSettings> fetch(Game game) async {
    final cached = _store.putIfAbsent(game, _defaults);
    final price = await PricingApi.fetchPrice(game);
    return _store[game] = cached.copyWith(ticketPrice: price ?? const TicketPrice());
  }

  Future<GameSettings> save(Game game, GameSettings settings) async {
    final previous = _store[game];
    final userId = AuthRepo.instance.currentUser?.id;
    final priceChanged = previous == null || !_samePrice(previous.ticketPrice, settings.ticketPrice);
    if (priceChanged && userId != null && userId.isNotEmpty) {
      await PricingApi.savePrice(game, userId: userId, price: settings.ticketPrice);
    }
    _store[game] = settings;
    return settings;
  }

  static bool _samePrice(TicketPrice a, TicketPrice b) =>
      a.single == b.single && a.double == b.double && a.triple == b.triple;

  Future<Map<Game, GamePalette>> fetchPalettes() async {
    await _delay();
    return Map.of(_palettes);
  }

  Future<void> savePalettes(Map<Game, GamePalette> palettes) async {
    await _delay();
    _palettes.addAll(palettes);
  }

  Future<SecuritySettings> fetchSecurity() async {
    await _delay();
    return _security;
  }

  Future<void> saveSecurity(SecuritySettings value) async {
    await _delay();
    _security = value;
  }
}
