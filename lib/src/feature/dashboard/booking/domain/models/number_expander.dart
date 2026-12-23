import 'package:management_app/import_bindings.dart';

/// Turns the START / END inputs into the list of numbers to book.
/// All mode rules live here so they are easy to change.
abstract final class NumberExpander {
  static const maxPerTap = 1000;

  static final _digitsOnly = RegExp(r'^\d+$');

  static String pad(int n, int digits) => n.toString().padLeft(digits, '0');

  /// Throws [FormatException] with a user-facing message.
  static List<String> expand({
    required BookingMode mode,
    required int digits,
    required String start,
    String end = '',
  }) {
    final s = start.trim();
    if (mode.needsStart) {
      if (s.isEmpty) throw const FormatException('Enter START number');
      if (!_digitsOnly.hasMatch(s)) throw const FormatException('START must be a number');
      if (s.length > digits) throw FormatException('START must be $digits digit');
    }
    final startNo = int.tryParse(s) ?? 0;

    switch (mode) {
      case BookingMode.book:
        return [pad(startNo, digits)];

      case BookingMode.range:
        final e = _digitsOnly.hasMatch(end.trim()) ? int.parse(end.trim()) : null;
        if (e == null) throw const FormatException('Enter END number');
        if (end.trim().length > digits) throw FormatException('END must be $digits digit');
        if (e < startNo) throw const FormatException('END must be greater than START');
        if (e - startNo + 1 > maxPerTap) throw const FormatException('Range is too large');
        return [for (var n = startNo; n <= e; n++) pad(n, digits)];

      case BookingMode.set:
        // All unique arrangements: 123 → 123,132,213,231,312,321
        final d = pad(startNo, 3).split('');
        final out = <String>{};
        for (var i = 0; i < 3; i++) {
          for (var j = 0; j < 3; j++) {
            for (var k = 0; k < 3; k++) {
              if (i != j && j != k && i != k) out.add('${d[i]}${d[j]}${d[k]}');
            }
          }
        }
        return out.toList();

      case BookingMode.hundreds:
        // Same last 2 digits in every hundred: 23 → 023,123,...,923
        final last2 = pad(startNo % 100, 2);
        return [for (var h = 0; h <= 9; h++) '$h$last2'];

      case BookingMode.triples:
        // 000,111,...,999
        return [for (var d = 0; d <= 9; d++) '$d$d$d'];

      case BookingMode.ones:
        // Same first 2 digits, last digit 0-9: 12 → 120,...,129
        final first2 = pad(startNo, 3).substring(0, 2);
        return [for (var d = 0; d <= 9; d++) '$first2$d'];
    }
  }
}
