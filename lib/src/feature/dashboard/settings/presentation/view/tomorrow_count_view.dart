import 'package:management_app/import_bindings.dart';

/// Booking limits for tomorrow's draw of the selected game.
class TomorrowCountView extends StatelessWidget {
  const TomorrowCountView({super.key});

  @override
  Widget build(BuildContext context) {
    return SettingsBody(
      title: "Tomorrow's Booking Number Count",
      content: (context, state) => _TomorrowEditor(
        initial: state.settings!.tomorrowCount,
        isSaving: state.isSaving,
        onSave: context.read<SettingsCubit>().saveTomorrowCount,
      ),
    );
  }
}

class _TomorrowEditor extends StatefulWidget {
  const _TomorrowEditor({required this.initial, required this.onSave, required this.isSaving});

  final DigitCount initial;
  final Future<String?> Function(DigitCount value) onSave;
  final bool isSaving;

  @override
  State<_TomorrowEditor> createState() => _TomorrowEditorState();
}

class _TomorrowEditorState extends State<_TomorrowEditor> {
  final _single = TextEditingController();
  final _double = TextEditingController();
  final _triple = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fill();
  }

  @override
  void didUpdateWidget(_TomorrowEditor old) {
    super.didUpdateWidget(old);
    if (!identical(old.initial, widget.initial)) _fill();
  }

  @override
  void dispose() {
    _single.dispose();
    _double.dispose();
    _triple.dispose();
    super.dispose();
  }

  void _fill() {
    _single.text = '${widget.initial.single}';
    _double.text = '${widget.initial.double}';
    _triple.text = '${widget.initial.triple}';
  }

  int _v(TextEditingController c) => int.tryParse(c.text.trim()) ?? 0;

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    final error = await widget.onSave(DigitCount(single: _v(_single), double: _v(_double), triple: _v(_triple)));
    if (mounted) AppSnack.show(context, error ?? "Tomorrow's count saved");
  }

  @override
  Widget build(BuildContext context) {
    final tomorrow = DateFormat('dd MMM yyyy').format(DateTime.now().add(const Duration(days: 1)));

    Widget card(String title, String subtitle, TextEditingController ctrl) => Padding(
          padding: EdgeInsets.only(bottom: 12.h),
          child: AppCard(
            title: title,
            subtitle: subtitle,
            child: StepperField(label: 'Count', controller: ctrl, step: 10),
          ),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(left: 4.w, bottom: 12.h),
          child: StatusPill(label: tomorrow, color: AppColors.primary, showDot: false, large: true),
        ),
        card('Single No', 'Booking limit for 1-digit numbers', _single),
        card('2 Digit No', 'Booking limit for 2-digit combinations', _double),
        card('3 Digit No', 'Booking limit for 3-digit full combinations', _triple),
        AppStyles.spacing4.verticalSpace,
        Button.filled(title: 'Save', icon: Icons.check_rounded, isLoading: widget.isSaving, onTap: _save),
        CancelButton(enabled: !widget.isSaving),
      ],
    );
  }
}
