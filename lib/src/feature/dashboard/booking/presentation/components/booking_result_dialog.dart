import 'package:management_app/import_bindings.dart';

/// "Booking Saved" (with bill id) and "Draw Closed" dialogs.
abstract final class BookingResultDialog {
  static Future<void> saved(BuildContext context, {required Game game, required BookingReceipt receipt}) => _show(
        context,
        icon: Icons.check_rounded,
        color: AppColors.success,
        title: 'Booking Saved',
        message: 'Bill #${receipt.billId}\n${receipt.count} tickets • ${receipt.dAmount.rupee}',
        buttonColor: game.dark,
      );

  static Future<void> closed(BuildContext context, {required Game game, required String message}) => _show(
        context,
        icon: Icons.lock_clock_outlined,
        color: AppColors.danger,
        title: 'Draw Closed',
        message: message,
        buttonColor: game.dark,
      );

  static Future<void> _show(
    BuildContext context, {
    required IconData icon,
    required Color color,
    required String title,
    required String message,
    required Color buttonColor,
  }) {
    return showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.35),
      builder: (ctx) => Dialog(
        backgroundColor: AppColors.white,
        surfaceTintColor: Colors.transparent,
        insetPadding: EdgeInsets.symmetric(horizontal: 16.w),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
        child: Padding(
          padding: EdgeInsets.fromLTRB(24.w, 24.h, 24.w, 20.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 48.r,
                height: 48.r,
                decoration: BoxDecoration(shape: BoxShape.circle, color: color.withValues(alpha: 0.12)),
                child: Icon(icon, size: 26.r, color: color),
              ),
              AppStyles.spacing12.verticalSpace,
              Text(title, style: AppStyles.text18Px.w800.dark),
              AppStyles.spacing6.verticalSpace,
              Text(
                message,
                textAlign: TextAlign.center,
                style: AppStyles.text13Px.w500.secondary,
              ),
              AppStyles.spacing20.verticalSpace,
              Button.filled(
                title: 'OK',
                color: buttonColor,
                onTap: () => Navigator.of(ctx).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
