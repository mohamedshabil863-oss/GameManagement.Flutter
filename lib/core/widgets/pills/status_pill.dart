import 'package:management_app/import_bindings.dart';

/// Rounded label with an optional dot, e.g. Active / Blocked or Open / Closed.
class StatusPill extends StatelessWidget {
  const StatusPill({
    super.key,
    required this.label,
    required this.color,
    this.background,
    this.showDot = true,
    this.uppercase = false,
    this.bordered = false,
    this.large = false,
  });

  final String label;
  final Color color;

  /// Defaults to [color] at 10%.
  final Color? background;
  final bool showDot;
  final bool uppercase;
  final bool bordered;

  /// Bigger padding / text (status headers).
  final bool large;

  @override
  Widget build(BuildContext context) {
    final text = (large ? AppStyles.text12Px : AppStyles.text11Px).w700.kcolor(color);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: (large ? AppStyles.spacing12 : AppStyles.spacing10).w,
        vertical: (large ? AppStyles.spacing6 : AppStyles.spacing4).h,
      ),
      decoration: BoxDecoration(
        color: background ?? color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(AppStyles.radiusCircle),
        border: bordered ? Border.all(color: color.withValues(alpha: 0.25)) : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showDot) ...[
            Container(
              width: (large ? 8 : 6).r,
              height: (large ? 8 : 6).r,
              decoration: BoxDecoration(shape: BoxShape.circle, color: color),
            ),
            AppStyles.spacing6.horizontalSpace,
          ],
          Text(
            uppercase ? label.toUpperCase() : label,
            style: uppercase ? text.copyWith(letterSpacing: 0.8) : text,
          ),
        ],
      ),
    );
  }
}
