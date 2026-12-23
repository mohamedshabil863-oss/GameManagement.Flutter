import 'package:management_app/import_bindings.dart';

/// [TimeField] with a helper line underneath, used on Booking Time.
class TimeInput extends StatelessWidget {
  const TimeInput({super.key, required this.label, required this.value, required this.onChanged, this.helper});

  final String label;
  final TimeOfDay value;
  final ValueChanged<TimeOfDay> onChanged;
  final String? helper;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TimeField(
          label: label,
          value: value,
          onChanged: (t) {
            if (t != null) onChanged(t);
          },
        ),
        if (helper != null) FieldHelper(helper!),
      ],
    );
  }
}
