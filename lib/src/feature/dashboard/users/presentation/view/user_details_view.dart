import 'package:management_app/import_bindings.dart';

/// Reads the user from UsersCubit by id, so edits / blocks show up immediately.
class UserDetailsView extends StatelessWidget {
  const UserDetailsView({super.key, required this.role, required this.userId});

  final UserRole role;
  final String userId;

  void _edit(BuildContext context, ManagedUser user) {
    final cubit = context.read<UsersCubit>();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider.value(value: cubit, child: UserFormView(role: role, user: user)),
      ),
    );
  }

  Future<void> _toggleBlock(BuildContext context, ManagedUser user) async {
    final block = !user.isBlocked;
    final ok = await ConfirmDialog.show(
      context,
      title: block ? 'Block ${user.username}?' : 'Unblock ${user.username}?',
      message: block
          ? 'This user and everyone under them will be logged out and blocked.'
          : 'This user will be able to log in again.',
      confirmText: block ? 'Block' : 'Unblock',
      icon: block ? Icons.block_rounded : Icons.lock_open_rounded,
      isDestructive: block,
    );
    if (!ok || !context.mounted) return;
    final error = await context.read<UsersCubit>().toggleBlock(user);
    if (context.mounted && error != null) AppSnack.show(context, error);
  }

  Future<void> _delete(BuildContext context, ManagedUser user) async {
    final ok = await ConfirmDialog.show(
      context,
      title: 'Delete ${user.username}?',
      message: 'This user and everyone under them will be removed.',
      confirmText: 'Delete',
      icon: Icons.delete_outline_rounded,
      isDestructive: true,
    );
    if (!ok || !context.mounted) return;
    final navigator = Navigator.of(context);
    final error = await context.read<UsersCubit>().delete(user);
    if (!context.mounted) return;
    error == null ? navigator.pop() : AppSnack.show(context, error);
  }

  @override
  Widget build(BuildContext context) {
    final user = context.select((UsersCubit c) => c.state.byId(userId));
    final isBusy = context.select((UsersCubit c) => c.state.isBusy);

    // Deleted: screen is popping.
    if (user == null) return Scaffold(backgroundColor: AppColors.background);

    final statusColor = user.isBlocked ? AppColors.danger : AppColors.success;
    const divider = Divider(height: 1, color: AppColors.borderNeutral);

    return GameScreen(
      title: '${user.role.label} Details',
      showGameChip: false,
      body: AbsorbPointer(
        absorbing: isBusy,
        child: ListView(
          padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 24.h),
          children: [
            Center(child: UserAvatar(user: user, size: 80, showStatusDot: true)),
            AppStyles.spacing12.verticalSpace,
            Center(
              child: Text(
                user.username,
                style: AppStyles.text24Px.w800.dark,
              ),
            ),
            AppStyles.spacing8.verticalSpace,
            Center(child: StatusPill(label: user.status.label, color: statusColor, uppercase: true, large: true)),
            AppStyles.spacing24.verticalSpace,

            const SectionLabel('Account Information'),
            AppCard(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
              child: Column(
                children: [
                  InfoRow(label: 'Username', value: user.username),
                  divider,
                  InfoRow(label: 'Status', value: user.status.label, valueColor: statusColor, dot: statusColor),
                  divider,
                  InfoRow(label: 'Role', value: user.role.label),
                  divider,
                  InfoRow(label: 'Games', value: user.gamesText),
                ],
              ),
            ),
            AppStyles.spacing24.verticalSpace,

            const SectionLabel('Management'),
            Button.outlined(
              title: 'Edit ${user.role.label}',
              icon: Icons.edit_outlined,
              onTap: () => _edit(context, user),
            ),
            AppStyles.spacing8.verticalSpace,
            Button.outlined(
              title: user.isBlocked ? 'Unblock ${user.role.label}' : 'Block ${user.role.label}',
              icon: user.isBlocked ? Icons.lock_open_rounded : Icons.block_rounded,
              color: AppColors.warning,
              onTap: () => _toggleBlock(context, user),
            ),
            AppStyles.spacing8.verticalSpace,
            Button.tonal(
              title: 'Delete ${user.role.label}',
              icon: Icons.delete_outline_rounded,
              color: AppColors.danger,
              onTap: () => _delete(context, user),
            ),
            if (isBusy) ...[
              AppStyles.spacing16.verticalSpace,
              const Center(child: CircularProgressIndicator()),
            ],
          ],
        ),
      ),
    );
  }
}
