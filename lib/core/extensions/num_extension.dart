import 'package:intl/intl.dart';

extension NumX on num {
  static final _money = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 0,
  );
  static final _moneyPaise = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 2,
  );
  static final _count = NumberFormat.decimalPattern('en_IN');

  /// Whole amount without decimals (7.0, 12).
  bool get isWhole => this % 1 == 0;

  /// 32070 → ₹32,070   |   7.5 → ₹7.50   |   -6600 → -₹6,600
  String get rupee => isWhole ? _money.format(this) : _moneyPaise.format(this);

  /// 17500 → 17,500   |   7.5 → 7.5   (counts, amounts without ₹)
  String get grouped => _count.format(this);

  /// Rounds money to 2 decimals (3 × 7.1 = 21.3, not 21.299999).
  double get paise => (this * 100).round() / 100;

  /// Text for an input field: 12 → "12", 7.5 → "7.5".
  String get fieldText => isWhole ? toInt().toString() : toString();

  /// true when the value should be shown in red (negative balance)
  bool get isNegative => this < 0;
}