import 'dart:convert';

import 'package:management_app/import_bindings.dart';

/// Login failure the user can act on (wrong password, blocked account).
class AuthException extends AppException {
  const AuthException(super.message, {this.wrongCredentials = false});

  /// Counts towards [LoginThrottle].
  final bool wrongCredentials;
}

/// Login, session restore and logout against POST /core/login/ and
/// /core/logout/.
///
/// There is no /me endpoint yet, so the user returned at login is kept in
/// secure storage with the token and restored on the next launch.
class AuthRepo {
  AuthRepo._();
  static final AuthRepo instance = AuthRepo._();

  final _api = ApiClient.instance;
  final _storage = AuthStorage.instance;

  AuthUser? _current;

  /// The signed-in user, available to other repositories.
  AuthUser? get currentUser => _current;

  Future<AuthUser> login({required String username, required String password}) async {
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
    final token = _firstText([payload['token'], payload['key'], payload['access'], body['token']]);
    if (token == null) throw const AppException('Login failed: the server sent no token.');

    final userJson = payload['user'] is Map<String, dynamic> ? payload['user'] as Map<String, dynamic> : payload;
    if (userJson.flag('blocked')) throw const AuthException('Your account is blocked. Contact your admin.');

    final user = AuthUser.fromServer(userJson);
    await _storage.save(token: token, role: user.role);
    await _storage.saveUser(jsonEncode(user.toJson()));
    return _current = user;
  }

  /// The user of the saved session, or null when there is none.
  Future<AuthUser?> me() async {
    final token = await _storage.readToken();
    final saved = await _storage.readUser();
    // Sessions from the old offline demo build have no server token.
    if (token == null || token.startsWith('local-') || saved == null) {
      await _storage.clear();
      return null;
    }
    try {
      return _current = AuthUser.fromJson(jsonDecode(saved) as Map<String, dynamic>);
    } on FormatException {
      await _storage.clear();
      return null;
    }
  }

  Future<String?> token() => _storage.readToken();

  Future<void> logout() async {
    final token = await _storage.readToken();
    if (token != null && !token.startsWith('local-')) {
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

  // TODO(api): no change-password endpoint yet.
  Future<void> changePassword({required String current, required String next}) async =>
      throw const AppException('Changing the password is not available yet.');

  static String? _firstText(List<Object?> values) {
    for (final value in values) {
      if (value is String && value.isNotEmpty) return value;
    }
    return null;
  }
}
