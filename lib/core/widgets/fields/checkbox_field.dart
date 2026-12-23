import 'package:management_app/import_bindings.dart';

/// Single checkbox with a label. The whole row is tappable.
/// Used in report filters: Full View, All Game, All Games, Day Total.
///
///   CheckboxField(
///     label: 'All Game',
///     value: state.allGame,
///     color: game.dark,
///     onChanged: cubit.setAllGame,
///   )
///
/// Two side by side:
///   Row(children: [
///     Expanded(child: CheckboxField(label: 'Full View', ...)),
///     Expanded(child: CheckboxField(label: 'All Game', ...)),
///   ])
class CheckboxField extends StatelessWidget {
  const CheckboxField({
    required this.label,
    required this.value,
    required this.onChanged,
    this.color,
    this.enabled = true,
    super.key,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  /// Checked colour. Default: AppColors.primary. Pass game.dark on game screens.
  final Color? color;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final active = color ?? AppColors.primary;

    return InkWell(
      onTap: enabled ? () => onChanged(!value) : null,
      borderRadius: BorderRadius.circular(AppStyles.radiusChip.r),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: AppStyles.spacing6.h),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 22.r,
              height: 22.r,
              child: Checkbox(
                value: value,
                onChanged: enabled ? (v) => onChanged(v ?? false) : null,
                activeColor: active,
                checkColor: AppColors.textInverse,
                side: const BorderSide(color: AppColors.borderNeutral, width: 1.5),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4.r)),
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                visualDensity: VisualDensity.compact,
              ),
            ),
            AppStyles.spacing8.horizontalSpace,
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: enabled
                    ? AppStyles.text14Px.w500.kcolor(AppColors.textBody)
                    : AppStyles.text14Px.w500.secondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}