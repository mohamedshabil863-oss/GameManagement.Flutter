import 'package:management_app/import_bindings.dart';

/// Digit selector (1, 2, 3) and the booking mode dropdown.
class DigitModeRow extends StatelessWidget {
  const DigitModeRow({
    super.key,
    required this.game,
    required this.digits,
    required this.mode,
    required this.modes,
    required this.onDigits,
    required this.onMode,
  });

  final Game game;
  final int digits;
  final BookingMode mode;
  final List<BookingMode> modes;
  final ValueChanged<int> onDigits;
  final ValueChanged<BookingMode> onMode;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: RadioField<int>(
            options: const [1, 2, 3],
            value: digits,
            optionLabel: (d) => '$d',
            color: game.dark,
            spacing: AppStyles.spacing16,
            onChanged: onDigits,
          ),
        ),
        SizedBox(
          width: 120.w,
          child: CustomDropDown<BookingMode>(
            dropdownItem: modes,
            value: mode,
            itemLabel: (m) => m.label,
            onChanged: (m) {
              if (m != null) onMode(m);
            },
          ),
        ),
      ],
    );
  }
}
