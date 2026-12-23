import 'package:management_app/import_bindings.dart';

/// Common layout of the per-game settings screens. [content] is built once
/// the settings are loaded.
class SettingsBody extends StatelessWidget {
  const SettingsBody({super.key, required this.title, required this.content});

  final String title;
  final Widget Function(BuildContext context, SettingsState state) content;

  @override
  Widget build(BuildContext context) {
    return GameScreen(
      title: title,
      body: BlocBuilder<SettingsCubit, SettingsState>(
        builder: (context, state) {
          final Widget main;
          if (state.isLoading) {
            main = Padding(
              padding: EdgeInsets.only(top: 40.h),
              child: const Center(child: CircularProgressIndicator()),
            );
          } else if (!state.isReady) {
            main = EmptyState.error(message: state.error, onRetry: context.read<SettingsCubit>().load);
          } else {
            main = content(context, state);
          }

          return ListView(
            padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
            children: [
              GameIdentityCard(game: state.game, bookingEnabled: state.settings?.bookingEnabled),
              AppStyles.spacing16.verticalSpace,
              main,
            ],
          );
        },
      ),
    );
  }
}

/// Opens a settings sub-screen with the same SettingsCubit.
void openSettingsScreen(BuildContext context, Widget screen) {
  final cubit = context.read<SettingsCubit>();
  Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => BlocProvider.value(value: cubit, child: screen)),
  );
}
