import 'package:management_app/import_bindings.dart';

/// Game picker. Pushed from the dashboard it pops after a selection; shown
/// by [HomeView] before any game is picked, Home simply rebuilds.
class ChooseGameView extends StatefulWidget {
  const ChooseGameView({super.key, required this.role});

  /// Logged-in user's role (from AuthCubit via HomeView).
  final UserRole role;

  @override
  State<ChooseGameView> createState() => _ChooseGameViewState();
}

class _ChooseGameViewState extends State<ChooseGameView> {
  @override
  void initState() {
    super.initState();
    context.read<GameCubit>().loadOverview();
  }

  void _onSelect(Game game) {
    context.read<GameCubit>().select(game);
    final nav = Navigator.of(context);
    if (nav.canPop()) nav.pop(); // opened from Dashboard
  }

  @override
  Widget build(BuildContext context) {
    // Root screen (shown by HomeView before a game is chosen) → ask before exit.
    // Opened from Dashboard → back just closes this screen.
    return AppExitScope(
      enabled: !Navigator.of(context).canPop(),
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: BlocBuilder<GameCubit, GameState>(
            builder: (context, state) {
              final games = state.visibleGames;
              return ListView(
                padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 24.h),
                children: [
                  ChooseGameHeader(role: widget.role),
                  AppStyles.spacing16.verticalSpace,
                  if (games.isEmpty)
                    const EmptyState()
                  else
                    for (final game in games) ...[
                      GameSelectCard(
                        game: game,
                        overview: state.overview[game],
                        onTap: () => _onSelect(game),
                      ),
                      AppStyles.spacing14.verticalSpace,
                    ],
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
