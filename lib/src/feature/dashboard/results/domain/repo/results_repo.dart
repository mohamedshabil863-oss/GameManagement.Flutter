import 'package:management_app/import_bindings.dart';

/// Draw results.
///
/// API: POST /game/add-result/ (Master only; the server works out the
/// winnings). There is no read endpoint yet, so results saved here are kept
/// for the session and sample results are shown only without the API.
class ResultsRepo {
  ResultsRepo._();
  static final ResultsRepo instance = ResultsRepo._();

  final _api = ApiClient.instance;

  final _store = <String, DrawResult>{};

  String _key(Game game, DateTime date) => '${game.code}_${DateFormat('yyyyMMdd').format(date)}';

  Future<void> _delay() => Future<void>.delayed(const Duration(milliseconds: 350));

  /// null = result not published for that date.
  Future<DrawResult?> fetch(Game game, DateTime date) async {
    await _delay();
    final saved = _store[_key(game, date)];
    if (saved != null || _api.isConfigured) return saved;
    // TODO(api): GET result by game and date.
    if (!date.isBefore(DateTime.now().startOfDay)) return null;
    return _sample(game, date);
  }

  Future<DrawResult> save(DrawResult result) async {
    if (_api.isConfigured) {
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
    } else {
      await _delay();
    }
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

  DrawResult _sample(Game game, DateTime date) {
    final r = Random(_key(game, date).hashCode);
    String n() => r.nextInt(1000).toString().padLeft(3, '0');
    return DrawResult(
      game: game,
      date: date,
      prizes: {for (final t in ResultTier.values) t: n()},
      complimentary: List.generate(DrawResult.complimentaryCount, (_) => n()),
    );
  }
}