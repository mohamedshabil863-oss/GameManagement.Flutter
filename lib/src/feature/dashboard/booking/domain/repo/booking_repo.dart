import 'package:management_app/import_bindings.dart';

/// In-memory data until the API is connected.
/// TODO(api): GET /booking/rates?game=, POST /bookings
/// The server must re-check booking time, booking enabled, sale limit,
/// booking count per category and blocked numbers.
class BookingRepo {
  BookingRepo._();
  static final BookingRepo instance = BookingRepo._();

  final _random = Random();

  Future<BookingRates> fetchRates(Game game) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    return const BookingRates(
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
  }

  Future<BookingReceipt> submit({
    required Game game,
    required String customerName,
    required List<BookingEntry> entries,
    String? subDealerId,
  }) async {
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
