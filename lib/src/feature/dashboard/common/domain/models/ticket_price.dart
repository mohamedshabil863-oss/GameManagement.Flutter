/// Price per ticket for 1, 2 and 3 digit numbers. Up to 2 decimals (7.50).
class TicketPrice {
  const TicketPrice({this.single = 0, this.double = 0, this.triple = 0});

  final num single;
  final num double;
  final num triple;

  factory TicketPrice.fromJson(Map<String, dynamic> json) => TicketPrice(
        single: (json['single'] as num?) ?? 0,
        double: (json['double'] as num?) ?? 0,
        triple: (json['triple'] as num?) ?? 0,
      );

  Map<String, dynamic> toJson() => {'single': single, 'double': double, 'triple': triple};
}