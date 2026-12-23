import 'package:management_app/import_bindings.dart';

/// Booking count limits per category, grouped by digits, with totals.
/// Used by User Limits and Settings. Refills when [initial] changes.
class BookingCountEditor extends StatefulWidget {
  const BookingCountEditor({
    super.key,
    required this.initial,
    required this.onSave,
    required this.isSaving,
  });

  final BookingCount initial;
  final Future<String?> Function(BookingCount value) onSave;
  final bool isSaving;

  @override
  State<BookingCountEditor> createState() => _BookingCountEditorState();
}

class _BookingCountEditorState extends State<BookingCountEditor> {
  final _super = TextEditingController();
  final _box = TextEditingController();
  final _ab = TextEditingController();
  final _bc = TextEditingController();
  final _ac = TextEditingController();
  final _a = TextEditingController();
  final _b = TextEditingController();
  final _c = TextEditingController();

  List<TextEditingController> get _all => [_super, _box, _ab, _bc, _ac, _a, _b, _c];

  @override
  void initState() {
    super.initState();
    _fill();
  }

  @override
  void didUpdateWidget(BookingCountEditor old) {
    super.didUpdateWidget(old);
    if (!identical(old.initial, widget.initial)) setState(_fill);
  }

  @override
  void dispose() {
    for (final c in _all) {
      c.dispose();
    }
    super.dispose();
  }

  void _fill() {
    final b = widget.initial;
    _super.text = '${b.superCount}';
    _box.text = '${b.box}';
    _ab.text = '${b.ab}';
    _bc.text = '${b.bc}';
    _ac.text = '${b.ac}';
    _a.text = '${b.a}';
    _b.text = '${b.b}';
    _c.text = '${b.c}';
  }

  int _v(TextEditingController c) => int.tryParse(c.text.trim()) ?? 0;

  BookingCount get _current => BookingCount(
        superCount: _v(_super),
        box: _v(_box),
        ab: _v(_ab),
        bc: _v(_bc),
        ac: _v(_ac),
        a: _v(_a),
        b: _v(_b),
        c: _v(_c),
      );

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    final error = await widget.onSave(_current);
    if (mounted) AppSnack.show(context, error ?? 'Booking count saved');
  }

  @override
  Widget build(BuildContext context) {
    final current = _current;
    void recalc(String _) => setState(() {});

    Widget section(String title, List<(String, TextEditingController)> fields, int total) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title.toUpperCase(), style: AppStyles.text12Px.w800.dark.copyWith(letterSpacing: 0.8)),
            AppStyles.spacing10.verticalSpace,
            for (final (label, ctrl) in fields) ...[
              WordField.number(controller: ctrl, label: label, hintText: '0', onChanged: recalc),
              AppStyles.spacing10.verticalSpace,
            ],
            const FieldLabel('Total'),
            _TotalBox(total),
          ],
        );

    return Column(
      children: [
        AppCard(
          title: 'Booking Number Count',
          subtitle: 'Totals are calculated automatically',
          child: Column(
            children: [
              section('3 Digit Count', [('SUPER', _super), ('BOX', _box)], current.total3),
              Divider(height: 32.h, color: AppColors.borderNeutral),
              section('2 Digit Count', [('AB', _ab), ('BC', _bc), ('AC', _ac)], current.total2),
              Divider(height: 32.h, color: AppColors.borderNeutral),
              section('1 Digit Count', [('A', _a), ('B', _b), ('C', _c)], current.total1),
            ],
          ),
        ),
        AppStyles.spacing16.verticalSpace,
        Button.filled(title: 'Save', icon: Icons.check_rounded, isLoading: widget.isSaving, onTap: _save),
      ],
    );
  }
}

/// Read-only total (looks like a disabled field).
class _TotalBox extends StatelessWidget {
  const _TotalBox(this.value);
  final int value;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: AppStyles.controlHeight.h,
      width: double.infinity,
      alignment: Alignment.centerLeft,
      padding: EdgeInsets.symmetric(horizontal: AppStyles.spacing14.w),
      decoration: BoxDecoration(
        color: AppColors.tableHeader,
        borderRadius: BorderRadius.circular(AppStyles.radiusInput.r),
      ),
      child: Text(value.grouped, style: AppStyles.text14Px.w800.secondary),
    );
  }
}
