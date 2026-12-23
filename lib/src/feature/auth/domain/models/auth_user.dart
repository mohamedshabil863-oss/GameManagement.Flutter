import 'package:management_app/import_bindings.dart';

/// The logged-in user, from POST /auth/login or GET /auth/me.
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

  factory AuthUser.fromJson(Map<String, dynamic> json) => AuthUser(
        id: '${json['id'] ?? ''}',
        name: json['name'] as String? ?? '',
        username: json['username'] as String? ?? '',
        // An unknown role gets the least access, never more.
        role: UserRole.fromApi(json['role'] as String?) ?? UserRole.subDealer,
        games: [
          for (final code in json['games'] as List? ?? const [])
            if (Game.fromCode('$code') case final Game game) game,
        ],
        permissions: {
          for (final key in json['permissions'] as List? ?? const [])
            if (UserPermission.fromApi('$key') case final UserPermission permission) permission,
        },
        idleLogoutMinutes: (json['idleLogoutMinutes'] as num?)?.toInt() ?? 0,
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
}
