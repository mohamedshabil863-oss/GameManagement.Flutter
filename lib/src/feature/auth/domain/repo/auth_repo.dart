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

  /// POST /core/login/ with `{username, password}`.
  ///
  /// The token is read from `token`, `key`, `access` or `auth_token`, at the
  /// top level or under `data`. The user comes from `user` / `data` or the
  /// top level. When the response has no user type, the role is worked out
  /// from the documented role-restricted endpoints ([_probeRole]).
  Future<AuthUser> login({required String username, required String password}) async {
    final Object? data;
    try {
      data = await _api.post(
        ApiUris.login,
        body: {'username': username, 'password': password},
        authenticated: false,
      );
    } on BackendException catch (e) {
      final rejected = e.statusCode == 400 || e.statusCode == 401 || e.statusCode == 403;
      throw AuthException(e.message, wrongCredentials: rejected);
    }

    final body = data is Map<String, dynamic> ? data : const <String, dynamic>{};
    // The server sends "token": "Token <key>"; only the key is stored.
    final token = switch (_findToken(body)) {
      final String t => ApiClient.bareToken(t),
      null => null,
    };
    if (token == null) {
      // Some APIs answer a failed login with 200 and a message.
      final message = _firstText([body['detail'], body['message'], body['error']]);
      if (message != null) throw AuthException(message, wrongCredentials: true);
      throw AppException('Login failed: the server sent no token. Keys received: ${body.keys.join(', ')}');
    }

    final userJson = _findUser(body);
    if (userJson.flag('blocked')) throw const AuthException('Your account is blocked. Contact your admin.');

    final role = AuthUser.roleOf(userJson) ?? await _probeRole(token);
    final user = AuthUser.fromServer(userJson, role: role, username: username);
    await _storage.save(token: token, role: user.role);
    await _storage.saveUser(jsonEncode(user.toJson()));
    return _current = user;
  }

  /// Role from what the caller may do:
  /// - GET /core/list/sub-dealer/:id/ is MASTER only (403 for anyone else);
  /// - GET /core/list/users/ is 403 for SUB_DEALER, and returns ADMINs to an
  ///   ADMIN's parent, DEALERs to an ADMIN, SUB_DEALERs to a DEALER.
  Future<UserRole> _probeRole(String token) async {
    try {
      await _api.get(ApiUris.adminTree('0'), token: token);
      return UserRole.master;
    } on BackendException catch (e) {
      if (e.statusCode != 403) return UserRole.master;
    }

    final Object? data;
    try {
      data = await _api.get(ApiUris.users, token: token);
    } on BackendException catch (e) {
      if (e.statusCode == 403) return UserRole.subDealer;
      rethrow;
    }
    final rows = data is Map<String, dynamic> ? data.list('data') : const <Map<String, dynamic>>[];
    final childRole = rows.map(AuthUser.roleOf).whereType<UserRole>().firstOrNull;
    if (childRole == UserRole.subDealer) return UserRole.dealer;
    if (childRole == UserRole.dealer) return UserRole.admin;
    // TODO(api): an Admin with no dealers and a Dealer with no sub dealers
    // look the same here; the login response should send user_type.
    throw const AppException(
      'Login worked, but the server did not send the user type (user_type). '
      'Ask the backend to add it to the login response.',
    );
  }

  static String? _findToken(Map<String, dynamic> body) {
    for (final source in [body, if (body['data'] case final Map<String, dynamic> d) d]) {
      final token = _firstText([source['token'], source['key'], source['access'], source['auth_token']]);
      if (token != null) return token;
      if (source['token'] case final Map<String, dynamic> nested) {
        final inner = _firstText([nested['key'], nested['access'], nested['token']]);
        if (inner != null) return inner;
      }
    }
    return null;
  }

  static Map<String, dynamic> _findUser(Map<String, dynamic> body) {
    final data = body['data'] is Map<String, dynamic> ? body['data'] as Map<String, dynamic> : null;
    for (final candidate in [body['user'], data?['user'], data]) {
      if (candidate is Map<String, dynamic>) return candidate;
    }
    return body;
  }

  /// The user of the saved session, or null when there is none.
  Future<AuthUser?> me() async {
    final stored = await _storage.readToken();
    final token = stored == null ? null : ApiClient.bareToken(stored);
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
