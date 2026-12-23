/// A restricted 3-digit number with its SUPER / BOX booking limits.
class BlockedNumber {
  const BlockedNumber({required this.number, this.superLimit = 0, this.boxLimit = 0});

  final String number;
  final int superLimit;
  final int boxLimit;

  factory BlockedNumber.fromJson(Map<String, dynamic> j) => BlockedNumber(
        number: j['number'] as String? ?? '',
        superLimit: (j['super'] as num?)?.toInt() ?? 0,
        boxLimit: (j['box'] as num?)?.toInt() ?? 0,
      );

  Map<String, dynamic> toJson() => {'number': number, 'super': superLimit, 'box': boxLimit};
}
