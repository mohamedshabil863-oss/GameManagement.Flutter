import 'dart:convert';

import 'package:management_app/import_bindings.dart';

/// Login failure the user can act on (wrong password, blocked account).
class AuthException extends AppException {
  const AuthException(super.message, {this.wrongCredentials = false});

  /// Counts towards [LoginThrottle].
  final bool wrongCredentials;
}

/// Login, session restore and logout.
///
/// Uses POST /core/login/ and /core/logout/ when the API is configured,
/// otherwise local demo accounts (master, admin, dealer, subdealer; any
/// password of 4+ characters).
class AuthRepo {
  AuthRepo._();
  static final AuthRepo instance = AuthRepo._();

  final _api = ApiClient.instance;
  final _storage = AuthStorage.instance;

  AuthUser? _current;

  /// The signed-in user, available to other repositories.
  AuthUser? get currentUser => _current;

  Future<AuthUser> login({required String username, required String password}) async {
    final user = _api.isConfigured
        ? await _loginOnServer(username, password)
        : await _loginLocally(username, password);
    return _current = user;
  }

  /// The user of the saved session, or null when there is none.
  Future<AuthUser?> me() async {
    if (!await _storage.hasSession()) return null;

    final saved = await _storage.readUser();
    if (saved != null) {
      try {
        return _current = AuthUser.fromJson(jsonDecode(saved) as Map<String, dynamic>);
      } on FormatException {
        await _storage.clear();
        return null;
      }
    }
    if (_api.isConfigured) return null;
    final role = await _storage.readRole();
    return _current = role == null ? null : _demoUser(role);
  }

  Future<String?> token() => _storage.readToken();

  Future<void> logout() async {
    if (_api.isConfigured && await _storage.hasSession()) {
      try {
        await _api.post(ApiUris.logout);
      } catch (e, s) {
        // The local session is cleared either way.
        AppLogger.error(e, s, 'logout');
      }
    }
    _current = null;
    await _storage.clear();
  }

  Future<void> changePassword({required String current, required String next}) async {
    if (_api.isConfigured) {
      // TODO(api): no change-password endpoint yet.
      throw const AppException('Changing the password is not available yet.');
    }
    await Future<void>.delayed(const Duration(milliseconds: 400));
    if (current.isEmpty) throw const AppException('Current password is wrong');
  }

  Future<AuthUser> _loginOnServer(String username, String password) async {
    final Object? data;
    try {
      data = await _api.post(
        ApiUris.login,
        body: {'username': username, 'password': password},
        authenticated: false,
      );
    } on BackendException catch (e) {
      final rejected = e.statusCode == 400 || e.statusCode == 401;
      throw AuthException(e.message, wrongCredentials: rejected);
    }

    final body = data is Map<String, dynamic> ? data : const <String, dynamic>{};
    final payload = body['data'] is Map<String, dynamic> ? body['data'] as Map<String, dynamic> : body;
    final token = [payload['token'], payload['key'], payload['access'], body['token']]
        .whereType<String>()
        .firstWhere((t) => t.isNotEmpty, orElse: () => '');
    if (token.isEmpty) throw const AppException('Login failed: the server sent no token.');

    final userJson = payload['user'] is Map<String, dynamic> ? payload['user'] as Map<String, dynamic> : payload;
    if (userJson.flag('blocked')) throw const AuthException('Your account is blocked. Contact your admin.');

    final user = AuthUser.fromServer(userJson);
    await _storage.save(token: token, role: user.role);
    await _storage.saveUser(jsonEncode(user.toJson()));
    return user;
  }

  static const _demoRoles = {
    'master': UserRole.master,
    'admin': UserRole.admin,
    'dealer': UserRole.dealer,
    'subdealer': UserRole.subDealer,
  };

  Future<AuthUser> _loginLocally(String username, String password) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    final key = username.toLowerCase().replaceAll(' ', '');
    if (key == 'blocked') throw const AuthException('Your account is blocked. Contact your admin.');

    final role = _demoRoles[key];
    if (role == null || password.length < 4) {
      throw const AuthException('Wrong username or password', wrongCredentials: true);
    }
    final user = _demoUser(role);
    await _storage.save(token: 'local-$key', role: role);
    await _storage.saveUser(jsonEncode(user.toJson()));
    return user;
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
