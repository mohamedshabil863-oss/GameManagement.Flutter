import 'package:management_app/import_bindings.dart';

/// White row: avatar + username + games (or "Blocked") + chevron circle.
class UserListItem extends StatelessWidget {
  const UserListItem({super.key, required this.user, required this.onTap});

  final ManagedUser user;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppStyles.radiusCard.r);
    return Material(
      color: AppColors.white,
      shape: RoundedRectangleBorder(borderRadius: radius, side: BorderSide(color: AppColors.border)),
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: SizedBox(
          height: 76.h,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Row(
              children: [
                UserAvatar(user: user),
                AppStyles.spacing12.horizontalSpace,
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.username,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppStyles.text14Px.w700.dark,
                      ),
                      AppStyles.spacing4.verticalSpace,
                      Text(
                        user.isBlocked ? 'Blocked' : user.gamesText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: user.isBlocked ? AppStyles.text12Px.w600.danger : AppStyles.text12Px.w500.secondary,
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 32.r,
                  height: 32.r,
                  decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.inputFill),
                  child: Icon(Icons.chevron_right_rounded, size: 18.r, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
