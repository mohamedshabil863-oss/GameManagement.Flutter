import 'package:management_app/import_bindings.dart';

/// Master-level settings for one game.
class GameSettings {
  const GameSettings({
    required this.bookingTime,
    this.ticketPrice = const TicketPrice(),
    this.bookingCount = const BookingCount(),
    this.blockedNumbers = const [],
    this.bookingEnabled = true,
    this.winPrices = const WinPrices(),
    this.tomorrowCount = const DigitCount(),
    this.dc = const GameDc(),
  });

  final BookingTime bookingTime;
  final TicketPrice ticketPrice;
  final BookingCount bookingCount;
  final List<BlockedNumber> blockedNumbers;
  final bool bookingEnabled;
  final WinPrices winPrices;
  final DigitCount tomorrowCount;

  /// Master DC per result tier + type.
  final GameDc dc;

  GameSettings copyWith({
    BookingTime? bookingTime,
    TicketPrice? ticketPrice,
    BookingCount? bookingCount,
    List<BlockedNumber>? blockedNumbers,
    bool? bookingEnabled,
    WinPrices? winPrices,
    DigitCount? tomorrowCount,
    GameDc? dc,
  }) =>
      GameSettings(
        bookingTime: bookingTime ?? this.bookingTime,
        ticketPrice: ticketPrice ?? this.ticketPrice,
        bookingCount: bookingCount ?? this.bookingCount,
        blockedNumbers: blockedNumbers ?? this.blockedNumbers,
        bookingEnabled: bookingEnabled ?? this.bookingEnabled,
        winPrices: winPrices ?? this.winPrices,
        tomorrowCount: tomorrowCount ?? this.tomorrowCount,
        dc: dc ?? this.dc,
      );
}