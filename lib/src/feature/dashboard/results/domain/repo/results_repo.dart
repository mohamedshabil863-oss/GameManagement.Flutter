import 'package:management_app/import_bindings.dart';

/// Draw results.
///
/// API: POST /game/add-result/ (Master only; the server works out the
/// winnings).
// TODO(api): no read endpoint yet, so only results saved in this session
// are shown.
class ResultsRepo {
  ResultsRepo._();
  static final ResultsRepo instance = ResultsRepo._();

  final _api = ApiClient.instance;

  final _store = <String, DrawResult>{};

  String _key(Game game, DateTime date) => '${game.code}_${DateFormat('yyyyMMdd').format(date)}';

  /// null = result not published for that date.
  Future<DrawResult?> fetch(Game game, DateTime date) async => _store[_key(game, date)];

  Future<DrawResult> save(DrawResult result) async {
    await _api.post(
      ApiUris.addResult,
      body: {
        'game_id': result.game.apiId,
        'result_Date': DateFormat('yyyy-MM-dd').format(result.date),
        'result_type': 'FIRST_PRICE',
        for (final tier in ResultTier.values) _prizeField(tier): result.prizes[tier] ?? '',
        'complementary_prices': [
          for (final number in result.complimentary)
            if (number.trim().isNotEmpty) number.trim(),
        ],
      },
    );
    _store[_key(result.game, result.date)] = result;
    return result;
  }

  static String _prizeField(ResultTier tier) => switch (tier) {
        ResultTier.first => 'first_price',
        ResultTier.second => 'second_price',
        ResultTier.third => 'third_price',
        ResultTier.fourth => 'fourth_price',
        ResultTier.fifth => 'fifth_price',
      };
}
