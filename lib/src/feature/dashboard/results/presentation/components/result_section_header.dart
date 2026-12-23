import 'package:management_app/import_bindings.dart';

/// "Main Prize Results  [5 TIERS]" + grey subtitle.
class ResultSectionHeader extends StatelessWidget {
  const ResultSectionHeader({
    super.key,
    required this.title,
    this.badge,
    this.badgeColor,
    this.subtitle,
  });

  final String title;
  final String? badge;

  /// Default: the selected game's colour.
  final Color? badgeColor;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Flexible(child: Text(title, style: AppStyles.text18Px.w800.dark)),
            if (badge != null) ...[
              AppStyles.spacing8.horizontalSpace,
              StatusPill(label: badge!, color: badgeColor ?? AppColors.primary, showDot: false, uppercase: true),
            ],
          ],
        ),
        if (subtitle != null) ...[
          AppStyles.spacing2.verticalSpace,
          Text(subtitle!, style: AppStyles.text12Px.w500.secondary),
        ],
      ],
    );
  }
}