part of 'user_limits_cubit.dart';

@freezed
abstract class UserLimitsState with _$UserLimitsState {
  const UserLimitsState._();

  const factory UserLimitsState({
    @Default(true) bool isLoadingUsers,
    @Default(<ManagedUser>[]) List<ManagedUser> users,
    ManagedUser? user,
    Game? game,
    @Default(false) bool isLoading,
    UserLimits? limits,
    @Default(<SaleLimit>[]) List<SaleLimit> saleLimits,
    @Default(false) bool isSaving,
    String? error,
  }) = _UserLimitsState;

  /// Games of the selected user (already limited to the parent's games).
  List<Game> get games => user?.games ?? const [];

  bool get isReady => user != null && game != null && limits != null;
}
