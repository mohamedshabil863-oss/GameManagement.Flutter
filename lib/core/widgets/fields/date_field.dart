import 'package:management_app/import_bindings.dart';

/// Date field that opens the app date picker.
///
///   DateField(
///     label: 'DATE',
///     value: state.date,
///     endTime: DateTime.now(),      // no future dates
///     onChanged: cubit.setDate,
///   )
class DateField extends StatefulWidget {
  const DateField({
    required this.onChanged,
    this.value,
    this.label,
    this.hintText,
    this.startTime,
    this.endTime,
    this.enabled = true,
    this.validator,
    this.requiredLabel = false,
    super.key,
  });

  final DateTime? value;
  final ValueChanged<DateTime?> onChanged;

  /// Small uppercase label above the field (FROM, TO, DATE).
  final String? label;
  final String? hintText;

  /// Earliest selectable date.
  final DateTime? startTime;

  /// Latest selectable date.
  final DateTime? endTime;

  final bool enabled;
  final bool requiredLabel;

  final String? Function(DateTime?)? validator;

  @override
  State<DateField> createState() => _DateFieldState();
}

class _DateFieldState extends State<DateField> {
  bool _isOpeningPicker = false;

  Future<void> _showDatePicker() async {
    if (!widget.enabled || _isOpeningPicker) return;

    setState(() => _isOpeningPicker = true);

    // Keep the initial date inside the allowed range.
    var initial = widget.value ?? widget.endTime ?? DateTime.now();
    final start = widget.startTime;
    final end = widget.endTime;
    if (start != null && initial.isBefore(start)) initial = start;
    if (end != null && initial.isAfter(end)) initial = end;

    final selectedDate = await DatePickerWidget.show(
      context,
      initial: initial,
      startTime: widget.startTime,
      endTime: widget.endTime,
    );

    if (!mounted) return;
    setState(() => _isOpeningPicker = false);

    if (selectedDate != null) widget.onChanged(selectedDate.startOfDay);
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
              Text(
                widget.label!.toUpperCase(),
                style: AppStyles.text11Px.w700.secondary.caps,
              ),
              if (widget.requiredLabel) ...[
                AppStyles.spacing4.horizontalSpace,
                Text('*', style: AppStyles.text11Px.w700.danger),
              ],
            ],
          ),
          AppStyles.spacing6.verticalSpace,
        ],
        Material(
          color: widget.enabled
              ? AppColors.inputFill
              : AppColors.disabledButton.withValues(alpha: 0.4),
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: BorderSide(
              color: hasError ? AppColors.danger : AppColors.transparent,
              width: 1.5,
            ),
          ),
          child: InkWell(
            onTap: widget.enabled ? _showDatePicker : null,
            borderRadius: radius,
            child: Container(
              constraints: BoxConstraints(minHeight: AppStyles.controlHeight.h),
              padding: EdgeInsets.symmetric(horizontal: AppStyles.spacing14.w),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      value == null
                          ? widget.hintText ?? 'Select date'
                          : value.ddMMMYYYY,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: value == null
                          ? AppStyles.text14Px.w400.secondary
                          : AppStyles.text14Px.w500.kcolor(AppColors.textBody),
                    ),
                  ),
                  AppStyles.spacing8.horizontalSpace,
                  Icon(
                    Icons.calendar_today_outlined,
                    size: 18.r,
                    color: widget.enabled
                        ? AppColors.textSecondary
                        : AppColors.disabledButton,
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

/// FROM / TO pair used by every report.
/// TO can't be before FROM, and neither can be in the future.
///
///   DateRangeFields(
///     from: state.from,
///     to: state.to,
///     onFromChanged: cubit.setFrom,
///     onToChanged: cubit.setTo,
///   )
class DateRangeFields extends StatelessWidget {
  const DateRangeFields({
    required this.from,
    required this.to,
    required this.onFromChanged,
    required this.onToChanged,
    this.allowFuture = false,
    super.key,
  });

  final DateTime? from;
  final DateTime? to;
  final ValueChanged<DateTime> onFromChanged;
  final ValueChanged<DateTime> onToChanged;

  /// Reports cover past days only; set true if a screen needs future dates.
  final bool allowFuture;

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now().endOfDay;
    final maxDate = allowFuture ? null : today;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: DateField(
            label: 'From',
            value: from,
            endTime: to ?? maxDate,
            onChanged: (date) {
              if (date == null) return;
              onFromChanged(date);
              // Move TO forward if it is now before FROM.
              if (to != null && to!.isBefore(date)) onToChanged(date);
            },
          ),
        ),
        AppStyles.spacing12.horizontalSpace,
        Expanded(
          child: DateField(
            label: 'To',
            value: to,
            startTime: from,
            endTime: maxDate,
            onChanged: (date) {
              if (date != null) onToChanged(date);
            },
          ),
        ),
      ],
    );
  }
}
