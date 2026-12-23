import 'package:management_app/import_bindings.dart';

/// LSK filter used in every LSK dropdown (Reports, Monitor):
/// ALL, LSK A / B / C, LSK AB / BC / AC, LSK SUPER, LSK BOX.
enum LskFilter {
  all('ALL', 'all', []),
  oneDigit('LSK A / B / C', 'single', [Lsk.a, Lsk.b, Lsk.c]),
  twoDigit('LSK AB / BC / AC', 'double', [Lsk.ab, Lsk.bc, Lsk.ac]),
  superNo('LSK SUPER', 'super', [Lsk.superNo]),
  box('LSK BOX', 'box', [Lsk.box]);

  const LskFilter(this.label, this.apiValue, this.lsks);

  /// Dropdown text.
  final String label;

  /// Query parameter value.
  final String apiValue;

  /// Categories included (empty for [all]).
  final List<Lsk> lsks;

  bool get isAll => this == all;

  /// true when [lsk] passes this filter.
  bool includes(Lsk lsk) => isAll || lsks.contains(lsk);
}