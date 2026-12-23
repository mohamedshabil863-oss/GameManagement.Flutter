import 'package:management_app/import_bindings.dart';

/// Master: 30 complimentary numbers in a 2-column grid.
/// Opened from Add Result with BlocProvider.value(ResultCubit).
class ComplimentaryEntryView extends StatefulWidget {
  const ComplimentaryEntryView({super.key});

  @override
  State<ComplimentaryEntryView> createState() => _ComplimentaryEntryViewState();
}

class _ComplimentaryEntryViewState extends State<ComplimentaryEntryView> {
  final _comps = List.generate(DrawResult.complimentaryCount, (_) => TextEditingController());

  ResultCubit get _cubit => context.read<ResultCubit>();

  @override
  void initState() {
    super.initState();
    _fill(_cubit.state.result);
  }

  @override
  void dispose() {
    for (final c in _comps) {
      c.dispose();
    }
    super.dispose();
  }

  void _fill(DrawResult? r) {
    for (var i = 0; i < _comps.length; i++) {
      _comps[i].text = r?.complimentaryAt(i) ?? '';
    }
  }

  void _clearAll() {
    for (final c in _comps) {
      c.clear();
    }
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    final error = await _cubit.save(complimentary: [for (final c in _comps) c.text.trim()]);
    if (!mounted) return;
    AppSnack.show(context, error ?? 'Complimentary numbers saved');
    if (error == null) Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ResultCubit, ResultState>(
      listenWhen: (a, b) => a.result != b.result && !b.isSaving,
      listener: (_, s) => _fill(s.result),
      builder: (context, s) {
        return GameScreen(
          title: 'Complimentary',
          bottom: ResultFormActions(isSaving: s.isSaving, onSave: _save, saveLabel: 'Save All'),
          body: ListView(
            padding: EdgeInsets.fromLTRB(
              AppStyles.screenGutter.w,
              AppStyles.spacing12.h,
              AppStyles.screenGutter.w,
              AppStyles.spacing24.h,
            ),
            children: [
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        const IconTile(
                          icon: Icons.format_list_numbered_rounded,
                          tint: AppColors.prize4,
                          color: AppColors.success,
                        ),
                        AppStyles.spacing12.horizontalSpace,
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Complimentary Prices', style: AppStyles.text16Px.w700.dark),
                              Text('Series of secondary prizes', style: AppStyles.text12Px.w500.secondary),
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
                    AppStyles.spacing16.verticalSpace,
                    _Progress(controllers: _comps, onClear: _clearAll),
                    AppStyles.spacing16.verticalSpace,
                    _Grid(controllers: _comps),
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

/// Progress of entered numbers with a Clear all action.
class _Progress extends StatelessWidget {
  const _Progress({required this.controllers, required this.onClear});

  final List<TextEditingController> controllers;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge(controllers),
      builder: (context, _) {
        final done = controllers.where((c) => c.text.trim().isNotEmpty).length;
        final total = controllers.length;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.checklist_rounded, size: 16.r, color: AppColors.success),
                AppStyles.spacing6.horizontalSpace,
                Expanded(child: Text('$done / $total entered', style: AppStyles.text13Px.w700.dark)),
                TextButton.icon(
                  onPressed: done == 0 ? null : onClear,
                  icon: Icon(
                    Icons.restart_alt_rounded,
                    size: 16.r,
                    color: done == 0 ? AppColors.textSecondary : AppColors.danger,
                  ),
                  label: Text(
                    'Clear All',
                    style: AppStyles.text12Px.w700.kcolor(done == 0 ? AppColors.textSecondary : AppColors.danger),
                  ),
                ),
              ],
            ),
            AppStyles.spacing4.verticalSpace,
            ClipRRect(
              borderRadius: BorderRadius.circular(AppStyles.radiusCircle.r),
              child: LinearProgressIndicator(
                value: done / total,
                minHeight: 6.h,
                color: AppColors.success,
                backgroundColor: AppColors.prize4,
              ),
            ),
          ],
        );
      },
    );
  }
}

/// 2-column grid of number fields: COMP 01, COMP 02 …
class _Grid extends StatelessWidget {
  const _Grid({required this.controllers});

  final List<TextEditingController> controllers;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < controllers.length; i += 2) {
      rows.add(Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: _field(i)),
          AppStyles.spacing12.horizontalSpace,
          Expanded(child: i + 1 < controllers.length ? _field(i + 1) : const SizedBox.shrink()),
        ],
      ));
      if (i + 2 < controllers.length) rows.add(AppStyles.spacing12.verticalSpace);
    }
    return Column(children: rows);
  }

  Widget _field(int i) => WordField.number(
        controller: controllers[i],
        label: 'Comp ${(i + 1).toString().padLeft(2, '0')}',
        hintText: '000',
        maxLength: DrawResult.digits,
        textAlign: TextAlign.center,
        textInputAction: i == controllers.length - 1 ? TextInputAction.done : TextInputAction.next,
      );
}