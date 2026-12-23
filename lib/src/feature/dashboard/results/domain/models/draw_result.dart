import 'package:management_app/import_bindings.dart';

/// Result of one game on one draw date.
@immutable
class DrawResult {
  const DrawResult({
    required this.game,
    required this.date,
    this.prizes = const {},
    this.complimentary = const [],
  });

  /// Complimentary entries on Add Result.
  static const complimentaryCount = 30;

  /// Result numbers are 3 digit.
  static const digits = 3;

  final Game game;
  final DateTime date;
  final Map<ResultTier, String> prizes;

  /// Index 0 = Complimentary 1. Empty string = not entered.
  final List<String> complimentary;

  String prize(ResultTier tier) => prizes[tier] ?? '';

  String complimentaryAt(int index) => index < complimentary.length ? complimentary[index] : '';

  List<String> get enteredComplimentary => complimentary.where((n) => n.isNotEmpty).toList();

  bool get isEmpty => prizes.values.every((n) => n.isEmpty) && enteredComplimentary.isEmpty;

  DrawResult copyWith({Map<ResultTier, String>? prizes, List<String>? complimentary}) {
    return DrawResult(
      game: game,
      date: date,
      prizes: prizes ?? this.prizes,
      complimentary: complimentary ?? this.complimentary,
    );
  }

  /// null = valid. Empty is allowed (not entered yet).
  static String? validateNumber(String value) {
    if (value.isEmpty) return null;
    return RegExp(r'^\d{3}$').hasMatch(value) ? null : 'Enter a $digits digit number';
  }

  Map<String, dynamic> toJson() => {
        'game': game.code,
        'date': DateFormat('yyyy-MM-dd').format(date),
        'prizes': {for (final e in prizes.entries) e.key.name: e.value},
        'complimentary': complimentary,
      };
}