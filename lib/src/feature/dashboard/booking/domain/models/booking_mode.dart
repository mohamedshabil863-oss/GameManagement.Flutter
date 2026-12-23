/// Mode dropdown.
enum BookingMode {
  book('Book'),
  range('Range'),
  set('Set'),
  hundreds('100s'),
  triples('111s'),
  ones('1s');

  const BookingMode(this.label);
  final String label;

  bool get needsEnd => this == range;

  /// 111s ignores START.
  bool get needsStart => this != triples;

  static List<BookingMode> availableFor(int digits) => digits == 3 ? values : const [book, range];
}
