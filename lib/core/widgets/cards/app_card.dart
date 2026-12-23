import 'package:management_app/import_bindings.dart';

/// White rounded card used everywhere (radiusCard, blue border, cardShadow).
/// Optional title row with [subtitle] and [trailing].
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.title,
    this.subtitle,
    this.trailing,
    this.padding,
    this.borderColor,
    this.clip = false,
  });

  final Widget child;
  final String? title;
  final String? subtitle;
  final Widget? trailing;
  final EdgeInsetsGeometry? padding;
  final Color? borderColor;

  /// Clip children to the rounded corners (tables).
  final bool clip;

  /// Same decoration for widgets that build their own container.
  static BoxDecoration decoration({Color? borderColor, double borderWidth = 1}) => BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppStyles.radiusCard.r),
        border: Border.all(color: borderColor ?? AppColors.border, width: borderWidth),
        boxShadow: AppStyles.cardShadow,
      );

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding ?? EdgeInsets.all(AppStyles.cardPadding.r),
      clipBehavior: clip ? Clip.antiAlias : Clip.none,
      decoration: decoration(borderColor: borderColor),
      child: title == null
          ? child
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(title!, style: AppStyles.text16Px.w700.dark)),
                    if (trailing case final trailing?) trailing,
                  ],
                ),
                if (subtitle != null) ...[
                  AppStyles.spacing2.verticalSpace,
                  Text(subtitle!, style: AppStyles.text12Px.w500.secondary),
                ],
                AppStyles.spacing16.verticalSpace,
                child,
              ],
            ),
    );
  }
}
