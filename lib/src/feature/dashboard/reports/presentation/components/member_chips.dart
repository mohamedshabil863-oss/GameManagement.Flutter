import 'package:management_app/import_bindings.dart';

/// Last Sale: horizontal ALL / member chips.
class MemberChips extends StatelessWidget {
  const MemberChips({
    super.key,
    required this.members,
    required this.selected,
    required this.color,
    required this.onSelected,
  });

  final List<String> members;
  final String selected;
  final Color color;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final items = [ReportFilter.all, ...members];
    return SizedBox(
      height: 32.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (_, _) => AppStyles.spacing8.horizontalSpace,
        itemBuilder: (_, i) {
          final value = items[i];
          final active = value == selected;
          final radius = BorderRadius.circular(AppStyles.radiusCircle.r);
          return Material(
            color: active ? color : AppColors.white,
            borderRadius: radius,
            child: InkWell(
              onTap: () => onSelected(value),
              borderRadius: radius,
              child: Container(
                alignment: Alignment.center,
                padding: EdgeInsets.symmetric(horizontal: AppStyles.spacing14.w),
                decoration: BoxDecoration(
                  borderRadius: radius,
                  border: Border.all(color: active ? color : AppColors.border),
                ),
                child: Text(
                  value,
                  style: AppStyles.text12Px.w700.kcolor(active ? AppColors.white : AppColors.textBody),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}