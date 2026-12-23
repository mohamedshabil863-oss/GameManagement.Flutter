import 'package:management_app/import_bindings.dart';

/// Permission switches on Create / Edit user. New users start with every
/// switch OFF. Admin gets all 5; Dealer and Sub Dealer get 4 (no Today).
/// [apiKey] must match the backend (src/constants/permissions.js).
enum UserPermission {
  myProfile('Show My Profile'),
  dayTotal('Day Total'),
  screenshot('Screenshot'),
  myCommission('My Commission'),
  today('Today');

  const UserPermission(this.label);
  final String label;

  String get apiKey => name;

  static UserPermission? fromApi(String? key) {
    for (final p in values) {
      if (p.name == key) return p;
    }
    return null;
  }

  /// Switches shown when creating or editing a [child] user.
  static List<UserPermission> forChild(UserRole child) => switch (child) {
        UserRole.master => const [],
        UserRole.admin => values,
        UserRole.dealer || UserRole.subDealer => const [myProfile, dayTotal, screenshot, myCommission],
      };
}