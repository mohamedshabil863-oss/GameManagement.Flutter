import 'package:management_app/import_bindings.dart';

part 'booking_state.dart';
part 'booking_cubit.freezed.dart';

/// Result of [BookingCubit.submit].
sealed class SubmitResult {
  const SubmitResult();
}

class SubmitSaved extends SubmitResult {
  const SubmitSaved(this.receipt);
  final BookingReceipt receipt;
}

class SubmitClosed extends SubmitResult {
  const SubmitClosed(this.message);
  final String message;
}

class SubmitFailed extends SubmitResult {
  const SubmitFailed(this.message);
  final String message;
}

/// Number Booking for Dealer and Sub Dealer.
class BookingCubit extends Cubit<BookingState> {
  BookingCubit({required Game game, BookingRepo? repo})
      : _repo = repo ?? BookingRepo.instance,
        super(BookingState(game: game));

  final BookingRepo _repo;

  /// Why the ticket price could not be loaded, shown when the user tries to
  /// add a number (for example: no price set for this user and game).
  String? _ratesError;

  Future<void> loadRates() async {
    _ratesError = null;
    try {
      final rates = await _repo.fetchRates(state.game);
      if (!isClosed) emit(state.copyWith(rates: rates));
    } catch (e, s) {
      AppLogger.error(e, s);
      _ratesError = AppException.messageOf(e);
    }
  }

  void setDigits(int digits) {
    final modes = BookingMode.availableFor(digits);
    emit(state.copyWith(digits: digits, mode: modes.contains(state.mode) ? state.mode : BookingMode.book));
  }

  void setMode(BookingMode mode) => emit(state.copyWith(mode: mode));

  void setSubDealer(ManagedUser? user) => emit(state.copyWith(subDealer: user));

  /// Adds entries for [lsks]. For 3 digit, BOX uses [boxCount]; others use [count].
  /// Returns an error message, or null on success.
  String? add({
    required List<Lsk> lsks,
    required String start,
    String end = '',
    required int count,
    int boxCount = 0,
  }) {
    final rates = state.rates;
    if (rates == null) {
      final error = _ratesError;
      // Try again in the background, in case the price was set meanwhile.
      if (error != null) unawaited(loadRates());
      return error ?? 'Loading the ticket price, try again';
    }

    final List<String> numbers;
    try {
      numbers = NumberExpander.expand(mode: state.mode, digits: state.digits, start: start, end: end);
    } on FormatException catch (e) {
      return e.message;
    }

    final rows = {for (final e in state.entries) e.key: e};
    var added = 0;
    for (final number in numbers) {
      for (final lsk in lsks) {
        final c = lsk == Lsk.box ? boxCount : count;
        if (c <= 0) continue;
        final key = '${lsk.name}_$number';
        final existing = rows[key];
        rows[key] = existing != null
            ? existing.withCount(existing.count + c, rates)
            : BookingEntry.create(lsk, number, c, rates);
        added++;
      }
    }
    if (added == 0) return state.digits == 3 ? 'Enter COUNT / B. COUNT' : 'Enter COUNT';
    emit(state.copyWith(entries: rows.values.toList()));
    return null;
  }

  void remove(BookingEntry entry) =>
      emit(state.copyWith(entries: state.entries.where((e) => e.key != entry.key).toList()));

  void clear() => emit(state.copyWith(entries: const []));

  Future<SubmitResult?> submit(String customerName) async {
    if (state.isSubmitting) return null;
    if (customerName.trim().isEmpty) return const SubmitFailed('Enter customer name');
    if (state.entries.isEmpty) return const SubmitFailed('Add at least one number');

    emit(state.copyWith(isSubmitting: true));
    try {
      final receipt = await _repo.submit(
        game: state.game,
        customerName: customerName.trim(),
        entries: state.entries,
        subDealerId: state.subDealer?.id,
      );
      emit(state.copyWith(isSubmitting: false, entries: const []));
      return SubmitSaved(receipt);
    } on DrawClosedException catch (e) {
      emit(state.copyWith(isSubmitting: false));
      return SubmitClosed(e.message);
    } catch (e, s) {
      AppLogger.error(e, s);
      emit(state.copyWith(isSubmitting: false));
      return SubmitFailed(AppException.messageOf(e));
    }
  }
}
