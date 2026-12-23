import 'package:management_app/import_bindings.dart';

/// Live Monitor (Master, Admin): numbers whose booked count reached the
/// Set Monitor value. Refreshes every 30 seconds.
class MonitorView extends StatelessWidget {
  const MonitorView({super.key, required this.role});

  final UserRole role;

  @override
  Widget build(BuildContext context) {
    final game = context.read<GameCubit>().state.selected ?? Game.dr1;
    return BlocProvider(
      create: (_) => MonitorCubit(game: game)..startLive(),
      child: _MonitorBody(canClear: role == UserRole.master),
    );
  }
}

class _MonitorBody extends StatelessWidget {
  const _MonitorBody({required this.canClear});

  final bool canClear;

  Future<void> _clear(BuildContext context) async {
    final ok = await ConfirmDialog.show(
      context,
      title: 'Clear monitor?',
      message: 'All numbers will be removed from the live monitor list.',
      confirmText: 'Clear',
      icon: Icons.delete_sweep_outlined,
      isDestructive: true,
    );
    if (!ok || !context.mounted) return;
    final error = await context.read<MonitorCubit>().clear();
    if (context.mounted) AppSnack.show(context, error ?? 'Monitor cleared');
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MonitorCubit, MonitorState>(
      builder: (context, s) {
        final cubit = context.read<MonitorCubit>();
        final color = s.game.dark;
        final gap = AppStyles.spacing14.verticalSpace;

        return GameScreen(
          title: 'Monitor',
          body: RefreshIndicator(
            color: color,
            onRefresh: cubit.loadLive,
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                AppStyles.screenGutter.w,
                AppStyles.spacing12.h,
                AppStyles.screenGutter.w,
                AppStyles.spacing24.h,
              ),
              children: [
                Text('Live Monitor', style: AppStyles.text22Px.w800.dark),
                AppStyles.spacing4.verticalSpace,
                Text(
                  'Real-time draw booking aggregation and category ledger tracking.',
                  style: AppStyles.text13Px.w500.secondary,
                ),
                gap,
                MonitorDateCard(date: DateTime.now(), updatedAt: s.updatedAt),
                gap,
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      CustomDropDown<LskFilter>(
                        label: 'Type / Category',
                        dropdownItem: LskFilter.values,
                        value: s.lsk,
                        itemLabel: (l) => l.label,
                        onChanged: (v) => cubit.setLsk(v ?? LskFilter.all),
                      ),
                      AppStyles.spacing16.verticalSpace,
                      Row(
                        children: [
                          Expanded(
                            child: Button.outlined(
                              title: 'Reset',
                              color: color,
                              isDisabled: s.isLoading,
                              onTap: cubit.resetFilter,
                            ),
                          ),
                          AppStyles.spacing12.horizontalSpace,
                          Expanded(
                            child: Button.filled(
                              title: 'Apply Filter',
                              color: color,
                              isLoading: s.isLoading,
                              onTap: cubit.loadLive,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                gap,
                if (s.error != null)
                  EmptyState.error(message: s.error, onRetry: cubit.loadLive)
                else if (s.isLoading && s.updatedAt == null)
                  Padding(
                    padding: EdgeInsets.symmetric(
                      vertical: AppStyles.spacing48.h,
                    ),
                    child: Center(
                      child: CircularProgressIndicator(color: color),
                    ),
                  )
                else
                  MonitorTable(entries: s.entries, color: color),
                if (canClear && s.entries.isNotEmpty) ...[
                  gap,
                  Button.outlined(
                    title: 'Clear Monitor',
                    icon: Icons.delete_sweep_outlined,
                    color: AppColors.danger,
                    onTap: () => _clear(context),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
