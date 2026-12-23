import 'package:management_app/import_bindings.dart';

/// START [END] COUNT [B. COUNT] — fields shown depend on mode / digits.
class NumberInputs extends StatelessWidget {
  const NumberInputs({
    super.key,
    required this.digits,
    required this.mode,
    required this.start,
    required this.end,
    required this.count,
    required this.boxCount,
    required this.startFocus,
  });

  final int digits;
  final BookingMode mode;
  final TextEditingController start;
  final TextEditingController end;
  final TextEditingController count;
  final TextEditingController boxCount;
  final FocusNode startFocus;

  @override
  Widget build(BuildContext context) {
    Widget field(String label, TextEditingController c, int max, [FocusNode? focus]) => WordField.number(
          controller: c,
          label: label,
          hintText: '0',
          maxLength: max,
          focusNode: focus,
          textInputAction: TextInputAction.next,
        );

    final fields = <Widget>[
      if (mode.needsStart) field('Start', start, digits, startFocus),
      if (mode.needsEnd) field('End', end, digits),
      field('Count', count, 5),
      if (digits == 3) field('B. Count', boxCount, 5),
    ];

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < fields.length; i++) ...[
          if (i > 0) AppStyles.spacing10.horizontalSpace,
          Expanded(child: fields[i]),
        ],
      ],
    );
  }
}
