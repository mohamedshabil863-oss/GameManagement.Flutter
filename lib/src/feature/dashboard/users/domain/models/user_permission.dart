import 'package:management_app/import_bindings.dart';

/// Permission switches on Create / Edit user. New users start with every
/// switch OFF. Admin gets all 5; Dealer and Sub Dealer get 4 (no Today).
/// [field] is the User field on the server.
enum UserPermission {
  myProfile('Show My Profile', 'show_my_profile'),
  dayTotal('Day Total', 'day_total', numeric: true),
  screenshot('Screenshot', 'screenshot'),
  myCommission('My Commission', 'my_commission', numeric: true),
  today('Today', 'today', numeric: true);

  const UserPermission(this.label, this.field, {this.numeric = false});
  final String label;
  final String field;

  /// The server stores this switch in a decimal field, so it is sent as 1 / 0.
  // TODO(api): ask the backend to make these boolean fields.
  final bool numeric;

  /// Switches that are on in a server user object.
  static Set<UserPermission> fromUserJson(Map<String, dynamic> json) =>
      {for (final p in values) if (json.flag(p.field)) p};

  /// Every switch for create / edit requests: booleans, or 1 / 0 for the
  /// [numeric] fields.
  static Map<String, Object> toUserJson(Set<UserPermission> enabled) => {
        for (final p in values)
          p.field: p.numeric ? (enabled.contains(p) ? 1 : 0) : enabled.contains(p),
      };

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