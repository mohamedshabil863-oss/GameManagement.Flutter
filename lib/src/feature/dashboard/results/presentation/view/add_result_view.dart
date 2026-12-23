import 'package:management_app/import_bindings.dart';

/// Master: Add Result. Main prizes + 30 complimentary numbers on one page,
/// plus shortcuts to First Price / Other Main Prices / Complimentary pages.
class AddResultView extends StatelessWidget {
  const AddResultView({super.key});

  @override
  Widget build(BuildContext context) {
    final game = context.read<GameCubit>().state.selected ?? Game.dr1;
    return BlocProvider(
      create: (_) => ResultCubit(game: game)..load(),
      child: const _AddResultBody(),
    );
  }
}

class _AddResultBody extends StatefulWidget {
  const _AddResultBody();

  @override
  State<_AddResultBody> createState() => _AddResultBodyState();
}

class _AddResultBodyState extends State<_AddResultBody> {
  final _prizes = {for (final t in ResultTier.values) t: TextEditingController()};
  final _comps = List.generate(DrawResult.complimentaryCount, (_) => TextEditingController());

  ResultCubit get _cubit => context.read<ResultCubit>();

  @override
  void dispose() {
    for (final c in [..._prizes.values, ..._comps]) {
      c.dispose();
    }
    super.dispose();
  }

  void _fill(DrawResult? r) {
    for (final t in ResultTier.values) {
      _prizes[t]!.text = r?.prize(t) ?? '';
    }
    for (var i = 0; i < _comps.length; i++) {
      _comps[i].text = r?.complimentaryAt(i) ?? '';
    }
  }

  void _open(Widget page) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => BlocProvider.value(value: _cubit, child: page)),
    );
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    final error = await _cubit.save(
      prizes: {for (final e in _prizes.entries) e.key: e.value.text.trim()},
      complimentary: [for (final c in _comps) c.text.trim()],
    );
    if (!mounted) return;
    AppSnack.show(context, error ?? 'Result saved');
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ResultCubit, ResultState>(
      listenWhen: (a, b) => a.result != b.result,
      listener: (_, s) => _fill(s.result),
      builder: (context, s) {
        final gap = AppStyles.spacing12.verticalSpace;
        return GameScreen(
          title: 'Add Result',
          bottom: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Button.filled(
                title: 'Save Results',
                icon: Icons.check_circle_outline_rounded,
                isLoading: s.isSaving,
                isDisabled: s.isLoading,
                onTap: _save,
              ),
              CancelButton(enabled: !s.isSaving, label: 'Cancel & Discard Changes'),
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
              Text('Add Result', style: AppStyles.text24Px.w800.dark),
              AppStyles.spacing4.verticalSpace,
              Text(
                'Enter official draw winning numbers and all ${DrawResult.complimentaryCount} complementary tier assignments.',
                style: AppStyles.text13Px.w500.secondary,
              ),
              AppStyles.spacing16.verticalSpace,
              MenuRow(
                icon: Icons.emoji_events_outlined,
                title: 'First Price',
                subtitle: 'Top Tier Winner',
                tint: AppColors.primaryTint,
                trailing: StatusPill(label: 'Top Tier', color: AppColors.primary, showDot: false),
                onTap: () => _open(const PrizeEntryView.first()),
              ),
              gap,
              MenuRow(
                icon: Icons.workspace_premium_outlined,
                title: 'Other Main Prices',
                subtitle: 'Second through Fifth Tiers',
                tint: AppColors.primaryTint,
                trailing: StatusPill(label: '4 Tiers', color: AppColors.primary, showDot: false),
                onTap: () => _open(const PrizeEntryView.others()),
              ),
              gap,
              MenuRow(
                icon: Icons.format_list_numbered_rounded,
                title: 'Complimentary',
                subtitle: 'Series of secondary prizes',
                tint: AppColors.prize4,
                color: AppColors.success,
                trailing: StatusPill(
                  label: '${DrawResult.complimentaryCount} Tiers',
                  color: AppColors.success,
                  showDot: false,
                ),
                onTap: () => _open(const ComplimentaryEntryView()),
              ),
              AppStyles.spacing16.verticalSpace,
              AppCard(
                child: DateField(
                  label: 'Draw Date',
                  requiredLabel: true,
                  value: s.date,
                  endTime: DateTime.now().endOfDay,
                  enabled: !s.isSaving,
                  onChanged: (d) => d == null ? null : _cubit.load(d),
                ),
              ),
              if (s.isLoading) ...[
                AppStyles.spacing8.verticalSpace,
                const LinearProgressIndicator(minHeight: 2),
              ],
              AppStyles.spacing20.verticalSpace,
              const ResultSectionHeader(
                title: 'Main Prize Results',
                badge: '5 Tiers',
                subtitle: 'First through fifth winning prize allocations',
              ),
              gap,
              for (final t in ResultTier.values) ...[
                PrizeInputRow(tier: t, controller: _prizes[t]!),
                AppStyles.spacing8.verticalSpace,
              ],
              AppStyles.spacing12.verticalSpace,
              ResultSectionHeader(
                title: 'Complementary Results',
                badge: '${DrawResult.complimentaryCount} Entries',
                badgeColor: AppColors.success,
                subtitle: 'Complete series of secondary complementary price entries.',
              ),
              gap,
              ComplimentaryTable(controllers: _comps),
            ],
          ),
        );
      },
    );
  }
}