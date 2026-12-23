import 'package:management_app/import_bindings.dart';

/// Read-only: games allotted to me.
class MyGamesView extends StatelessWidget {
  const MyGamesView({super.key});

  @override
  Widget build(BuildContext context) {
    return ProfilePage(
      title: 'Alloted Games',
      builder: (profile, limits) => [
        if (profile.games.isEmpty)
          const EmptyState.card(title: 'No games allotted')
        else
          AppCard(
            padding: EdgeInsets.zero,
            clip: true,
            child: Column(
              children: [
                for (final (i, g) in profile.games.indexed)
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: AppStyles.cardPadding.w, vertical: AppStyles.spacing10.h),
                    decoration: BoxDecoration(
                      border: i == 0 ? null : const Border(top: BorderSide(color: AppColors.borderNeutral)),
                    ),
                    child: Row(
                      children: [
                        GameIconTile(game: g, size: 40),
                        AppStyles.spacing12.horizontalSpace,
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(g.label, style: AppStyles.text14Px.w800.dark),
                              Text(g.subtitle, style: AppStyles.text12Px.w500.secondary),
                            ],
                          ),
                        ),
                        const StatusPill(label: 'Active', color: AppColors.success),
                      ],
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}