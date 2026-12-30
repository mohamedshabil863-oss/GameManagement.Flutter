import 'package:management_app/import_bindings.dart';

/// Ticket rates and number booking.
///
/// API: GET /game/lottery/price-view/ (price), POST /game/create/booking/.
///
/// Every row goes as one BOOK item: Range, Set, 100s, 111s and 1s are
/// expanded to numbers in the app, and the BOTH pill adds separate SUPER and
/// BOX rows because their counts can differ (the BOTH bet type takes one
/// unit_count for both).
/// The server re-checks booking time, sale limit, booking count and
/// blocked numbers on every booking.
class BookingRepo {
  BookingRepo._();
  static final BookingRepo instance = BookingRepo._();

  final _api = ApiClient.instance;

  // TODO(api): no endpoint returns the caller's DC per category yet. These
  // values only drive the on-screen C.AMOUNT preview; the saved bill uses
  // the server's own figures.
  static const _previewDc = {
    Lsk.a: 2,
    Lsk.b: 2,
    Lsk.c: 2,
    Lsk.ab: 1,
    Lsk.bc: 1,
    Lsk.ac: 1,
    Lsk.superNo: 1,
    Lsk.box: 1,
  };

  Future<BookingRates> fetchRates(Game game) async {
    final price = await PricingApi.fetchPrice(game);
    if (price == null) {
      throw AppException('No ticket price is set for ${game.label}. Ask your admin to set it.');
    }
    return BookingRates(price: price, dc: _previewDc);
  }

  Future<BookingReceipt> submit({
    required Game game,
    required String customerName,
    required List<BookingEntry> entries,
    String? subDealerId,
  }) async {
    final Object? data;
    try {
      data = await _api.post(
        ApiUris.createBooking,
        body: {
          'game_id': game.apiId,
          'booking_date': DateFormat('yyyy-MM-dd').format(DateTime.now()),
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
}
