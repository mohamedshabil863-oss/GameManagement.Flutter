import 'package:management_app/import_bindings.dart';

/// Read-only field that opens the time picker. Use [TimeOfDayX.hhmm] to
/// send the value to the API.
class TimeField extends StatefulWidget {
  const TimeField({
    required this.onChanged,
    this.value,
    this.label,
    this.hintText,
    this.enabled = true,
    this.requiredLabel = false,
    this.validator,
    super.key,
  });

  final TimeOfDay? value;
  final ValueChanged<TimeOfDay?> onChanged;

  /// Small uppercase label above the field.
  final String? label;
  final String? hintText;

  final bool enabled;
  final bool requiredLabel;

  final String? Function(TimeOfDay?)? validator;

  @override
  State<TimeField> createState() => _TimeFieldState();
}

class _TimeFieldState extends State<TimeField> {
  bool _isOpeningPicker = false;

  Future<void> _showTimePicker() async {
    if (!widget.enabled || _isOpeningPicker) return;

    setState(() => _isOpeningPicker = true);

    final selectedTime = await showTimePicker(
      context: context,
      initialTime: widget.value ?? TimeOfDay.now(),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          timePickerTheme: TimePickerThemeData(
            backgroundColor: AppColors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppStyles.radiusCard.r),
            ),
            hourMinuteColor: AppColors.inputFill,
            hourMinuteTextColor: AppColors.textPrimary,
            dialBackgroundColor: AppColors.inputFill,
            dialHandColor: AppColors.primary,
            dayPeriodColor: AppColors.primaryTint,
            dayPeriodTextColor: AppColors.primary,
            entryModeIconColor: AppColors.textSecondary,
          ),
        ),
        child: child!,
      ),
    );

    if (!mounted) return;
    setState(() => _isOpeningPicker = false);

    if (selectedTime != null) widget.onChanged(selectedTime);
  }

  @override
  Widget build(BuildContext context) {
    final value = widget.value;
    final errorText = widget.validator?.call(value);
    final hasError = errorText != null;
    final radius = BorderRadius.circular(AppStyles.radiusInput.r);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.label != null) ...[
          Row(
            children: [
              Text(widget.label!.toUpperCase(), style: AppStyles.text11Px.w700.secondary.caps),
              if (widget.requiredLabel) ...[
                AppStyles.spacing4.horizontalSpace,
                Text('*', style: AppStyles.text11Px.w700.danger),
              ],
            ],
          ),
          AppStyles.spacing6.verticalSpace,
        ],
        Material(
          color: widget.enabled ? AppColors.inputFill : AppColors.disabledButton.withValues(alpha: 0.4),
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: BorderSide(
              color: hasError ? AppColors.danger : AppColors.transparent,
              width: 1.5,
            ),
          ),
          child: InkWell(
            onTap: widget.enabled ? _showTimePicker : null,
            borderRadius: radius,
            child: Container(
              constraints: BoxConstraints(minHeight: AppStyles.controlHeight.h),
              padding: EdgeInsets.symmetric(horizontal: AppStyles.spacing14.w),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      value == null ? widget.hintText ?? 'Select time' : value.hhmma,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: value == null
                          ? AppStyles.text14Px.w400.secondary
                          : AppStyles.text14Px.w500.kcolor(AppColors.textBody),
                    ),
                  ),
                  AppStyles.spacing8.horizontalSpace,
                  Icon(
                    Icons.schedule_outlined,
                    size: 18.r,
                    color: widget.enabled ? AppColors.textSecondary : AppColors.disabledButton,
                  ),
                ],
              ),
            ),
          ),
        ),
        if (hasError) ...[
          AppStyles.spacing4.verticalSpace,
          Text(errorText, style: AppStyles.text12Px.w400.danger),
        ],
      ],
    );
  }
}