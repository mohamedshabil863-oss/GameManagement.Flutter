import 'package:management_app/import_bindings.dart';

part 'settings_state.dart';
part 'settings_cubit.freezed.dart';

/// One cubit for the per-game Master Settings screens.
/// Save methods return an error message, or null on success.
class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit({required Game game, SettingsRepo? repo})
      : _repo = repo ?? SettingsRepo.instance,
        super(SettingsState(game: game));

  final SettingsRepo _repo;

  Future<void> load() async {
    emit(state.copyWith(isLoading: true, error: null));
    try {
      final settings = await _repo.fetch(state.game);
      emit(state.copyWith(isLoading: false, settings: settings));
    } catch (e, s) {
      AppLogger.error(e, s);
      emit(state.copyWith(isLoading: false, error: AppException.messageOf(e)));
    }
  }

  Future<String?> saveBookingTime(BookingTime v) {
    final invalid = v.validate();
    if (invalid != null) return Future.value(invalid);
    return _save((s) => s.copyWith(bookingTime: v));
  }

  Future<String?> saveTicketPrice(TicketPrice v) => _save((s) => s.copyWith(ticketPrice: v));

  Future<String?> saveBookingCount(BookingCount v) => _save((s) => s.copyWith(bookingCount: v));

  Future<String?> saveBlockedNumbers(List<BlockedNumber> v) => _save((s) => s.copyWith(blockedNumbers: v));

  Future<String?> setBookingEnabled(bool v) => _save((s) => s.copyWith(bookingEnabled: v));

  Future<String?> saveWinPrices(WinPrices v) => _save((s) => s.copyWith(winPrices: v));

  Future<String?> saveTomorrowCount(DigitCount v) => _save((s) => s.copyWith(tomorrowCount: v));

    Future<String?> saveDc(GameDc v) => _save((s) => s.copyWith(dc: v));

  Future<String?> _save(GameSettings Function(GameSettings) change) async {
    final current = state.settings;
    if (current == null) return 'Settings not loaded';
    if (state.isSaving) return null;

    emit(state.copyWith(isSaving: true));
    try {
      final saved = await _repo.save(state.game, change(current));
      emit(state.copyWith(isSaving: false, settings: saved));
      return null;
    } catch (e, s) {
      AppLogger.error(e, s);
      emit(state.copyWith(isSaving: false));
      return AppException.messageOf(e);
    }
  }

}
