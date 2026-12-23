import 'package:management_app/import_bindings.dart';

/// Signed-in user with role and logout.
class ProfileCard extends StatelessWidget {
  const ProfileCard({
    super.key,
    required this.game,
    required this.name,
    required this.role,
    required this.onLogout,
  });

  final Game game;
  final String name;
  final UserRole role;
  final VoidCallback onLogout;

  String get _roleTitle => role == UserRole.master ? 'Master Admin' : role.label;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.all(15.r),
      child: Row(
        children: [
          SizedBox(
            width: 44.r,
            height: 44.r,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [game.light, game.dark],
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Icon(Icons.shield_outlined, size: 20.r, color: Colors.white),
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Container(
                    width: 11.r,
                    height: 11.r,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.success,
                      border: Border.all(color: AppColors.white, width: 2),
                    ),
                  ),
                ),
              ],
            ),
          ),
          AppStyles.spacing12.horizontalSpace,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  name.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppStyles.text14Px.w800.dark,
                ),
                AppStyles.spacing2.verticalSpace,
                Text.rich(
                  TextSpan(
                    text: 'Role: ',
                    style: AppStyles.text12Px.w500.secondary,
                    children: [
                      TextSpan(text: _roleTitle, style: AppStyles.text12Px.w600.kcolor(game.dark)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Button.outlined(
            title: 'Logout',
            icon: Icons.logout_rounded,
            color: AppColors.textMuted,
            width: 96.w,
            height: 32.h,
            style: AppStyles.text12Px.w600.kcolor(AppColors.textMuted),
            onTap: onLogout,
          ),
        ],
      ),
    );
  }
}
