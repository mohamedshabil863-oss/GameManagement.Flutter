import 'package:management_app/import_bindings.dart';

/// Read-only 3-column grid of complimentary numbers.
class ComplimentaryGrid extends StatelessWidget {
  const ComplimentaryGrid({super.key, required this.numbers});

  final List<String> numbers;

  @override
  Widget build(BuildContext context) {
    if (numbers.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: AppStyles.spacing16.h),
        child: Center(child: Text('Not published yet', style: AppStyles.text13Px.w500.secondary)),
      );
    }
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      itemCount: numbers.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisExtent: 40.h,
        mainAxisSpacing: AppStyles.spacing8.h,
        crossAxisSpacing: AppStyles.spacing8.w,
      ),
      itemBuilder: (_, i) => Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(AppStyles.radiusChip.r),
          border: Border.all(color: AppColors.border),
          boxShadow: AppStyles.cardShadow,
        ),
        child: Text(numbers[i], style: AppStyles.text16Px.w800.dark.copyWith(letterSpacing: 1.2)),
      ),
    );
  }
}