part of 'booking_cubit.dart';

@freezed
abstract class BookingState with _$BookingState {
  const BookingState._();

  const factory BookingState({
    required Game game,
    @Default(1) int digits,
    @Default(BookingMode.book) BookingMode mode,
    BookingRates? rates,
    @Default(<BookingEntry>[]) List<BookingEntry> entries,

    /// Dealer only: booking on behalf of this Sub Dealer.
    ManagedUser? subDealer,
    @Default(false) bool isSubmitting,
  }) = _BookingState;

  int get totalCount => entries.fold(0, (s, e) => s + e.count);
  double get totalD => entries.fold<double>(0, (s, e) => s + e.dAmount).paise;
  double get totalC => entries.fold<double>(0, (s, e) => s + e.cAmount).paise;

  List<BookingMode> get modes => BookingMode.availableFor(digits);
}
