import 'package:management_app/import_bindings.dart';

/// Everything a parent sets for one child user + one game.
class UserLimits {
  const UserLimits({
    this.ticketPrice = const TicketPrice(),
    this.dc = const GameDc(),
    this.bookingCount = const BookingCount(),
    this.blockedNumbers = const [],
    this.saleLimit,
  });

  final TicketPrice ticketPrice;

  /// DC per result type + category (First Price SUPER … Complimentary).
  final GameDc dc;
  final BookingCount bookingCount;
  final List<BlockedNumber> blockedNumbers;

  /// Null = no limit set.
  final int? saleLimit;

  UserLimits copyWith({
    TicketPrice? ticketPrice,
    GameDc? dc,
    BookingCount? bookingCount,
    List<BlockedNumber>? blockedNumbers,
    int? saleLimit,
    bool clearSaleLimit = false,
  }) =>
      UserLimits(
        ticketPrice: ticketPrice ?? this.ticketPrice,
        dc: dc ?? this.dc,
        bookingCount: bookingCount ?? this.bookingCount,
        blockedNumbers: blockedNumbers ?? this.blockedNumbers,
        saleLimit: clearSaleLimit ? null : (saleLimit ?? this.saleLimit),
      );
}