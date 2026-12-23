import 'package:management_app/import_bindings.dart';

/// [AB]  Babz
///       Admin
class ProfileHeaderCard extends StatelessWidget {
  const ProfileHeaderCard({super.key, required this.profile, required this.game});

  final MyProfile profile;
  final Game game;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        children: [
          Container(
            width: 64.r,
            height: 64.r,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: game.gradient,
              shape: BoxShape.circle,
              boxShadow: AppStyles.gradientShadow(game.dark),
            ),
            child: Text(profile.initials, style: AppStyles.text22Px.w800.kcolor(AppColors.white)),
          ),
          AppStyles.spacing16.horizontalSpace,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(profile.name, style: AppStyles.text20Px.w800.dark, maxLines: 1, overflow: TextOverflow.ellipsis),
                AppStyles.spacing2.verticalSpace,
                Text(profile.role.label, style: AppStyles.text12Px.w700.secondary.caps),
              ],
            ),
          ),
        ],
      ),
    );
  }
}