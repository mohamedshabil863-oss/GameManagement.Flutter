import 'package:management_app/import_bindings.dart';

/// Empty and error states.
///
///   const EmptyState()                          // "No data found"
///   const EmptyState.card()                     // same, inside a white card
///   EmptyState.error(message: e, onRetry: load) // API failed
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    this.title = 'No data found',
    this.description,
    this.icon,
    this.action,
  }) : _inCard = false;

  /// Inside a white card (Winning Report, Result).
  const EmptyState.card({
    super.key,
    this.title = 'No data found',
    this.description,
    this.icon,
    this.action,
  }) : _inCard = true;

  /// API / network error with a retry button.
  factory EmptyState.error({
    Key? key,
    String? message,
    VoidCallback? onRetry,
  }) {
    return EmptyState(
      key: key,
      title: 'Something went wrong',
      description: message,
      icon: const _StateIcon(icon: Icons.cloud_off_rounded, color: AppColors.danger),
      action: onRetry == null
          ? null
          : Button.tonal(
              title: 'Try again',
              icon: Icons.refresh_rounded,
              width: 160.w,
              onTap: onRetry,
            ),
    );
  }

  final String? title;
  final String? description;
  final Widget? icon;
  final Widget? action;
  final bool _inCard;

  @override
  Widget build(BuildContext context) {
    final content = Padding(
      padding: EdgeInsets.symmetric(
        horizontal: AppStyles.spacing24.w,
        vertical: _inCard ? AppStyles.spacing32.h : 0,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          icon ??  _StateIcon(icon: Icons.inbox_outlined, color: AppColors.primary),
          AppStyles.spacing12.verticalSpace,
          if (title != null && title!.isNotEmpty)
            Text(
              title!,
              textAlign: TextAlign.center,
              style: AppStyles.text16Px.w700.dark,
            ),
          if (description != null && description!.isNotEmpty) ...[
            AppStyles.spacing6.verticalSpace,
            Text(
              description!,
              textAlign: TextAlign.center,
              style: AppStyles.text14Px.w400.secondary,
            ),
          ],
          if (action != null) ...[
            AppStyles.spacing20.verticalSpace,
            action!,
          ],
        ],
      ),
    );

    if (!_inCard) return Center(child: content);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppStyles.radiusCard.r),
        border: Border.all(color: AppColors.border),
        boxShadow: AppStyles.cardShadow,
      ),
      child: content,
    );
  }
}

class _StateIcon extends StatelessWidget {
  const _StateIcon({required this.icon, required this.color});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 56.r,
      height: 56.r,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, size: 26.r, color: color),
    );
  }
}