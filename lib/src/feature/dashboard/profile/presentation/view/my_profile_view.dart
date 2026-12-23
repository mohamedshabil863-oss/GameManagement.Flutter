import 'package:management_app/import_bindings.dart';

/// My Profile (Admin, Dealer, Sub Dealer): header + 5 read-only pages.
class MyProfileView extends StatelessWidget {
  const MyProfileView({super.key, required this.role, required this.name});

  final UserRole role;
  final String name;

  @override
  Widget build(BuildContext context) {
    final game = context.read<GameCubit>().state.selected ?? Game.dr1;
    return BlocProvider(
      create: (_) => ProfileCubit(role: role, name: name, game: game)..load(),
      child: const _MyProfileBody(),
    );
  }
}

class _MyProfileBody extends StatelessWidget {
  const _MyProfileBody();

  void _open(BuildContext context, Widget page) {
    final cubit = context.read<ProfileCubit>();
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => BlocProvider.value(value: cubit, child: page)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = <(IconData, Color, Color, String, Widget)>[
      (Icons.confirmation_number_outlined, const Color(0xFFE0E7FF), const Color(0xFF4338CA), 'My Ticket Price',
          const MyTicketPriceView()),
      (Icons.tag_rounded, const Color(0xFFDBEAFE), const Color(0xFF2563EB), 'My Booking Count',
          const MyBookingCountView()),
      (Icons.block_rounded, const Color(0xFFFEE2E2), const Color(0xFFDC2626), 'My Block Numbers',
          const MyBlockNumbersView()),
      (Icons.percent_rounded, const Color(0xFFDCFCE7), const Color(0xFF15803D), 'My DC', const MyDcView()),
      (Icons.sports_esports_outlined, const Color(0xFFFEF3C7), const Color(0xFFB45309), 'Alloted Games',
          const MyGamesView()),
    ];

    return BlocBuilder<ProfileCubit, ProfileState>(
      builder: (context, s) {
        return GameScreen(
          title: 'My Profile',
          body: ListView(
            padding: EdgeInsets.fromLTRB(
              AppStyles.screenGutter.w,
              AppStyles.spacing12.h,
              AppStyles.screenGutter.w,
              AppStyles.spacing24.h,
            ),
            children: [
              if (s.error != null)
                EmptyState.error(message: s.error, onRetry: context.read<ProfileCubit>().load)
              else if (s.profile == null)
                Padding(
                  padding: EdgeInsets.symmetric(vertical: AppStyles.spacing48.h),
                  child: const Center(child: CircularProgressIndicator()),
                )
              else ...[
                ProfileHeaderCard(profile: s.profile!, game: s.game),
                AppStyles.spacing16.verticalSpace,
                for (final (icon, tint, color, title, page) in items) ...[
                  MenuRow(icon: icon, tint: tint, color: color, title: title, onTap: () => _open(context, page)),
                  AppStyles.spacing12.verticalSpace,
                ],
              ],
            ],
          ),
        );
      },
    );
  }
}