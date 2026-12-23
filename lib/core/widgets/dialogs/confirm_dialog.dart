import 'package:management_app/import_bindings.dart';

/// Yes/no dialog. [show] completes with true only when the user confirms.
/// LogoutDialog uses this too.
abstract final class ConfirmDialog {
  static Future<bool> show(
    BuildContext context, {
    required String title,
    required String message,
    String confirmText = 'Confirm',
    String cancelText = 'Cancel',
    IconData? icon,
    bool isDestructive = false,
  }) async {
    final color = isDestructive ? AppColors.danger : AppColors.primary;
    final result = await showDialog<bool>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.35),
      builder: (ctx) => Dialog(
        backgroundColor: AppColors.white,
        surfaceTintColor: Colors.transparent,
        insetPadding: EdgeInsets.symmetric(horizontal: AppStyles.spacing24.w),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            AppStyles.spacing20.w,
            AppStyles.spacing24.h,
            AppStyles.spacing20.w,
            AppStyles.spacing20.h,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Container(
                  width: 56.r,
                  height: 56.r,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: color.withValues(alpha: 0.10)),
                  child: Icon(icon, size: 26.r, color: color),
                ),
                AppStyles.spacing16.verticalSpace,
              ],
              Text(title, textAlign: TextAlign.center, style: AppStyles.text18Px.w700.dark),
              AppStyles.spacing6.verticalSpace,
              Text(message, textAlign: TextAlign.center, style: AppStyles.text14Px.w500.secondary),
              AppStyles.spacing24.verticalSpace,
              Row(
                children: [
                  Expanded(
                    child: Button.outlined(
                      title: cancelText,
                      color: AppColors.textMuted,
                      onTap: () => Navigator.of(ctx).pop(false),
                    ),
                  ),
                  AppStyles.spacing12.horizontalSpace,
                  Expanded(
                    child: Button.filled(
                      title: confirmText,
                      color: color,
                      onTap: () => Navigator.of(ctx).pop(true),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    return result ?? false;
  }
}
