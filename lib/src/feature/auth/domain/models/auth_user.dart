import 'package:management_app/import_bindings.dart';

/// The signed-in user.
@immutable
class AuthUser {
  const AuthUser({
    required this.id,
    required this.name,
    required this.username,
    required this.role,
    this.games = const [],
    this.permissions = const {},
    this.idleLogoutMinutes = 0,
  });

  /// User object from the login response.
  factory AuthUser.fromServer(Map<String, dynamic> json) {
    final type = json.str('user_type').isNotEmpty ? json.str('user_type') : json.str('role');
    final role = UserRole.fromApi(type.toUpperCase().replaceAll(' ', '_'));
    if (role == null) {
      throw AppException(
        type.isEmpty
            ? 'Login worked, but the server did not send the user type (user_type).'
            : 'Unknown user type "$type".',
      );
    }

    final fullName = json.str('full_name').trim();
    final name = fullName.isNotEmpty ? fullName : '${json.str('first_name')} ${json.str('last_name')}'.trim();
    final games = json['games'] is List
        ? [for (final g in json['games'] as List) if (Game.fromApi(g) case final game?) game]
        : Game.values;

    return AuthUser(
      id: json.containsKey('id') ? json.str('id') : json.str('user_id'),
      name: name.isEmpty ? json.str('username') : name,
      username: json.str('username'),
      role: role,
      // Master owns every game; the server still checks access per request.
      games: role == UserRole.master ? Game.values : games,
      permissions: UserPermission.fromUserJson(json),
      idleLogoutMinutes: json.integer('idle_logout_minutes'),
    );
  }

  /// Format kept in secure storage between launches (see [toJson]).
  factory AuthUser.fromJson(Map<String, dynamic> json) => AuthUser(
        id: json.str('id'),
        name: json.str('name'),
        username: json.str('username'),
        role: UserRole.fromApi(json['role'] as String?) ?? UserRole.subDealer,
        games: [
          for (final code in json['games'] as List? ?? const [])
            if (Game.fromCode('$code') case final game?) game,
        ],
        permissions: {
          for (final key in json['permissions'] as List? ?? const [])
            if (UserPermission.fromApi('$key') case final permission?) permission,
        },
        idleLogoutMinutes: json.integer('idleLogoutMinutes'),
      );

  final String id;
  final String name;
  final String username;
  final UserRole role;

  /// Games allotted by the parent. Master has all of them.
  final List<Game> games;

  /// Switches the parent turned on for this user.
  final Set<UserPermission> permissions;

  /// Auto logout after this many idle minutes, set by Master. 0 = off.
  final int idleLogoutMinutes;

  bool can(UserPermission permission) => permissions.contains(permission);

  bool get showMyProfile => can(UserPermission.myProfile);

  bool get showMyCommission => can(UserPermission.myCommission);

  Duration? get idleTimeout => idleLogoutMinutes > 0 ? Duration(minutes: idleLogoutMinutes) : null;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'username': username,
        'role': role.apiValue,
        'games': [for (final g in games) g.code],
        'permissions': [for (final p in permissions) p.name],
        'idleLogoutMinutes': idleLogoutMinutes,
      };
}
