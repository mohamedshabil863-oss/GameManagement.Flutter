import 'package:management_app/import_bindings.dart';

/// Login session, kept in encrypted storage (Android Keystore).
///
/// Only the JWT and the role are stored. The role lets the app open the
/// right dashboard while /auth/me loads; the server decides what the user
/// may actually do.
class AuthStorage {
  AuthStorage._();

  static final instance = AuthStorage._();

  static const _tokenKey = 'auth_token';
  static const _roleKey = 'auth_role';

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

  Future<void> clear() async {
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _roleKey);
  }
}
