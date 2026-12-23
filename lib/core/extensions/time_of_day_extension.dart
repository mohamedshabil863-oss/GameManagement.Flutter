import 'package:management_app/import_bindings.dart';

extension TimeOfDayX on TimeOfDay {
  /// 13:05 → "13:05" (send to API)
  String get hhmm =>
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

  /// 13:05 → "01:05 PM" (show to user)
  String get hhmma {
    final h = hourOfPeriod == 0 ? 12 : hourOfPeriod;
    final p = period == DayPeriod.am ? 'AM' : 'PM';
    return '${h.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')} $p';
  }

  int get inMinutes => hour * 60 + minute;

  /// "13:05" → TimeOfDay(13, 5). Null when invalid.
  static TimeOfDay? tryParse(String? value) {
    final p = (value ?? '').split(':');
    if (p.length != 2) return null;
    final h = int.tryParse(p[0]);
    final m = int.tryParse(p[1]);
    if (h == null || m == null || h > 23 || m > 59) return null;
    return TimeOfDay(hour: h, minute: m);
  }
}
