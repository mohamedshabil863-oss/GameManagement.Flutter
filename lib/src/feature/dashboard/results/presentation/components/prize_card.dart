import 'package:management_app/import_bindings.dart';

/// Read-only prize row on the Result screen (tinted per tier).
class PrizeCard extends StatelessWidget {
  const PrizeCard({super.key, required this.tier, required this.number});

  final ResultTier tier;
  final String number;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppStyles.radiusButton.r);
    return Container(
      height: 68.h,
      padding: EdgeInsets.symmetric(horizontal: AppStyles.spacing12.w),
      decoration: BoxDecoration(
        color: tier.tint,
        borderRadius: BorderRadius.circular(AppStyles.radiusCard.r),
      ),
      child: Row(
        children: [
          Container(
            width: 40.r,
            height: 40.r,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: AppColors.white, borderRadius: radius, boxShadow: AppStyles.cardShadow),
            child: Text('${tier.position}', style: AppStyles.text16Px.w800.kcolor(tier.color)),
          ),
          AppStyles.spacing12.horizontalSpace,
          Expanded(child: Text(tier.title, style: AppStyles.text16Px.w700.dark)),
          Container(
            constraints: BoxConstraints(minWidth: 78.w),
            height: 44.h,
            alignment: Alignment.center,
            padding: EdgeInsets.symmetric(horizontal: AppStyles.spacing12.w),
            decoration: BoxDecoration(color: AppColors.white, borderRadius: radius, boxShadow: AppStyles.cardShadow),
            child: Text(
              number.isEmpty ? '---' : number,
              style: AppStyles.text20Px.w800.kcolor(tier.color).copyWith(letterSpacing: 1.5),
            ),
          ),
        ],
      ),
    );
  }
}