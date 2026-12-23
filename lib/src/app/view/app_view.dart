import 'package:management_app/import_bindings.dart';

class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> with WidgetsBindingObserver {
  late final AuthCubit _auth = AuthCubit()..restore();

  @override
  void initState() {
    super.initState();
    ApiClient.instance.configure(token: () => _auth.token, onUnauthorized: _auth.sessionExpired);
    WidgetsBinding.instance.addObserver(this);
    AppThemes.setSystemUIOverlay();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _auth.close();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(_auth.refreshSession());
  }

  @override
  Widget build(BuildContext context) {
    return FeggyApp(
      token: () => _auth.token,
      onTokenError: _auth.sessionExpired,
      child: Sizer.init(
        child: MultiBlocProvider(
          providers: [
            BlocProvider.value(value: _auth),
            BlocProvider(create: (_) => GameCubit()),
          ],
          // Every screen takes its colours from the selected game. Keying the
          // MaterialApp by game rebuilds the tree, const widgets included.
          child: BlocBuilder<GameCubit, GameState>(
            buildWhen: (previous, current) => previous.selected != current.selected,
            builder: (context, state) {
              AppPalette.apply(state.selected);
              return MaterialApp(
                key: ValueKey(state.selected),
                title: 'Game Management',
                debugShowCheckedModeBanner: false,
                theme: AppThemes.light,
                themeMode: ThemeMode.light,
                builder: (context, child) => AppShield(child: child ?? const SizedBox.shrink()),
                home: const AppGate(),
              );
            },
          ),
        ),
      ),
    );
  }
}
