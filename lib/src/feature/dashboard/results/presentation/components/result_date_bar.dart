import 'package:management_app/import_bindings.dart';

/// Previous / next day buttons around the date; tapping the date opens a picker.
class ResultDateBar extends StatelessWidget {
  const ResultDateBar({
    super.key,
    required this.date,
    required this.onPrevious,
    required this.onNext,
    required this.onPick,
    this.canGoNext = true,
  });

  final DateTime date;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final ValueChanged<DateTime> onPick;
  final bool canGoNext;

  Future<void> _pick(BuildContext context) async {
    final picked = await DatePickerWidget.show(context, initial: date, endTime: DateTime.now().endOfDay);
    if (picked != null) onPick(picked.startOfDay);
  }

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppStyles.radiusButton.r);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: AppStyles.spacing8.w, vertical: AppStyles.spacing8.h),
      decoration: AppCard.decoration(),
      child: Row(
        children: [
          _NavButton(icon: Icons.chevron_left_rounded, onTap: onPrevious),
          Expanded(
            child: Center(
              child: Material(
                color: AppColors.primaryTint,
                borderRadius: radius,
                child: InkWell(
                  onTap: () => _pick(context),
                  borderRadius: radius,
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: AppStyles.spacing14.w, vertical: AppStyles.spacing6.h),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.calendar_today_rounded, size: 15.r, color: AppColors.primary),
                        AppStyles.spacing8.horizontalSpace,
                        Text(date.ddMMMYYYY, style: AppStyles.text14Px.w700.primary),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          _NavButton(icon: Icons.chevron_right_rounded, onTap: canGoNext ? onNext : null),
        ],
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: AppStyles.backButtonSize.r,
      height: AppStyles.backButtonSize.r,
      child: IconButton(
        onPressed: onTap,
        padding: EdgeInsets.zero,
        icon: Icon(icon, size: 22.r, color: onTap == null ? AppColors.borderStrong : AppColors.textBody),
      ),
    );
  }
}