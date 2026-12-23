import 'package:management_app/import_bindings.dart';

enum UserStatus {
  active,
  blocked;

  String get label => this == active ? 'Active' : 'Blocked';
  String get apiValue => name.toUpperCase();
  bool get isBlocked => this == blocked;

  static UserStatus fromApi(String? v) => v == 'BLOCKED' ? blocked : active;
}

/// A child user (Admin / Dealer / Sub Dealer) as seen by its parent.
class ManagedUser {
  const ManagedUser({
    required this.id,
    required this.username,
    required this.role,
    this.status = UserStatus.active,
    this.games = const [],
    this.permissions = const {},
  });

  final String id;
  final String username;
  final UserRole role;
  final UserStatus status;
  final List<Game> games;
  final Set<UserPermission> permissions;

  bool get isBlocked => status.isBlocked;
  String get initial => username.isEmpty ? '?' : username[0].toUpperCase();
  String get gamesText => games.isEmpty ? 'No games' : games.map((g) => g.label).join(' • ');

  ManagedUser copyWith({
    String? username,
    UserStatus? status,
    List<Game>? games,
    Set<UserPermission>? permissions,
  }) =>
      ManagedUser(
        id: id,
        username: username ?? this.username,
        role: role,
        status: status ?? this.status,
        games: games ?? this.games,
        permissions: permissions ?? this.permissions,
      );

  /// User object from GET /core/list/users/ or the edit / create response.
  /// [fallback] fills what the response leaves out (edit returns no id or role).
  factory ManagedUser.fromServer(Map<String, dynamic> json, {ManagedUser? fallback}) {
    final games = json['games'];
    return ManagedUser(
      id: json.containsKey('id') ? json.str('id') : fallback?.id ?? '',
      username: json.containsKey('username') ? json.str('username') : fallback?.username ?? '',
      role: UserRole.fromApi(json['user_type'] as String?) ?? fallback?.role ?? UserRole.subDealer,
      status: json.flag('blocked') ? UserStatus.blocked : UserStatus.active,
      games: games is List
          ? [for (final g in games) if (Game.fromApi(g) case final game?) game]
          : fallback?.games ?? const [],
      permissions: UserPermission.fromUserJson(json),
    );
  }
}
