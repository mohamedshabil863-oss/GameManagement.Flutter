import 'package:management_app/import_bindings.dart';

/// Quick preset chips. Default label = grouped number (50,000).
class PresetPills extends StatelessWidget {
  const PresetPills({
    super.key,
    required this.values,
    required this.onTap,
    this.selected,
    this.labelBuilder,
  });

  final List<int> values;
  final int? selected;
  final ValueChanged<int> onTap;

  /// e.g. (v) => '$v min'
  final String Function(int value)? labelBuilder;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8.w,
      runSpacing: 8.h,
      children: [
        for (final v in values)
          Material(
            color: v == selected ? AppColors.primary : AppColors.primaryTint,
            borderRadius: BorderRadius.circular(AppStyles.radiusChip.r),
            child: InkWell(
              onTap: () => onTap(v),
              borderRadius: BorderRadius.circular(AppStyles.radiusChip.r),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                child: Text(
                  labelBuilder?.call(v) ?? v.grouped,
                  style: AppStyles.text12Px.w700.kcolor(v == selected ? Colors.white : AppColors.primary),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
