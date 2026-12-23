/// 9 result categories used by DC and Win Prices.
enum DcCategory {
  superNo('SUPER', '3 Digit'),
  boxStraight('BOX STRAIGHT', '3 Digit'),
  boxOpposite('BOX OPPOSITE', '3 Digit'),
  ab('AB', '2 Digit'),
  bc('BC', '2 Digit'),
  ac('AC', '2 Digit'),
  a('A', '1 Digit'),
  b('B', '1 Digit'),
  c('C', '1 Digit');

  const DcCategory(this.label, this.group);

  final String label;
  final String group;

  String get apiKey => name;
}
