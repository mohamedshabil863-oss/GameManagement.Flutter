import 'package:management_app/import_bindings.dart';

/// Login session, kept in encrypted storage (Android Keystore).
///
/// Only the API token and the signed-in user's profile (role, games and
/// switches, as returned at login) are stored. The server still decides
/// what the user may do on every request.
class AuthStorage {
  AuthStorage._();

  static final instance = AuthStorage._();

  static const _tokenKey = 'auth_token';
  static const _roleKey = 'auth_role';
  static const _userKey = 'auth_user';

  final _storage = const FlutterSecureStorage();

  Future<void> save({required String token, required UserRole role}) async {
    await _storage.write(key: _tokenKey, value: token);
    await _storage.write(key: _roleKey, value: role.apiValue);
  }

  Future<String?> readToken() => _storage.read(key: _tokenKey);

  Future<UserRole?> readRole() async => UserRole.fromApi(await _storage.read(key: _roleKey));

  Future<bool> hasSession() async {
    final token = await readToken();
    return token != null && token.isNotEmpty;
  }

  Future<void> saveUser(String json) => _storage.write(key: _userKey, value: json);

  Future<String?> readUser() => _storage.read(key: _userKey);

  Future<void> clear() async {
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _roleKey);
    await _storage.delete(key: _userKey);
  }
}
