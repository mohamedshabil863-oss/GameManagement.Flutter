import 'package:management_app/import_bindings.dart';

/// Sits above every route: blocks the app when [AppGuard] reports a threat
/// and runs the idle logout for signed-in users.
class AppShield extends StatelessWidget {
  const AppShield({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<SecurityThreat?>(
      valueListenable: AppGuard.threat,
      builder: (context, threat, _) {
        if (threat != null) return SecurityBlockedView(threat: threat);

        final user = context.select((AuthCubit cubit) => cubit.state.isLoggedIn ? cubit.state.user : null);
        return SessionTimeout(
          timeout: user?.idleTimeout,
          onTimeout: context.read<AuthCubit>().idleTimeout,
          child: child,
        );
      },
    );
  }
}
