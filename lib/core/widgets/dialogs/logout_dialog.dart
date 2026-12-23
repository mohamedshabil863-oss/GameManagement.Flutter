import 'package:management_app/import_bindings.dart';

/// Usage: `if (await LogoutDialog.show(context)) { ... }`
abstract final class LogoutDialog {
  static Future<bool> show(BuildContext context) => ConfirmDialog.show(
        context,
        title: 'Logout',
        message: 'Are you sure you want to logout?',
        confirmText: 'Logout',
        icon: Icons.logout_rounded,
        isDestructive: true,
      );
}
