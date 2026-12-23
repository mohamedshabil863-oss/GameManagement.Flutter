import 'package:management_app/import_bindings.dart';

/// Ticket rates and number booking.
///
/// API: GET /game/lottery/price-view/ (price), POST /game/create/booking/.
/// The server re-checks booking time, sale limit, booking count and
/// blocked numbers on every booking.
class BookingRepo {
  BookingRepo._();
  static final BookingRepo instance = BookingRepo._();

  final _api = ApiClient.instance;
  final _random = Random();

  static const _defaultRates = BookingRates(
    price: TicketPrice(single: 12, double: 10, triple: 10),
    dc: {
      Lsk.a: 2,
      Lsk.b: 2,
      Lsk.c: 2,
      Lsk.ab: 1,
      Lsk.bc: 1,
      Lsk.ac: 1,
      Lsk.superNo: 1,
      Lsk.box: 1,
    },
  );

  Future<BookingRates> fetchRates(Game game) async {
    if (!_api.isConfigured) {
      await Future<void>.delayed(const Duration(milliseconds: 250));
      return _defaultRates;
    }

    final userId = AuthRepo.instance.currentUser?.id;
    final price = await PricingApi.fetchPrice(game, userId: userId);
    // TODO(api): the server has no per-category DC read yet; the booking
    // response returns the real C.AMOUNT after submit.
    return BookingRates(price: price ?? _defaultRates.price, dc: _defaultRates.dc);
  }

  Future<BookingReceipt> submit({
    required Game game,
    required String customerName,
    required List<BookingEntry> entries,
    String? subDealerId,
  }) async {
    if (!_api.isConfigured) return _submitLocally(game, entries);

    final Object? data;
    try {
      data = await _api.post(
        ApiUris.createBooking,
        body: {
          'game_id': game.apiId,
          'customer_name': customerName,
          'items': [
            for (final entry in entries)
              {
                'bet_type': entry.lsk.apiValue,
                'entry_mode': 'BOOK',
                'number': entry.number,
                'unit_count': entry.count,
              },
          ],
        },
      );
    } on BackendException catch (e) {
      final closed = e.message.toLowerCase().contains('closed');
      throw closed ? DrawClosedException(e.message) : e;
    }

    final json = data is Map<String, dynamic> ? data : const <String, dynamic>{};
    return BookingReceipt(
      billId: json.str('id'),
      count: json.integer('total_count'),
      dAmount: json.decimal('total_d_amount').paise,
      cAmount: json.decimal('total_c_amount').paise,
      createdAt: DateTime.tryParse(json.str('booking_date')) ?? DateTime.now(),
    );
  }

  Future<BookingReceipt> _submitLocally(Game game, List<BookingEntry> entries) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));

    // Master's Enable / Disable Booking switch closes the draw.
    final settings = await SettingsRepo.instance.fetch(game);
    if (!settings.bookingEnabled) throw const DrawClosedException();

    return BookingReceipt(
      billId: '${game.code}${100000 + _random.nextInt(900000)}',
      count: entries.fold(0, (s, e) => s + e.count),
      dAmount: entries.fold<double>(0, (s, e) => s + e.dAmount).paise,
      cAmount: entries.fold<double>(0, (s, e) => s + e.cAmount).paise,
      createdAt: DateTime.now(),
    );
  }
}
