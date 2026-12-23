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

  Map<String, dynamic> toJson() => {
        'SUPER': superCount, 'BOX': box,
        'AB': ab, 'BC': bc, 'AC': ac,
        'A': a, 'B': b, 'C': c,
      };
}
