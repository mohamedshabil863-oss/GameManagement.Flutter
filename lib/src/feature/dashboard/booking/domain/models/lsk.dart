/// LSK categories and the pill buttons for each digit mode.
enum Lsk {
  a('A', 1),
  b('B', 1),
  c('C', 1),
  ab('AB', 2),
  bc('BC', 2),
  ac('AC', 2),
  superNo('SUPER', 3),
  box('BOX', 3);

  const Lsk(this.label, this.digits);

  final String label;

  /// 1, 2 or 3 digit number.
  final int digits;

  String get apiValue => label;

  static Lsk? fromApi(String? v) {
    for (final l in values) {
      if (l.label == v) return l;
    }
    return null;
  }

  /// Pills for the selected digit: (label, categories it adds).
  static List<(String, List<Lsk>)> pillsFor(int digits) => switch (digits) {
        1 => const [('A', [a]), ('B', [b]), ('C', [c]), ('ALL', [a, b, c])],
        2 => const [('AB', [ab]), ('BC', [bc]), ('AC', [ac]), ('ALL', [ab, bc, ac])],
        _ => const [('SUPER', [superNo]), ('BOX', [box]), ('BOTH', [superNo, box])],
      };
}
