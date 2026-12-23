part of 'profile_cubit.dart';

@freezed
abstract class ProfileState with _$ProfileState {
  const ProfileState._();

  const factory ProfileState({
    required Game game,
    MyProfile? profile,

    /// My limits for [game], set by the parent.
    UserLimits? limits,
    @Default(false) bool isLoading,
    String? error,
  }) = _ProfileState;

  bool get isReady => profile != null && limits != null;
}