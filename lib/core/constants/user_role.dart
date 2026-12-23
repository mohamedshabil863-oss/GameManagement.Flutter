/// User hierarchy: Master > Admin > Dealer > Sub Dealer.
/// `apiValue` matches the backend role string.
enum UserRole {
  master('MASTER', 'Master'),
  admin('ADMIN', 'Admin'),
  dealer('DEALER', 'Dealer'),
  subDealer('SUB_DEALER', 'Sub Dealer');

  const UserRole(this.apiValue, this.label);

  final String apiValue;

  /// "Master", "Sub Dealer"
  final String label;

  /// The role this role creates and manages. Sub Dealer manages nobody.
  UserRole? get childRole => switch (this) {
        UserRole.master => UserRole.admin,
        UserRole.admin => UserRole.dealer,
        UserRole.dealer => UserRole.subDealer,
        UserRole.subDealer => null,
      };

  bool get canManageUsers => childRole != null;

  /// Only Dealer and Sub Dealer book numbers.
  bool get canBook => this == UserRole.dealer || this == UserRole.subDealer;

  static UserRole? fromApi(String? value) {
    for (final role in UserRole.values) {
      if (role.apiValue == value) return role;
    }
    return null;
  }
}