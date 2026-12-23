import 'package:management_app/import_bindings.dart';

/// Data sent on create / edit.
class UserDraft {
  const UserDraft({
    required this.username,
    required this.permissions,
    required this.games,
    this.password,
  });

  final String username;

  /// Null or empty on edit = keep current password.
  final String? password;
  final Set<UserPermission> permissions;
  final List<Game> games;

  Map<String, dynamic> toJson() => {
        'username': username,
        if (password != null && password!.isNotEmpty) 'password': password,
        'permissions': {for (final p in permissions) p.apiKey: true},
        'allottedGames': games.map((g) => g.code).toList(),
      };
}
