import 'package:intl/intl.dart';

extension StringX on String {
  /// Converts a time string such as:
  /// 00:00:00
  /// 14:30:00
  ///
  /// to:
  /// 12:00 AM
  /// 02:30 PM
  String get amPm {
    try {
      final timeString = split(':').take(2).join(':');

      final dateTime = DateFormat(
        'HH:mm',
      ).parseStrict(timeString);

      return DateFormat(
        'hh:mm a',
      ).format(dateTime);
    } catch (_) {
      return this;
    }
  }
}