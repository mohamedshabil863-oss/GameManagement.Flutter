import 'package:management_app/import_bindings.dart';

/// Login failure the user can act on (wrong password, blocked account).
class AuthException extends AppException {
  const AuthException(super.message, {this.wrongCredentials = false});

  /// Counts towards [LoginThrottle].
  final bool wrongCredentials;
}

/// Login, session restore and logout.
///
/// Works against local demo accounts until the API is connected
/// (master, admin, dealer, subdealer; any password of 4+ characters).
/// TODO(api): POST /auth/login, GET /auth/me, POST /auth/logout,
/// POST /auth/change-password.
/// The server must reject blocked or deleted users on every request.
class AuthRepo {
  AuthRepo._();
  static final AuthRepo instance = AuthRepo._();

  static const _demoRoles = {
    'master': UserRole.master,
    'admin': UserRole.admin,
    'dealer': UserRole.dealer,
    'subdealer': UserRole.subDealer,
  };

  Future<AuthUser> login({required String username, required String password}) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    final key = username.toLowerCase().replaceAll(' ', '');
    if (key == 'blocked') throw const AuthException('Your account is blocked. Contact your admin.');

    final role = _demoRoles[key];
    if (role == null || password.length < 4) {
      throw const AuthException('Wrong username or password', wrongCredentials: true);
    }
    await AuthStorage.instance.save(token: 'local-$key', role: role);
    return _demoUser(role);
  }

  /// The user of the saved session, or null when there is none.
  Future<AuthUser?> me() async {
    if (!await AuthStorage.instance.hasSession()) return null;
    final role = await AuthStorage.instance.readRole();
    return role == null ? null : _demoUser(role);
  }

  Future<String?> token() => AuthStorage.instance.readToken();

  Future<void> logout() => AuthStorage.instance.clear();

  /// The server checks [current] and signs the user out on every device.
  Future<void> changePassword({required String current, required String next}) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    if (current.isEmpty) throw const AppException('Current password is wrong');
  }

  AuthUser _demoUser(UserRole role) => AuthUser(
        id: role.apiValue.toLowerCase(),
        name: switch (role) {
          UserRole.master => 'Master',
          UserRole.admin => 'Babz',
          UserRole.dealer => 'Ygritt',
          UserRole.subDealer => 'Joshi',
        },
        username: role.apiValue.toLowerCase(),
        role: role,
        games: role == UserRole.master ? Game.values : const [Game.dr1, Game.kl, Game.dr6],
        permissions: UserPermission.values.toSet(),
        idleLogoutMinutes: 30,
      );
}
