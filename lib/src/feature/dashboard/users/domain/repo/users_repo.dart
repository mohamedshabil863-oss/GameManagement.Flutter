import 'package:management_app/import_bindings.dart';

/// In-memory data until the API is connected.
/// TODO(api): GET/POST /users, PATCH /users/:id, PATCH /users/:id/status, DELETE /users/:id
class UsersRepo {
  UsersRepo._();
  static final UsersRepo instance = UsersRepo._();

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
