import 'package:management_app/import_bindings.dart';

/// Two cards: child user dropdown + game dropdown (that user's games only).
class UserGameSelector extends StatelessWidget {
  const UserGameSelector({super.key, required this.childRole});

  final UserRole childRole;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<UserLimitsCubit>();
    return BlocBuilder<UserLimitsCubit, UserLimitsState>(
      buildWhen: (a, b) => a.users != b.users || a.user != b.user || a.game != b.game,
      builder: (context, state) {
        return Column(
          children: [
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FieldLabel(childRole.label),
                  CustomDropDown<ManagedUser>(
                    dropdownItem: state.users,
                    value: state.user,
                    hintText: 'Select ${childRole.label}',
                    itemLabel: (u) => u.username,
                    onChanged: (u) {
                      if (u != null) cubit.selectUser(u);
                    },
                  ),
                ],
              ),
            ),
            AppStyles.spacing12.verticalSpace,
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(child: FieldLabel('Game')),
                      Padding(
                        padding: EdgeInsets.only(bottom: 6.h),
                        child: StatusPill(
                          label: 'Assigned Only',
                          color: AppColors.textSecondary,
                          background: AppColors.inputFill,
                          showDot: false,
                        ),
                      ),
                    ],
                  ),
                  CustomDropDown<Game>(
                    dropdownItem: state.games,
                    value: state.game,
                    hintText: state.user == null ? 'Select ${childRole.label} first' : 'Select Game',
                    itemLabel: (g) => g.label,
                    onChanged: (g) {
                      if (g != null) cubit.selectGame(g);
                    },
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
