/// Booking limit for 1, 2 and 3 digit numbers (Tomorrow's Booking Count).
class DigitCount {
  const DigitCount({this.single = 0, this.double = 0, this.triple = 0});

  final int single;
  final int double;
  final int triple;

  Map<String, dynamic> toJson() => {'single': single, 'double': double, 'triple': triple};
}
