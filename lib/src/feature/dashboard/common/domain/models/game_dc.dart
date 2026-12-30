import 'package:management_app/import_bindings.dart';

/// Result types that pay DC.
enum DcResultType {
  first('First Price'),
  second('Second Price'),
  third('Third Price'),
  fourth('Fourth Price'),
  fifth('Fifth Price'),
  complimentary('Complimentary');

  const DcResultType(this.label);
  final String label;

  /// `result_type` on the server.
  String get apiValue => switch (this) {
        first => 'FIRST_PRICE',
        second => 'SECOND_PRICE',
        third => 'THIRD_PRICE',
        fourth => 'FOURTH_PRICE',
        fifth => 'FIFTH_PRICE',
        complimentary => 'COMPLIMENTARY',
      };
}

/// One DC row: result type + category. [defaultValue] is used until one is saved.
enum DcRate {
  firstSuper(DcResultType.first, 'SUPER', 400),
  firstBoxStraight(DcResultType.first, 'BOX - STRAIGHT', 300),
  firstBoxOpposite(DcResultType.first, 'BOX - OPPOSITE', 30),
  firstTwoDigit(DcResultType.first, '2 Digit No', 30),
  secondSuper(DcResultType.second, 'SUPER', 50),
  thirdSuper(DcResultType.third, 'SUPER', 20),
  fourthSuper(DcResultType.fourth, 'SUPER', 20),
  fifthSuper(DcResultType.fifth, 'SUPER', 20),
  complimentarySuper(DcResultType.complimentary, 'SUPER', 10);

  const DcRate(this.resultType, this.category, this.defaultValue);

  final DcResultType resultType;
  final String category;
  final int defaultValue;

  /// Key used when stored locally, e.g. "firstSuper".
  String get apiKey => name;

  /// `category` on the server.
  String get apiCategory => switch (this) {
        firstBoxStraight => 'BOX_STRAIGHT',
        firstBoxOpposite => 'BOX_OPPOSIT',
        firstTwoDigit => 'TWO_DIGIT_NO',
        _ => 'SUPER',
      };
}

/// DC (Dealer Commission) for one game: a fixed amount per [DcRate] row.
/// Used by Master Settings and by Set DC for Admin / Dealer / Sub Dealer.
@immutable
class GameDc {
  const GameDc([this.amounts = const {}]);

  /// Default rates (First SUPER 400 … Complimentary 10).
  static final defaults = GameDc({for (final r in DcRate.values) r: r.defaultValue});

  /// Every row 0 ("Set Zero DC").
  static final zero = GameDc({for (final r in DcRate.values) r: 0});

  final Map<DcRate, int> amounts;

  int amount(DcRate rate) => amounts[rate] ?? rate.defaultValue;

  factory GameDc.fromJson(Map<String, dynamic> json) => GameDc({
        for (final r in DcRate.values) r: (json[r.apiKey] as num?)?.toInt() ?? r.defaultValue,
      });

  Map<String, dynamic> toJson() => {for (final r in DcRate.values) r.apiKey: amount(r)};

  /// `rates` for POST /commision/set/commission/.
  List<Map<String, dynamic>> toApiRates() => [
        for (final r in DcRate.values)
          {'result_type': r.resultType.apiValue, 'category': r.apiCategory, 'dc_value': amount(r).toStringAsFixed(2)},
      ];
}