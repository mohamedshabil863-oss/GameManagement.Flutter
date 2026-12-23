import 'package:management_app/import_bindings.dart';

/// Child users of the signed-in user.
///
/// API: GET /core/list/users/, POST /core/user_creation/,
/// PATCH /core/user/edit/:id/. Falls back to local sample data while the
/// API is not configured.
class UsersRepo {
  UsersRepo._();
  static final UsersRepo instance = UsersRepo._();

  final _api = ApiClient.instance;

  Future<List<ManagedUser>> fetch(UserRole role) async {
    if (!_api.isConfigured) return _local.fetch(role);

    final data = await _api.get(ApiUris.users);
    final rows = data is Map<String, dynamic> ? data.list('data') : const <Map<String, dynamic>>[];
    return [
      for (final row in rows)
        if (UserRole.fromApi(row['user_type'] as String?) == role) ManagedUser.fromServer(row),
    ];
  }

  Future<ManagedUser> create(UserRole role, UserDraft draft) async {
    if (!_api.isConfigured) return _local.create(role, draft);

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
    if (!_api.isConfigured) return _local.update(user, draft);

    final body = draft.toJson()..remove('username');
    final data = await _api.patch(ApiUris.editUser(user.id), body: body);
    return ManagedUser.fromServer(_userJson(data), fallback: user);
  }

  Future<ManagedUser> setStatus(ManagedUser user, UserStatus status) async {
    if (!_api.isConfigured) return _local.setStatus(user, status);

    final data = await _api.patch(ApiUris.editUser(user.id), body: {'blocked': status.isBlocked});
    return ManagedUser.fromServer(_userJson(data), fallback: user.copyWith(status: status));
  }

  Future<void> delete(ManagedUser user) async {
    if (!_api.isConfigured) return _local.delete(user);
    // TODO(api): no delete endpoint yet; block the user instead.
    throw const AppException('Deleting users is not available yet. Block the user instead.');
  }

  Map<String, dynamic> _userJson(Object? data) => switch (data) {
        {'data': final Map<String, dynamic> user} => user,
        final Map<String, dynamic> user => user,
        _ => const {},
      };

  final _local = _LocalUsers();
}

/// Sample users used until the API is configured.
class _LocalUsers {
  final Map<UserRole, List<ManagedUser>> _store = {};
  int _seq = 100;

  static const _sampleNames = [
    'khaleesi', 'vikram_99', 'raj_patel', 'anil_kumar', 'priya_sharma', 'dev_ops_kerala',
    'arjun_blr', 'kavita_m', 'deepak_delhi', 'sneha_chennai', 'gaurav_punjab', 'rashmi_kol',
  ];

  List<ManagedUser> _list(UserRole role) => _store.putIfAbsent(role, () {
        return [
          for (var i = 0; i < _sampleNames.length; i++)
            ManagedUser(
              id: '${role.apiValue}_$i',
              username: _sampleNames[i],
              role: role,
              status: (i == 3 || i == 7) ? UserStatus.blocked : UserStatus.active,
              games: i.isEven ? const [Game.dr1, Game.kl] : const [Game.dr6, Game.dr8],
              permissions: UserPermission.forChild(role).toSet(),
            ),
        ];
      });

  Future<void> _delay() => Future<void>.delayed(const Duration(milliseconds: 350));

  Future<List<ManagedUser>> fetch(UserRole role) async {
    await _delay();
    return List.unmodifiable(_list(role));
  }

  Future<ManagedUser> create(UserRole role, UserDraft draft) async {
    await _delay();
    final list = _list(role);
    if (list.any((u) => u.username == draft.username)) {
      throw const AppException('Username already exists');
    }
    final user = ManagedUser(
      id: '${role.apiValue}_${_seq++}',
      username: draft.username,
      role: role,
      games: draft.games,
      permissions: draft.permissions,
    );
    list.insert(0, user);
    return user;
  }

  Future<ManagedUser> update(ManagedUser user, UserDraft draft) async {
    await _delay();
    final updated = user.copyWith(games: draft.games, permissions: draft.permissions);
    _replace(updated);
    return updated;
  }

  Future<ManagedUser> setStatus(ManagedUser user, UserStatus status) async {
    await _delay();
    final updated = user.copyWith(status: status);
    _replace(updated);
    return updated;
  }

  Future<void> delete(ManagedUser user) async {
    await _delay();
    _list(user.role).removeWhere((u) => u.id == user.id);
  }

  void _replace(ManagedUser user) {
    final list = _list(user.role);
    final i = list.indexWhere((u) => u.id == user.id);
    if (i >= 0) list[i] = user;
  }
}
