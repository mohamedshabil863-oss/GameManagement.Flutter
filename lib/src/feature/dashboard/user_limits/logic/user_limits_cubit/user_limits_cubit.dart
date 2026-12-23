import 'package:management_app/import_bindings.dart';

part 'user_limits_state.dart';
part 'user_limits_cubit.freezed.dart';

/// One cubit for all 5 limit screens. Save methods return an error or null.
class UserLimitsCubit extends Cubit<UserLimitsState> {
  UserLimitsCubit({
    required this.childRole,
    this.preferredGame,
    UserLimitsRepo? repo,
    UsersRepo? usersRepo,
  })  : _repo = repo ?? UserLimitsRepo.instance,
        _usersRepo = usersRepo ?? UsersRepo.instance,
        super(const UserLimitsState());

  final UserRole childRole;

  /// Game selected on the dashboard; used first when the user has it.
  final Game? preferredGame;
  final UserLimitsRepo _repo;
  final UsersRepo _usersRepo;

  Future<void> init({bool withSaleLimits = false}) async {
    try {
      final users = await _usersRepo.fetch(childRole);
      emit(state.copyWith(isLoadingUsers: false, users: users));
      if (withSaleLimits) await _loadSaleLimits();
      if (users.isNotEmpty) await selectUser(users.first);
    } catch (e, s) {
      AppLogger.error(e, s);
      emit(state.copyWith(isLoadingUsers: false, error: AppException.messageOf(e)));
    }
  }

  Future<void> selectUser(ManagedUser user) async {
    final game = user.games.contains(preferredGame) ? preferredGame : user.games.firstOrNull;
    emit(state.copyWith(user: user, game: game, limits: null));
    await _loadLimits();
  }

  Future<void> selectGame(Game game) async {
    emit(state.copyWith(game: game, limits: null));
    await _loadLimits();
  }

  Future<String?> saveTicketPrice(TicketPrice v) => _save((l) => l.copyWith(ticketPrice: v));

   Future<String?> saveDc(GameDc v) => _save((l) => l.copyWith(dc: v));

  Future<String?> saveBookingCount(BookingCount v) => _save((l) => l.copyWith(bookingCount: v));

  Future<String?> saveBlockedNumbers(List<BlockedNumber> v) => _save((l) => l.copyWith(blockedNumbers: v));

  Future<String?> saveSaleLimit(int amount) async {
    final error = await _save((l) => l.copyWith(saleLimit: amount));
    if (error == null) await _loadSaleLimits();
    return error;
  }

  Future<String?> deleteSaleLimit(SaleLimit item) async {
    emit(state.copyWith(isSaving: true));
    try {
      final current = await _repo.fetch(item.userId, item.game);
      final cleared = current.copyWith(clearSaleLimit: true);
      await _repo.save(item.userId, item.game, cleared);
      if (state.user?.id == item.userId && state.game == item.game) {
        emit(state.copyWith(limits: cleared));
      }
      await _loadSaleLimits();
      emit(state.copyWith(isSaving: false));
      return null;
    } catch (e, s) {
      AppLogger.error(e, s);
      emit(state.copyWith(isSaving: false));
      return AppException.messageOf(e);
    }
  }

  Future<void> _loadLimits() async {
    final user = state.user;
    final game = state.game;
    if (user == null || game == null) return;
    emit(state.copyWith(isLoading: true, error: null));
    try {
      final limits = await _repo.fetch(user.id, game);
      // ignore a late response after the selection changed
      if (state.user?.id != user.id || state.game != game) return;
      emit(state.copyWith(isLoading: false, limits: limits));
    } catch (e, s) {
      AppLogger.error(e, s);
      emit(state.copyWith(isLoading: false, error: AppException.messageOf(e)));
    }
  }

  Future<void> _loadSaleLimits() async {
    final list = await _repo.fetchSaleLimits(state.users);
    emit(state.copyWith(saleLimits: list));
  }

  Future<String?> _save(UserLimits Function(UserLimits) change) async {
    final user = state.user;
    final game = state.game;
    final limits = state.limits;
    if (user == null || game == null || limits == null) return 'Select a user and game';
    if (state.isSaving) return null;

    emit(state.copyWith(isSaving: true));
    try {
      final saved = await _repo.save(user.id, game, change(limits));
      emit(state.copyWith(isSaving: false, limits: saved));
      return null;
    } catch (e, s) {
      AppLogger.error(e, s);
      emit(state.copyWith(isSaving: false));
      return AppException.messageOf(e);
    }
  }

}
