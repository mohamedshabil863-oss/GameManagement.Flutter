import 'package:management_app/import_bindings.dart';

/// Draw-day booking window for one game.
/// first block → limited booking (max [countBetween] per number)
/// final block → booking closed
/// re-open     → booking opens again for the next draw
class BookingTime {
  const BookingTime({
    required this.firstBlock,
    required this.finalBlock,
    required this.reopen,
    this.countBetween = 0,
  });

  final TimeOfDay firstBlock;
  final TimeOfDay finalBlock;
  final TimeOfDay reopen;
  final int countBetween;

  BookingTime copyWith({
    TimeOfDay? firstBlock,
    TimeOfDay? finalBlock,
    TimeOfDay? reopen,
    int? countBetween,
  }) =>
      BookingTime(
        firstBlock: firstBlock ?? this.firstBlock,
        finalBlock: finalBlock ?? this.finalBlock,
        reopen: reopen ?? this.reopen,
        countBetween: countBetween ?? this.countBetween,
      );

  /// Error message, or null when the order is valid.
  String? validate() {
    if (!firstBlock.isBefore(finalBlock)) return 'Final block time must be after first block time';
    if (!reopen.isAfter(finalBlock)) return 'Re-open time must be after final block time';
    return null;
  }

  factory BookingTime.fromJson(Map<String, dynamic> j) => BookingTime(
        firstBlock: TimeOfDayX.tryParse(j['firstBlock'] as String?) ?? const TimeOfDay(hour: 10, minute: 30),
        finalBlock: TimeOfDayX.tryParse(j['finalBlock'] as String?) ?? const TimeOfDay(hour: 12, minute: 0),
        reopen: TimeOfDayX.tryParse(j['reopen'] as String?) ?? const TimeOfDay(hour: 17, minute: 0),
        countBetween: (j['countBetween'] as num?)?.toInt() ?? 0,
      );

  Map<String, dynamic> toJson() => {
        'firstBlock': firstBlock.hhmm,
        'finalBlock': finalBlock.hhmm,
        'reopen': reopen.hhmm,
        'countBetween': countBetween,
      };
}
