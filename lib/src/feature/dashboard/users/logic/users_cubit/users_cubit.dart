import 'package:management_app/import_bindings.dart';

part 'users_state.dart';
part 'users_cubit.freezed.dart';

/// One cubit for the whole Manage Users flow (list, form, details).
/// Action methods return an error message, or null on success.
class UsersCubit extends Cubit<UsersState> {
  UsersCubit({required this.childRole, UsersRepo? repo})
      : _repo = repo ?? UsersRepo.instance,
        super(const UsersState());

  final UserRole childRole;
  final UsersRepo _repo;

  Future<void> load() async {
    emit(state.copyWith(isLoading: true, error: null));
    try {
      final users = await _repo.fetch(childRole);
      emit(state.copyWith(isLoading: false, users: users));
    } catch (e, s) {
      AppLogger.error(e, s);
      emit(state.copyWith(isLoading: false, error: AppException.messageOf(e)));
    }
  }

  void search(String query) => emit(state.copyWith(query: query));

  /// Create when [existing] is null, otherwise update.
  Future<String?> save(UserDraft draft, {ManagedUser? existing}) => _run(() async {
        if (existing == null) {
          final user = await _repo.create(childRole, draft);
          emit(state.copyWith(users: [user, ...state.users]));
        } else {
          _replace(await _repo.update(existing, draft));
        }
      });

  Future<String?> toggleBlock(ManagedUser user) => _run(() async {
        final next = user.isBlocked ? UserStatus.active : UserStatus.blocked;
        _replace(await _repo.setStatus(user, next));
      });

  Future<String?> delete(ManagedUser user) => _run(() async {
        await _repo.delete(user);
        emit(state.copyWith(users: state.users.where((u) => u.id != user.id).toList()));
      });

  Future<String?> _run(Future<void> Function() action) async {
    if (state.isBusy) return null;
    emit(state.copyWith(isBusy: true));
    try {
      await action();
      emit(state.copyWith(isBusy: false));
      return null;
    } catch (e, s) {
      AppLogger.error(e, s);
      emit(state.copyWith(isBusy: false));
      return AppException.messageOf(e);
    }
  }

  void _replace(ManagedUser user) {
    emit(state.copyWith(users: [for (final u in state.users) u.id == user.id ? user : u]));
  }
}
