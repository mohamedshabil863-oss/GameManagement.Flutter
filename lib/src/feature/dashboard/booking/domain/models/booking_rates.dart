import 'package:management_app/import_bindings.dart';

/// Ticket price + DC for the logged-in user in the selected game.
class BookingRates {
  const BookingRates({required this.price, this.dc = const {}});

  final TicketPrice price;

  /// Commission per ticket for each LSK.
  final Map<Lsk, int> dc;

  num priceFor(Lsk lsk) => switch (lsk.digits) {
        1 => price.single,
        2 => price.double,
        _ => price.triple,
      };

  /// D.AMOUNT preview = count × DC. The server works out the saved figure
  /// (create/booking returns total_d_amount).
  double dAmount(Lsk lsk, int count) => (count * (dc[lsk] ?? 0)).paise;

  /// C.AMOUNT = count × ticket price, as create/booking returns it in
  /// total_c_amount (rounded to 2 decimals).
  double cAmount(Lsk lsk, int count) => (count * priceFor(lsk)).paise;
}