import 'package:management_app/import_bindings.dart';

/// Live info shown on each game card (badge + bottom strip).
class GameOverview {
  const GameOverview({
    required this.game,
    required this.info,
    this.badge,
    this.tickets,
  });

  final Game game;

  /// Small pill next to the title, e.g. "ACTIVE", "READY". Hidden when null.
  final String? badge;

  /// Bottom strip text, e.g. "Cutoff in 00:14:22".
  final String info;

  /// Bottom-right ticket count. Hidden when null.
  final int? tickets;

  factory GameOverview.fromJson(Map<String, dynamic> json) => GameOverview(
        game: Game.fromCode(json['game'] as String?) ?? Game.dr1,
        badge: json['badge'] as String?,
        info: json['info'] as String? ?? '',
        tickets: (json['tickets'] as num?)?.toInt(),
      );
}
