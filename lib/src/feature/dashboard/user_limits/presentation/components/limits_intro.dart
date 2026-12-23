import 'package:management_app/import_bindings.dart';

/// Section chip with a one-line description.
class LimitsIntro extends StatelessWidget {
  const LimitsIntro({super.key, required this.chip, required this.description});

  final String chip;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 16.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StatusPill(
            label: chip,
            color: AppColors.primary,
            background: AppColors.primaryTint,
            uppercase: true,
            bordered: true,
          ),
          AppStyles.spacing8.verticalSpace,
          Text(
            description,
            style: AppStyles.text13Px.w500.secondary,
          ),
        ],
      ),
    );
  }
}
