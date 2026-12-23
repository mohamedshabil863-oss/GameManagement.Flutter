import 'package:management_app/import_bindings.dart';

/// Radio options in one row (wraps when needed), e.g. the 1 / 2 / 3 digit
/// switch on Number Booking. For a long list use [CustomDropDown].
///
/// ```dart
/// RadioField<int>(
///   options: const [1, 2, 3],
///   value: state.digits,
///   optionLabel: (d) => '$d',
///   onChanged: cubit.setDigits,
/// )
/// ```
class RadioField<T> extends StatelessWidget {
  const RadioField({
    required this.options,
    required this.onChanged,
    this.value,
    this.optionLabel,
    this.label,
    this.color,
    this.spacing,
    this.enabled = true,
    this.errorText,
    super.key,
  });

  final List<T> options;
  final T? value;
  final ValueChanged<T> onChanged;

  /// Text for an option. Default: option.toString().
  final String Function(T option)? optionLabel;

  /// Small uppercase label above the group.
  final String? label;

  /// Selected colour. Default: AppColors.primary. Pass game.dark on game screens.
  final Color? color;

  /// Gap between options. Default: 20.
  final double? spacing;
  final bool enabled;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final active = color ?? AppColors.primary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label != null) ...[
          Text(label!.toUpperCase(), style: AppStyles.text11Px.w700.secondary.caps),
          AppStyles.spacing6.verticalSpace,
        ],
        Wrap(
          spacing: (spacing ?? AppStyles.spacing20).w,
          runSpacing: AppStyles.spacing8.h,
          children: [
            for (final option in options)
              _RadioOption(
                label: optionLabel?.call(option) ?? option.toString(),
                selected: option == value,
                color: active,
                enabled: enabled,
                onTap: () => onChanged(option),
              ),
          ],
        ),
        if (errorText != null) ...[
          AppStyles.spacing4.verticalSpace,
          Text(errorText!, style: AppStyles.text12Px.w400.danger),
        ],
      ],
    );
  }
}

class _RadioOption extends StatelessWidget {
  const _RadioOption({
    required this.label,
    required this.selected,
    required this.color,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color color;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(AppStyles.radiusChip.r),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: AppStyles.spacing6.h, horizontal: AppStyles.spacing2.w),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _RadioIndicator(selected: selected, color: enabled ? color : AppColors.disabledButton),
            AppStyles.spacing8.horizontalSpace,
            Text(
              label,
              style: selected
                  ? AppStyles.text14Px.w700.kcolor(AppColors.textBody)
                  : AppStyles.text14Px.w500.secondary,
            ),
          ],
        ),
      ),
    );
  }
}

class _RadioIndicator extends StatelessWidget {
  const _RadioIndicator({required this.selected, required this.color});

  final bool selected;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      width: 20.r,
      height: 20.r,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.white,
        border: Border.all(
          color: selected ? color : AppColors.borderNeutral,
          width: selected ? 2 : 1.5,
        ),
      ),
      alignment: Alignment.center,
      child: selected
          ? Container(
              width: 10.r,
              height: 10.r,
              decoration: BoxDecoration(shape: BoxShape.circle, color: color),
            )
          : null,
    );
  }
}