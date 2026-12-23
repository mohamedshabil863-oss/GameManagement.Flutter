import 'package:management_app/import_bindings.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key, required this.user});

  /// Logged-in user from AuthCubit (role, name, permissions).
  final AuthUser user;

  UserRole get role => user.role;
  String get name => user.name;

  void _openChooseGame(BuildContext context) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => ChooseGameView(role: role)));
  }

  Future<void> _logout(BuildContext context) async {
    final ok = await LogoutDialog.show(context);
    if (!ok || !context.mounted) return;

    // AppGate closes the open screens and shows Login.
    await context.read<AuthCubit>().logout();
  }

  /// Screen for each dashboard tile.
  Widget _screenFor(AppFeature feature) => switch (feature) {
    // Users
    AppFeature.manageAdmin ||
    AppFeature.manageDealer ||
    AppFeature.manageSubDealer => ManageUsersView(role: role),

    // Booking
    AppFeature.numberBooking => NumberBookingView(role: role),

    // Reports
    AppFeature.today => ReportView(type: ReportType.today, role: role),
    AppFeature.lastSale => ReportView(type: ReportType.lastSale, role: role),
    AppFeature.salesReport => ReportView(type: ReportType.sales, role: role),
    AppFeature.winning => ReportView(type: ReportType.winning, role: role),
    AppFeature.dailyReport => ReportView(type: ReportType.daily, role: role),
    AppFeature.adminsDaily ||
    AppFeature.dealersDaily ||
    AppFeature.subDealersDaily => ReportView(
      type: ReportType.membersDaily,
      role: role,
    ),
    AppFeature.myCommission => ReportView(
      type: ReportType.commission,
      role: role,
    ),

    // Results
    AppFeature.addResult => const AddResultView(),
    AppFeature.result => const ResultView(),

    // Monitor
    AppFeature.monitor => MonitorView(role: role),
    AppFeature.setMonitor => const SetMonitorView(),

    // Profile + Settings
    AppFeature.myProfile => MyProfileView(role: role, name: name),
    AppFeature.settings => const SettingsView(),
  };

  void _openFeature(BuildContext context, AppFeature feature) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => _screenFor(feature)));
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GameCubit, GameState>(
      builder: (context, state) {
        final game = state.selected;
        if (game == null) return ChooseGameView(role: role);

        return AppExitScope(
          child: Scaffold(
            backgroundColor: AppColors.background,
            body: SafeArea(
              child: Column(
                children: [
                  DashboardTopBar(
                    game: game,
                    onGames: () => _openChooseGame(context),
                  ),
                  Expanded(
                    child: ListView(
                      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
                      children: [
                        ProfileCard(
                          game: game,
                          name: name,
                          role: role,
                          onLogout: () => _logout(context),
                        ),
                        AppStyles.spacing14.verticalSpace,
                        SessionCard(
                          game: game,
                          tickets: state.overview[game]?.tickets,
                        ),
                        AppStyles.spacing14.verticalSpace,
                        FeatureGrid(
                          features: AppFeature.forRole(
                            role,
                            showMyProfile: user.showMyProfile,
                            showMyCommission: user.showMyCommission,
                          ),
                          onTap: (f) => _openFeature(context, f),
                        ),
                        ChooseGameCard(
                          game: game,
                          onTap: () => _openChooseGame(context),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
