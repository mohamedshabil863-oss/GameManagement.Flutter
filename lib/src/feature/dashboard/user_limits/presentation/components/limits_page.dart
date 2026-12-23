import 'package:management_app/import_bindings.dart';

/// Common layout of the limit screens: intro, user and game pickers, then
/// [content] once the selected user's limits are loaded.
class LimitsPage extends StatelessWidget {
  const LimitsPage({
    super.key,
    required this.title,
    required this.chip,
    required this.description,
    required this.childRole,
    required this.content,
    this.footer = const [],
  });

  final String title;
  final String chip;
  final String description;
  final UserRole childRole;

  /// Shown only when a user + game are selected and limits are loaded.
  final Widget Function(BuildContext context, UserLimitsState state) content;

  /// Always shown at the end (e.g. Active Sale Limits list).
  final List<Widget> footer;

  @override
  Widget build(BuildContext context) {
    return GameScreen(
      title: title,
      showGameChip: false,
      body: BlocBuilder<UserLimitsCubit, UserLimitsState>(
        builder: (context, state) {
          final Widget main;
          if (state.isLoadingUsers || state.isLoading) {
            main = Padding(
              padding: EdgeInsets.only(top: 40.h),
              child: const Center(child: CircularProgressIndicator()),
            );
          } else if (state.users.isEmpty || (state.error != null && state.limits == null)) {
            main = state.users.isEmpty && state.error == null
                ? const EmptyState()
                : EmptyState.error(
                    message: state.error,
                    onRetry: context.read<UserLimitsCubit>().init,
                  );
          } else if (!state.isReady) {
            main = const SizedBox.shrink();
          } else {
            main = content(context, state);
          }

          return ListView(
            padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 24.h),
            children: [
              LimitsIntro(chip: chip, description: description),
              UserGameSelector(childRole: childRole),
              AppStyles.spacing12.verticalSpace,
              main,
              ...footer,
            ],
          );
        },
      ),
    );
  }
}
