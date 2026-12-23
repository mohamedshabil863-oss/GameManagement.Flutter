import 'package:management_app/import_bindings.dart';

/// "Exit App?" confirm. Usage: `if (await AppExitDialog.show(context)) ...`
abstract final class AppExitDialog {
  static Future<bool> show(BuildContext context) => ConfirmDialog.show(
        context,
        title: 'Exit App',
        message: 'Do you want to close the app?',
        confirmText: 'Exit',
        icon: Icons.exit_to_app_rounded,
        isDestructive: true,
      );
}

/// Wrap a root screen (Dashboard, Choose Game) so the Android back button
/// asks before closing the app. [enabled] false = normal back behaviour.
class AppExitScope extends StatelessWidget {
  const AppExitScope({super.key, required this.child, this.enabled = true});

  final Widget child;
  final bool enabled;

  Future<void> _onBack(BuildContext context, bool didPop) async {
    if (didPop) return;
    final exit = await AppExitDialog.show(context);
    if (exit) await SystemNavigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    if (!enabled) return child;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) => _onBack(context, didPop),
      child: child,
    );
  }
}