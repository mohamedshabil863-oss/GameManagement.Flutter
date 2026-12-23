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

  /// Body for POST /core/user_creation/ and PATCH /core/user/edit/:id/.
  Map<String, dynamic> toJson() => {
        'username': username,
        if (password case final password? when password.isNotEmpty) 'password': password,
        'games': [for (final g in games) g.apiId],
        ...UserPermission.toUserJson(permissions),
      };
}
