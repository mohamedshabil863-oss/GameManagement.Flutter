import 'package:management_app/import_bindings.dart';

/// Master: First Price page, or Other Main Prices (Second to Fifth) page.
/// Opened from Add Result with BlocProvider.value(ResultCubit).
class PrizeEntryView extends StatefulWidget {
  const PrizeEntryView.first({super.key})
      : tiers = const [ResultTier.first],
        title = 'First Price',
        heading = 'First Price Result',
        description = "Configure and commit the primary winning tier outcome for today's draw.";

  const PrizeEntryView.others({super.key})
      : tiers = const [ResultTier.second, ResultTier.third, ResultTier.fourth, ResultTier.fifth],
        title = 'Other Prices',
        heading = 'Other Main Prices',
        description = "Enter and commit secondary winning tier specifications for today's draw.";

  final List<ResultTier> tiers;
  final String title;
  final String heading;
  final String description;

  @override
  State<PrizeEntryView> createState() => _PrizeEntryViewState();
}

class _PrizeEntryViewState extends State<PrizeEntryView> {
  late final _controllers = {for (final t in widget.tiers) t: TextEditingController()};

  ResultCubit get _cubit => context.read<ResultCubit>();

  @override
  void initState() {
    super.initState();
    _fill(_cubit.state.result);
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _fill(DrawResult? r) {
    for (final e in _controllers.entries) {
      e.value.text = r?.prize(e.key) ?? '';
    }
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    final values = {for (final e in _controllers.entries) e.key: e.value.text.trim()};
    if (values.values.any((v) => v.isEmpty)) {
      AppSnack.show(context, 'Enter all ${widget.tiers.length == 1 ? 'the number' : 'numbers'}');
      return;
    }
    final error = await _cubit.save(prizes: values);
    if (!mounted) return;
    AppSnack.show(context, error ?? '${widget.heading} saved');
    if (error == null) Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ResultCubit, ResultState>(
      listenWhen: (a, b) => a.result != b.result && !b.isSaving,
      listener: (_, s) => _fill(s.result),
      builder: (context, s) {
        final isFirst = widget.tiers.length == 1;
        return GameScreen(
          title: widget.title,
          body: ListView(
            padding: EdgeInsets.fromLTRB(
              AppStyles.screenGutter.w,
              AppStyles.spacing12.h,
              AppStyles.screenGutter.w,
              AppStyles.spacing24.h,
            ),
            children: [
              ResultSectionHeader(title: widget.heading, subtitle: widget.description),
              AppStyles.spacing16.verticalSpace,
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        IconTile(
                          icon: isFirst ? Icons.emoji_events_outlined : Icons.workspace_premium_outlined,
                        ),
                        AppStyles.spacing12.horizontalSpace,
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(isFirst ? 'First Price' : 'Second to Fifth', style: AppStyles.text16Px.w700.dark),
                              Text(
                                isFirst ? 'Top Tier Winner' : '4 Tiers',
                                style: AppStyles.text12Px.w500.secondary,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    AppStyles.spacing16.verticalSpace,
                    DateField(
                      label: 'Draw Date',
                      requiredLabel: true,
                      value: s.date,
                      endTime: DateTime.now().endOfDay,
                      enabled: !s.isSaving,
                      onChanged: (d) => d == null ? null : _cubit.load(d),
                    ),
                    const FieldHelper('Official scheduled date for round execution.'),
                    for (final t in widget.tiers) ...[
                      AppStyles.spacing14.verticalSpace,
                      WordField.number(
                        controller: _controllers[t]!,
                        label: '${t.title} Number',
                        hintText: '000',
                        maxLength: DrawResult.digits,
                        textInputAction: t == widget.tiers.last ? TextInputAction.done : TextInputAction.next,
                      ),
                    ],
                    AppStyles.spacing20.verticalSpace,
                    ResultFormActions(isSaving: s.isSaving, onSave: _save),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}