import 'package:management_app/import_bindings.dart';

/// Child users of the signed-in user.
///
/// API: GET /core/list/users/, POST /core/user_creation/,
/// PATCH /core/user/edit/:id/.
class UsersRepo {
  UsersRepo._();
  static final UsersRepo instance = UsersRepo._();

  final _api = ApiClient.instance;

  Future<List<ManagedUser>> fetch(UserRole role) async {
    final data = await _api.get(ApiUris.users);
    final rows = data is Map<String, dynamic> ? data.list('data') : const <Map<String, dynamic>>[];
    return [
      for (final row in rows)
        if (UserRole.fromApi(row['user_type'] as String?) == role)
          ManagedUser.fromServer(row, fallback: _withParentGames(row)),
    ];
  }

  Future<ManagedUser> create(UserRole role, UserDraft draft) async {
    // TODO(api): confirm the user_creation body once its doc is ready.
    final data = await _api.post(ApiUris.createUser, body: {...draft.toJson(), 'user_type': role.apiValue});
    final json = _userJson(data);
    return ManagedUser.fromServer(
      json,
      fallback: ManagedUser(
        id: json.str('id'),
        username: draft.username,
        role: role,
        games: draft.games,
        permissions: draft.permissions,
      ),
    );
  }

  Future<ManagedUser> update(ManagedUser user, UserDraft draft) async {
    // The edit endpoint changes neither the username nor the password.
    final body = draft.toJson()
      ..remove('username')
      ..remove('password');
    final data = await _api.patch(ApiUris.editUser(user.id), body: body);
    return ManagedUser.fromServer(_userJson(data), fallback: user);
  }

  Future<ManagedUser> setStatus(ManagedUser user, UserStatus status) async {
    final data = await _api.patch(ApiUris.editUser(user.id), body: {'blocked': status.isBlocked});
    return ManagedUser.fromServer(_userJson(data), fallback: user.copyWith(status: status));
  }

  Future<void> delete(ManagedUser user) async {
    // TODO(api): no delete endpoint yet; block the user instead.
    throw const AppException('Deleting users is not available yet. Block the user instead.');
  }

  /// GET /core/list/users/ does not return `games`. Until it does, a child
  /// is shown with the parent's games so the limit screens can open; the
  /// server still refuses a game the child does not have.
  // TODO(api): return games: [ids] in list/users.
  ManagedUser? _withParentGames(Map<String, dynamic> row) {
    if (row['games'] is List) return null;
    final role = UserRole.fromApi(row['user_type'] as String?) ?? UserRole.subDealer;
    return ManagedUser(
      id: row.str('id'),
      username: row.str('username'),
      role: role,
      games: AuthRepo.instance.currentUser?.games ?? Game.values,
    );
  }

  Map<String, dynamic> _userJson(Object? data) => switch (data) {
        {'data': final Map<String, dynamic> user} => user,
        final Map<String, dynamic> user => user,
        _ => const {},
      };
}
