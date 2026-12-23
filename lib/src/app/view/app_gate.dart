import 'package:management_app/import_bindings.dart';

/// First screen for the current auth state: a blank screen while the
/// session is restored, then Login or Home.
class AppGate extends StatelessWidget {
  const AppGate({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listenWhen: (previous, current) => previous.user != current.user,
      listener: (context, state) {
        final games = context.read<GameCubit>();
        final user = state.user;
        if (user != null) {
          games.setAllotted(user.games);
          return;
        }
        // Logged out (button, idle timeout or 401): close every open screen
        // and forget this user's games.
        Navigator.of(context).popUntil((route) => route.isFirst);
        unawaited(games.reset());
      },
      buildWhen: (previous, current) => previous.status != current.status || previous.user != current.user,
      builder: (context, state) => switch (state.status) {
        AuthStatus.unknown => Scaffold(backgroundColor: AppColors.background),
        AuthStatus.unauthenticated => const LoginView(),
        AuthStatus.authenticated => HomeView(user: state.user!),
      },
    );
  }
}
