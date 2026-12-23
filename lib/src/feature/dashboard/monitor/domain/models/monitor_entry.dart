import 'package:management_app/import_bindings.dart';

/// One row on Live Monitor: a number whose booked count crossed its limit.
class MonitorEntry {
  const MonitorEntry({required this.number, required this.lsk, required this.count, required this.limit});

  final String number;
  final Lsk lsk;
  final int count;

  /// Set Monitor value for [lsk].
  final int limit;

  bool get isOverLimit => count >= limit;
}