import 'package:management_app/import_bindings.dart';

/// Circle with the first letter. Red tint when blocked.
/// [showStatusDot] = large Details version with white ring + status dot.
class UserAvatar extends StatelessWidget {
  const UserAvatar({super.key, required this.user, this.size = 44, this.showStatusDot = false});

  final ManagedUser user;
  final double size;
  final bool showStatusDot;

  @override
  Widget build(BuildContext context) {
    final color = user.isBlocked ? AppColors.danger : AppColors.primary;
    final s = size.r;
    return SizedBox(
      width: s,
      height: s,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: s,
            height: s,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withValues(alpha: 0.10),
              border: showStatusDot ? Border.all(color: AppColors.white, width: 4) : null,
              boxShadow: showStatusDot
                  ? const [BoxShadow(color: AppColors.shadowPrimary, blurRadius: 16, offset: Offset(0, 6))]
                  : null,
            ),
            child: Text(
              user.initial,
              style: TextStyle(fontSize: s * 0.4, fontWeight: FontWeight.w800, color: color),
            ),
          ),
          if (showStatusDot)
            Positioned(
              right: 0,
              bottom: 0,
              child: Container(
                width: s * 0.3,
                height: s * 0.3,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: user.isBlocked ? AppColors.danger : AppColors.success,
                  border: Border.all(color: AppColors.white, width: 4),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
