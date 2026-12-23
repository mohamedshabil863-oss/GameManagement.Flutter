import 'package:management_app/import_bindings.dart';

/// Master: monitor value per category for the selected game.
class SetMonitorView extends StatelessWidget {
  const SetMonitorView({super.key});

  @override
  Widget build(BuildContext context) {
    final game = context.read<GameCubit>().state.selected ?? Game.dr1;
    return BlocProvider(
      create: (_) => MonitorCubit(game: game)..loadLimits(),
      child: const _SetMonitorBody(),
    );
  }
}

class _SetMonitorBody extends StatefulWidget {
  const _SetMonitorBody();

  @override
  State<_SetMonitorBody> createState() => _SetMonitorBodyState();
}

class _SetMonitorBodyState extends State<_SetMonitorBody> {
  final _controllers = {for (final l in MonitorLimits.order) l: TextEditingController()};

  /// Errors show only after the first Save tap.
  bool _showErrors = false;

  MonitorCubit get _cubit => context.read<MonitorCubit>();

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _fill(MonitorLimits? limits) {
    if (limits == null) return;
    for (final e in _controllers.entries) {
      e.value.text = '${limits.of(e.key)}';
    }
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    setState(() => _showErrors = true);
    final error = await _cubit.saveLimits({for (final e in _controllers.entries) e.key: e.value.text});
    if (!mounted) return;
    AppSnack.show(context, error ?? 'Monitor values saved');
    if (error == null) Navigator.of(context).maybePop();
  }

  static const _cols = [
    TableCol('#', flex: 2),
    TableCol('CATEGORY', flex: 4),
    TableCol('MONITOR VALUE', flex: 5, align: TextAlign.center),
  ];

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<MonitorCubit, MonitorState>(
      listenWhen: (a, b) => a.limits != b.limits,
      listener: (_, s) => _fill(s.limits),
      builder: (context, s) {
        return GameScreen(
          title: 'Set Monitor',
          bottom: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Button.filled(
                title: 'Save Monitor Settings',
                icon: Icons.check_circle_outline_rounded,
                isLoading: s.isSaving,
                isDisabled: s.limits == null,
                onTap: _save,
              ),
              CancelButton(enabled: !s.isSaving, label: 'Discard Changes'),
            ],
          ),
          body: ListView(
            padding: EdgeInsets.fromLTRB(
              AppStyles.screenGutter.w,
              AppStyles.spacing12.h,
              AppStyles.screenGutter.w,
              AppStyles.spacing24.h,
            ),
            children: [
              Text('Set Monitor', style: AppStyles.text22Px.w800.dark),
              AppStyles.spacing4.verticalSpace,
              Text(
                'Configure real-time monitoring thresholds and alert limits across lottery tiers.',
                style: AppStyles.text13Px.w500.secondary,
              ),
              AppStyles.spacing16.verticalSpace,
              if (s.error != null)
                EmptyState.error(message: s.error, onRetry: _cubit.loadLimits)
              else if (s.limits == null)
                Padding(
                  padding: EdgeInsets.symmetric(vertical: AppStyles.spacing48.h),
                  child: const Center(child: CircularProgressIndicator()),
                )
              else
                AppTable(
                  columns: _cols,
                  children: [
                    for (final (i, l) in MonitorLimits.order.indexed)
                      MonitorLimitRow(
                        position: i + 1,
                        lsk: l,
                        controller: _controllers[l]!,
                        errorText: _showErrors ? MonitorLimits.validate(_controllers[l]!.text) : null,
                        onChanged: _showErrors ? (_) => setState(() {}) : null,
                      ),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }
}