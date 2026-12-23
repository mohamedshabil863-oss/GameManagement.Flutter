import 'package:management_app/import_bindings.dart';

/// One row in the booking table.
class BookingEntry {
  const BookingEntry({
    required this.lsk,
    required this.number,
    required this.count,
    required this.dAmount,
    required this.cAmount,
  });

  factory BookingEntry.create(
    Lsk lsk,
    String number,
    int count,
    BookingRates rates,
  ) => BookingEntry(
    lsk: lsk,
    number: number,
    count: count,
    dAmount: rates.dAmount(lsk, count),
    cAmount: rates.cAmount(lsk, count),
  );

  final Lsk lsk;
  final String number;
  final int count;
  final double dAmount;
  final double cAmount;

  /// Same LSK + number = same row (counts are merged).
  String get key => '${lsk.name}_$number';

  BookingEntry withCount(int newCount, BookingRates rates) =>
      BookingEntry.create(lsk, number, newCount, rates);

  Map<String, dynamic> toJson() => {
    'lsk': lsk.apiValue,
    'number': number,
    'count': count,
  };

  String toShareLine() => '${lsk.label} $number x$count';
}
