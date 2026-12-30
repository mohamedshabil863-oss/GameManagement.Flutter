/// Max booking count per LSK category. Totals are auto-calculated.
class BookingCount {
  const BookingCount({
    this.superCount = 0,
    this.box = 0,
    this.ab = 0,
    this.bc = 0,
    this.ac = 0,
    this.a = 0,
    this.b = 0,
    this.c = 0,
  });

  final int superCount;
  final int box;
  final int ab;
  final int bc;
  final int ac;
  final int a;
  final int b;
  final int c;

  int get total3 => superCount + box;
  int get total2 => ab + bc + ac;
  int get total1 => a + b + c;

  factory BookingCount.fromJson(Map<String, dynamic> j) {
    int v(String k) => (j[k] as num?)?.toInt() ?? 0;
    return BookingCount(
      superCount: v('SUPER'), box: v('BOX'),
      ab: v('AB'), bc: v('BC'), ac: v('AC'),
      a: v('A'), b: v('B'), c: v('C'),
    );
  }

  /// Record from /game/booking-number-counts/list/.
  factory BookingCount.fromServer(Map<String, dynamic> j) {
    int v(String k) => switch (j[k]) {
          final num n => n.toInt(),
          final String s => int.tryParse(s) ?? 0,
          _ => 0,
        };
    return BookingCount(
      superCount: v('super_count'), box: v('box_count'),
      ab: v('ab_count'), bc: v('bc_count'), ac: v('ac_count'),
      a: v('a_count'), b: v('b_count'), c: v('c_count'),
    );
  }

  /// Count fields for /game/booking-number-counts/create/.
  Map<String, int> toServer() => {
        'super_count': superCount, 'box_count': box,
        'ab_count': ab, 'bc_count': bc, 'ac_count': ac,
        'a_count': a, 'b_count': b, 'c_count': c,
      };

  bool sameAs(BookingCount o) => toServer().entries.every((e) => o.toServer()[e.key] == e.value);

  Map<String, dynamic> toJson() => {
        'SUPER': superCount, 'BOX': box,
        'AB': ab, 'BC': bc, 'AC': ac,
        'A': a, 'B': b, 'C': c,
      };
}
