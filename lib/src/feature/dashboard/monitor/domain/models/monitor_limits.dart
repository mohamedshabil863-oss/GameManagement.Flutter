import 'package:management_app/import_bindings.dart';

/// Set Monitor values: a number shows on Live Monitor once its booked
/// count reaches the value for its category.
@immutable
class MonitorLimits {
  const MonitorLimits(this.values);

  /// Row order on Set Monitor: SUPER, BOX, AB, BC, AC, A, B, C.
  static const order = [Lsk.superNo, Lsk.box, Lsk.ab, Lsk.bc, Lsk.ac, Lsk.a, Lsk.b, Lsk.c];

  final Map<Lsk, int> values;

  int of(Lsk lsk) => values[lsk] ?? 0;

  /// null = valid.
  static String? validate(String text) {
    final v = text.trim();
    if (v.isEmpty) return 'Required';
    final n = int.tryParse(v);
    if (n == null || n <= 0) return 'Enter a value above 0';
    return null;
  }

  Map<String, int> toJson() => {for (final e in values.entries) e.key.apiValue: e.value};
}