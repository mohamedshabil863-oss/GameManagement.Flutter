import 'package:management_app/import_bindings.dart';

/// One prize row on Add Result: position, title and the number field.
class PrizeInputRow extends StatelessWidget {
  const PrizeInputRow({super.key, required this.tier, required this.controller});

  final ResultTier tier;
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final isFirst = tier == ResultTier.first;
    return Container(
      padding: EdgeInsets.all(AppStyles.spacing12.r),
      decoration: AppCard.decoration(),
      child: Row(
        children: [
          Container(
            width: 36.r,
            height: 36.r,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isFirst ? AppColors.primary : AppColors.primaryTint,
              borderRadius: BorderRadius.circular(AppStyles.radiusChip.r),
            ),
            child: Text(
              tier.code,
              style: AppStyles.text13Px.w800.kcolor(isFirst ? AppColors.white : AppColors.primary),
            ),
          ),
          AppStyles.spacing12.horizontalSpace,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tier.title, style: AppStyles.text14Px.w700.dark),
                AppStyles.spacing2.verticalSpace,
                Text(
                  tier.caption.toUpperCase(),
                  style: AppStyles.text10Px.w700.caps.kcolor(isFirst ? AppColors.primary : AppColors.textSecondary),
                ),
              ],
            ),
          ),
          SizedBox(
            width: 110.w,
            child: WordField.number(
              controller: controller,
              hintText: '000',
              maxLength: DrawResult.digits,
              textAlign: TextAlign.center,
              textInputAction: TextInputAction.next,
            ),
          ),
        ],
      ),
    );
  }
}