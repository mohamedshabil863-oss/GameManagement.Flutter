import 'package:management_app/import_bindings.dart';

import '_limits_provider.dart';

class SetSaleLimitView extends StatelessWidget {
  const SetSaleLimitView({super.key, required this.role});

  final UserRole role;

  @override
  Widget build(BuildContext context) {
    return LimitsProvider(
      role: role,
      withSaleLimits: true,
      child: _Body(childRole: role.childRole!),
    );
  }
}

class _Body extends StatefulWidget {
  const _Body({required this.childRole});
  final UserRole childRole;

  @override
  State<_Body> createState() => _BodyState();
}

class _BodyState extends State<_Body> {
  static const _presets = [10000, 25000, 50000, 100000];

  final _amount = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  void _fill(UserLimits l) {
    _amount.text = l.saleLimit == null ? '' : '${l.saleLimit}';
    setState(() => _error = null);
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    final amount = int.tryParse(_amount.text.trim()) ?? 0;
    if (amount <= 0) {
      setState(() => _error = 'Enter a sale limit');
      return;
    }
    final error = await context.read<UserLimitsCubit>().saveSaleLimit(amount);
    if (mounted) AppSnack.show(context, error ?? 'Sale limit saved');
  }

  Future<void> _delete(SaleLimit item) async {
    final ok = await ConfirmDialog.show(
      context,
      title: 'Remove sale limit?',
      message: '${item.username} • ${item.game.label}',
      confirmText: 'Remove',
      icon: Icons.delete_outline_rounded,
      isDestructive: true,
    );
    if (!ok || !mounted) return;
    final error = await context.read<UserLimitsCubit>().deleteSaleLimit(item);
    if (mounted && error != null) AppSnack.show(context, error);
  }

  @override
  Widget build(BuildContext context) {
    final saleLimits = context.select((UserLimitsCubit c) => c.state.saleLimits);

    return BlocListener<UserLimitsCubit, UserLimitsState>(
      listenWhen: (a, b) => b.limits != null && a.limits != b.limits,
      listener: (_, s) => _fill(s.limits!),
      child: LimitsPage(
        title: 'Set Sale Limit',
        chip: 'Sale Limit',
        description: 'Configure maximum allowable ticket sales threshold for assigned games.',
        childRole: widget.childRole,
        content: (context, state) => Column(
          children: [
            AppCard(
              title: 'Sale Limit',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  WordField(
                    controller: _amount,
                    label: 'Sale Limit (Points / Currency)',
                    hintText: '50000',
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    errorText: _error,
                    suffixIcon: Padding(
                      padding: EdgeInsets.only(right: AppStyles.spacing12.w),
                      child: StatusPill(label: 'PTS', color: AppColors.primary, showDot: false),
                    ),
                    onChanged: (_) => setState(() => _error = null),
                  ),
                  AppStyles.spacing12.verticalSpace,
                  PresetPills(
                    values: _presets,
                    selected: int.tryParse(_amount.text),
                    onTap: (v) => setState(() {
                      _amount.text = '$v';
                      _error = null;
                    }),
                  ),
                ],
              ),
            ),
            AppStyles.spacing16.verticalSpace,
            Button.filled(title: 'Save Limit', icon: Icons.check_rounded, isLoading: state.isSaving, onTap: _save),
          ],
        ),
        footer: [
          AppStyles.spacing24.verticalSpace,
          SectionLabel(
            'Active Sale Limits',
            trailing: Text(
              '${saleLimits.length}',
              style: AppStyles.text11Px.w700.primary,
            ),
          ),
          if (saleLimits.isEmpty)
            const EmptyState()
          else
            for (final item in saleLimits) ...[
              SaleLimitTile(item: item, onDelete: () => _delete(item)),
              AppStyles.spacing10.verticalSpace,
            ],
        ],
      ),
    );
  }
}
