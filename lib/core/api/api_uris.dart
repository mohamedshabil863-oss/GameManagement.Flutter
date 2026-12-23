import 'package:management_app/import_bindings.dart';

/// REST endpoints of the backend (Express, /api/v1).
abstract final class ApiUris {
  static const _base = AppEnv.baseUrl;

  // Auth
  static const login = '$_base/auth/login';
  static const me = '$_base/auth/me';
  static const logout = '$_base/auth/logout';
  static const changePassword = '$_base/auth/change-password';

  // Users
  static const users = '$_base/users';
  static String user(String id) => '$users/$id';
  static String userStatus(String id) => '$users/$id/status';

  // Games
  static const games = '$_base/games';
}
