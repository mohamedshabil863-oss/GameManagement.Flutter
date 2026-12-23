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

  factory ManagedUser.fromJson(Map<String, dynamic> json) => ManagedUser(
        id: '${json['_id'] ?? json['id'] ?? ''}',
        username: json['username'] as String? ?? '',
        role: UserRole.fromApi(json['role'] as String?) ?? UserRole.subDealer,
        status: UserStatus.fromApi(json['status'] as String?),
        games: (json['allottedGames'] as List<dynamic>? ?? const [])
            .map((e) => Game.fromCode(e as String?))
            .whereType<Game>()
            .toList(),
        permissions: (json['permissions'] as Map<String, dynamic>? ?? const {})
            .entries
            .where((e) => e.value == true)
            .map((e) => UserPermission.fromApi(e.key))
            .whereType<UserPermission>()
            .toSet(),
      );
}
