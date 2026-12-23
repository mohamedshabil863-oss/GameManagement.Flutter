import 'package:management_app/import_bindings.dart';

/// Needs SettingsCubit above it (opened from SettingsView).
class BookingTimeView extends StatelessWidget {
  const BookingTimeView({super.key});

  @override
  Widget build(BuildContext context) {
    return SettingsBody(
      title: 'Booking Time',
      content: (context, state) => _BookingTimeEditor(
        initial: state.settings!.bookingTime,
        isSaving: state.isSaving,
        onSave: context.read<SettingsCubit>().saveBookingTime,
      ),
    );
  }
}

class _BookingTimeEditor extends StatefulWidget {
  const _BookingTimeEditor({required this.initial, required this.onSave, required this.isSaving});

  final BookingTime initial;
  final Future<String?> Function(BookingTime value) onSave;
  final bool isSaving;

  @override
  State<_BookingTimeEditor> createState() => _BookingTimeEditorState();
}

class _BookingTimeEditorState extends State<_BookingTimeEditor> {
  late BookingTime _value;
  final _count = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fill();
  }

  @override
  void didUpdateWidget(_BookingTimeEditor old) {
    super.didUpdateWidget(old);
    if (!identical(old.initial, widget.initial)) _fill();
  }

  @override
  void dispose() {
    _count.dispose();
    super.dispose();
  }

  void _fill() {
    _value = widget.initial;
    _count.text = '${widget.initial.countBetween}';
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    final error = await widget.onSave(_value.copyWith(countBetween: int.tryParse(_count.text.trim()) ?? 0));
    if (mounted) AppSnack.show(context, error ?? 'Booking time saved');
  }

  @override
  Widget build(BuildContext context) {
    final v = _value;
    return Column(
      children: [
        AppCard(
          child: Column(
            children: [
              TimeInput(
                label: 'First Block Time',
                value: v.firstBlock,
                helper: 'Limited booking starts from this time',
                onChanged: (t) => setState(() => _value = v.copyWith(firstBlock: t)),
              ),
              AppStyles.spacing16.verticalSpace,
              TimeInput(
                label: 'Final Block Time',
                value: v.finalBlock,
                helper: 'Booking closes at this time',
                onChanged: (t) => setState(() => _value = v.copyWith(finalBlock: t)),
              ),
              AppStyles.spacing16.verticalSpace,
              StepperField(
                label: 'Booking Number Count Between Block Time',
                controller: _count,
                helper: 'Max count per number between the two block times',
              ),
              AppStyles.spacing16.verticalSpace,
              TimeInput(
                label: 'Re-Open Time',
                value: v.reopen,
                helper: 'Booking opens again for the next draw',
                onChanged: (t) => setState(() => _value = v.copyWith(reopen: t)),
              ),
            ],
          ),
        ),
        AppStyles.spacing16.verticalSpace,
        Button.filled(title: 'Save Booking Time', icon: Icons.check_rounded, isLoading: widget.isSaving, onTap: _save),
      ],
    );
  }
}
