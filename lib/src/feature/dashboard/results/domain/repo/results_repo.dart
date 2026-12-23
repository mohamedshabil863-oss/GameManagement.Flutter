import 'package:management_app/import_bindings.dart';

/// In-memory data until the API is connected.
/// TODO(api): GET /results?game=&date=, PUT /results (Master only)
/// The server must allow only Master to save, block future dates,
/// and recalculate winnings after a result is saved or changed.
class ResultsRepo {
  ResultsRepo._();
  static final ResultsRepo instance = ResultsRepo._();

  final _store = <String, DrawResult>{};

  String _key(Game game, DateTime date) => '${game.code}_${DateFormat('yyyyMMdd').format(date)}';

  Future<void> _delay() => Future<void>.delayed(const Duration(milliseconds: 350));

  /// null = result not published for that date.
  Future<DrawResult?> fetch(Game game, DateTime date) async {
    await _delay();
    final saved = _store[_key(game, date)];
    if (saved != null) return saved;
    if (!date.isBefore(DateTime.now().startOfDay)) return null;
    return _sample(game, date);
  }

  Future<DrawResult> save(DrawResult result) async {
    await _delay();
    _store[_key(result.game, result.date)] = result;
    return result;
  }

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