import 'package:intl/intl.dart';

extension DateTimeX on DateTime {
  // Date

  /// 01 Jan
  String get ddMMM => DateFormat('dd MMM').format(this);

  /// 01
  String get dd => DateFormat('dd').format(this);

  /// 01 January 2022
  String get ddMMMMYYYY => DateFormat('dd MMMM yyyy').format(this);

  /// 01 Jan 2022  (date pickers, filters)
  String get ddMMMYYYY => DateFormat('dd MMM yyyy').format(this);

  /// Jan 2022
  String get mmmYYYY => DateFormat('MMM yyyy').format(this);

  /// 2022
  String get yyyy => DateFormat('yyyy').format(this);

  /// 1
  String get monthNumber => DateFormat('M').format(this);

  /// January
  String get monthName => DateFormat('MMMM').format(this);

  /// 1 Jan, 2022
  String get dMMMYYYY => DateFormat('d MMM, yyyy').format(this);

  /// 2022-01-01  (send to API)
  String get yyyyMMDD => DateFormat('yyyy-MM-dd').format(this);

  /// 01/01/2022
  String get ddMMyyyy => DateFormat('dd/MM/yyyy').format(this);

  /// 01-01-2022  (report tables)
  String get ddMMyyyyDash => DateFormat('dd-MM-yyyy').format(this);

  /// Jan 01
  String get mmmDD => DateFormat('MMM dd').format(this);

  // Time

  /// 12:00 AM
  String get hhmma => DateFormat('hh:mm a').format(this);

  // Date + time

  /// Jan 01, 12:00 AM
  String get mmmDDHHMMA => DateFormat('MMM dd, hh:mm a').format(this);

  /// 1 Jan, 12:00 AM
  String get ddMMMhhmma => DateFormat('d MMM, hh:mm a').format(this);

  /// 01/01/2022 12:00 AM
  String get ddMMyyyyhhmma => DateFormat('dd/MM/yyyy hh:mm a').format(this);

  /// 2022-01-01 13:50  (sales report rows)
  String get yyyyMMDDHHmm => DateFormat('yyyy-MM-dd HH:mm').format(this);

  // Helpers

  /// 00:00:00.000 of this day (report "From")
  DateTime get startOfDay => DateTime(year, month, day);

  /// 23:59:59.999 of this day (report "To")
  DateTime get endOfDay => DateTime(year, month, day, 23, 59, 59, 999);

  /// Same calendar day, ignoring time
  bool isSameDay(DateTime other) =>
      year == other.year && month == other.month && day == other.day;

  /// Today?
  bool get isToday => isSameDay(DateTime.now());
}