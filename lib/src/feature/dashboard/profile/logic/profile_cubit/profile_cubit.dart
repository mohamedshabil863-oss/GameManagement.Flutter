import 'package:management_app/import_bindings.dart';

part 'profile_state.dart';
part 'profile_cubit.freezed.dart';

/// My Profile and its 5 read-only pages.
class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit({
    required this.role,
    required this.name,
    required Game game,
    ProfileRepo? repo,
  })  : _repo = repo ?? ProfileRepo.instance,
        super(ProfileState(game: game));

  final UserRole role;
  final String name;
  final ProfileRepo _repo;

  Future<void> load() async {
    emit(state.copyWith(isLoading: true, error: null));
    try {
      final results = await Future.wait([
        _repo.fetchProfile(role: role, name: name),
        _repo.fetchMyLimits(state.game),
      ]);
      if (isClosed) return;
      emit(state.copyWith(
        isLoading: false,
        profile: results[0] as MyProfile,
        limits: results[1] as UserLimits,
      ));
    } catch (e, s) {
      AppLogger.error(e, s);
      if (!isClosed) emit(state.copyWith(isLoading: false, error: 'Could not load your profile'));
    }
  }
}