import 'package:management_app/import_bindings.dart';

enum ButtonVariant {
  /// Solid colour: SAVE, SUBMIT, SHOW REPORT, LOGIN
  filled,

  /// White with border: Logout, GAMES
  outlined,

  /// Light tint background: Back, Download PDF
  tonal,
}

/// App button.
///
/// Button.filled(title: 'SAVE', onTap: save, color: game.dark)
/// Button.tonal(title: 'Download PDF', icon: Icons.picture_as_pdf_outlined, onTap: download)
/// Button.filled(title: 'Block', color: AppColors.danger, onTap: block)
class Button extends StatelessWidget {
  const Button._({
    required this.title,
    required this.onTap,
    required this.variant,
    this.color,
    this.icon,
    this.style,
    this.isLoading = false,
    this.isDisabled = false,
    this.width,
    this.height,
  });

  factory Button.filled({
    required String title,
    required VoidCallback onTap,
    Color? color,
    IconData? icon,
    TextStyle? style,
    bool isLoading = false,
    bool isDisabled = false,
    double? width,
    double? height,
  }) {
    return Button._(
      title: title,
      onTap: onTap,
      variant: ButtonVariant.filled,
      color: color,
      icon: icon,
      style: style,
      isLoading: isLoading,
      isDisabled: isDisabled,
      width: width,
      height: height,
    );
  }

  factory Button.outlined({
    required String title,
    required VoidCallback onTap,
    Color? color,
    IconData? icon,
    TextStyle? style,
    bool isLoading = false,
    bool isDisabled = false,
    double? width,
    double? height,
  }) {
    return Button._(
      title: title,
      onTap: onTap,
      variant: ButtonVariant.outlined,
      color: color,
      icon: icon,
      style: style,
      isLoading: isLoading,
      isDisabled: isDisabled,
      width: width,
      height: height,
    );
  }

  factory Button.tonal({
    required String title,
    required VoidCallback onTap,
    Color? color,
    IconData? icon,
    TextStyle? style,
    bool isLoading = false,
    bool isDisabled = false,
    double? width,
    double? height,
  }) {
    return Button._(
      title: title,
      onTap: onTap,
      variant: ButtonVariant.tonal,
      color: color,
      icon: icon,
      style: style,
      isLoading: isLoading,
      isDisabled: isDisabled,
      width: width,
      height: height,
    );
  }

  final String title;
  final VoidCallback onTap;
  final ButtonVariant variant;

  /// Main colour. Default: AppColors.primary. Pass game.dark for game screens.
  final Color? color;
  final IconData? icon;
  final TextStyle? style;
  final bool isLoading;
  final bool isDisabled;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final disabled = isDisabled || isLoading;
    final main = color ?? AppColors.primary;

    final (Color background, Color foreground, BorderSide? border) = switch (variant) {
      ButtonVariant.filled => (
          disabled ? AppColors.disabledButton : main,
          AppColors.textInverse,
          null,
        ),
      ButtonVariant.outlined => (
          AppColors.white,
          disabled ? AppColors.textSecondary : main,
          BorderSide(color: disabled ? AppColors.borderNeutral : main.withValues(alpha: 0.4)),
        ),
      ButtonVariant.tonal => (
          disabled ? AppColors.inputFill : main.withValues(alpha: 0.10),
          disabled ? AppColors.textSecondary : main,
          null,
        ),
    };

    final borderRadius = BorderRadius.circular(AppStyles.radiusButton.r);

    return SizedBox(
      width: width ?? double.infinity,
      height: height ?? AppStyles.controlHeight.h,
      child: Material(
        color: background,
        shape: RoundedRectangleBorder(
          borderRadius: borderRadius,
          side: border ?? BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: disabled ? null : onTap,
          borderRadius: borderRadius,
          child: Center(
            child: isLoading
                ? _LoadingContent(color: foreground)
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (icon != null) ...[
                        Icon(icon, size: 18.r, color: foreground),
                        SizedBox(width: AppStyles.spacing8.w),
                      ],
                      Flexible(
                        child: Text(
                          title,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: style ?? AppStyles.text14Px.w700.kcolor(foreground),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class _LoadingContent extends StatelessWidget {
  const _LoadingContent({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return SpinKitThreeBounce(color: color, size: 20.r);
  }
}