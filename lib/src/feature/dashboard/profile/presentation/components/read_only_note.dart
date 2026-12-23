import 'package:management_app/import_bindings.dart';

/// "Set by your Admin. Contact them to change these values."
class ReadOnlyNote extends StatelessWidget {
  const ReadOnlyNote({super.key, required this.parentLabel});

  final String parentLabel;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(AppStyles.spacing14.r),
      decoration: BoxDecoration(
        color: AppColors.primaryTint,
        borderRadius: BorderRadius.circular(AppStyles.radiusCard.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.lock_outline_rounded, size: 18.r, color: AppColors.primary),
          AppStyles.spacing10.horizontalSpace,
          Expanded(
            child: Text(
              'Set by your $parentLabel. Contact them to change these values.',
              style: AppStyles.text13Px.w500.kcolor(AppColors.textBody),
            ),
          ),
        ],
      ),
    );
  }
}