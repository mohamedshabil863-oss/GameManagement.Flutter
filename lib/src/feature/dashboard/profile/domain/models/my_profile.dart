import 'package:management_app/import_bindings.dart';

/// The logged-in user (Admin, Dealer or Sub Dealer).
class MyProfile {
  const MyProfile({
    required this.name,
    required this.username,
    required this.role,
    this.games = const [],
  });

  final String name;
  final String username;
  final UserRole role;

  /// Games allotted by the parent.
  final List<Game> games;

  /// Who sets this user's limits.
  String get parentLabel => switch (role) {
        UserRole.admin => 'Master',
        UserRole.dealer => 'Admin',
        UserRole.subDealer => 'Dealer',
        UserRole.master => 'System',
      };

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    return parts.take(2).map((p) => p[0].toUpperCase()).join();
  }
}