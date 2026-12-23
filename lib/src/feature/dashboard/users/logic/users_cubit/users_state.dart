part of 'users_cubit.dart';

@freezed
abstract class UsersState with _$UsersState {
  const UsersState._();

  const factory UsersState({
    @Default(true) bool isLoading,
    @Default(<ManagedUser>[]) List<ManagedUser> users,
    @Default('') String query,

    /// Create / update / block / delete in progress.
    @Default(false) bool isBusy,

    /// Load error, shown instead of the list.
    String? error,
  }) = _UsersState;

  List<ManagedUser> get filtered {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return users;
    return users.where((u) => u.username.toLowerCase().contains(q)).toList();
  }

  int get blockedCount => users.where((u) => u.isBlocked).length;

  ManagedUser? byId(String id) {
    for (final u in users) {
      if (u.id == id) return u;
    }
    return null;
  }
}