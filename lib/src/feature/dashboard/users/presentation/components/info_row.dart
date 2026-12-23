import 'package:management_app/import_bindings.dart';

/// Label on the left, value on the right (Account Information card).
class InfoRow extends StatelessWidget {
  const InfoRow({super.key, required this.label, required this.value, this.valueColor, this.dot});

  final String label;
  final String value;
  final Color? valueColor;

  /// Coloured dot before the value (Status).
  final Color? dot;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48.h,
      child: Row(
        children: [
          Text(
            label,
            style: AppStyles.text14Px.w500.secondary,
          ),
          AppStyles.spacing12.horizontalSpace,
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (dot != null) ...[
                  Container(
                    width: 8.r,
                    height: 8.r,
                    decoration: BoxDecoration(shape: BoxShape.circle, color: dot),
                  ),
                  AppStyles.spacing6.horizontalSpace,
                ],
                Flexible(
                  child: Text(
                    value,
                    textAlign: TextAlign.right,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppStyles.text14Px.w700.kcolor(valueColor ?? AppColors.textPrimary),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
