/// Global session settings (Logout Time screen).
class SecuritySettings {
  const SecuritySettings({this.idleLogoutMinutes = 30, this.purgeMinutes = 0});

  /// Auto logout after this many idle minutes. 0 = never.
  final int idleLogoutMinutes;

  /// Minutes before inactive users are purged. 0 = never.
  final int purgeMinutes;

  Map<String, dynamic> toJson() => {'idleLogoutMinutes': idleLogoutMinutes, 'purgeMinutes': purgeMinutes};
}
