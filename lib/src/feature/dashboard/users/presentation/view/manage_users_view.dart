import 'package:management_app/import_bindings.dart';

/// User management menu for the role below [role]: create users and set
/// their ticket price, DC, booking count, blocked numbers and sale limit.
class ManageUsersView extends StatelessWidget {
  const ManageUsersView({super.key, required this.role});

  /// Logged-in user's role (Master / Admin / Dealer).
  final UserRole role;

  @override
  Widget build(BuildContext context) {
    final child = role.childRole!;
    final items = <(IconData, Color, Color, String, Widget)>[
      (Icons.person_add_alt_outlined, const Color(0xFFFFE4D6), const Color(0xFFC2410C),
          'Create ${child.label}', UsersListView(role: role)),
      (Icons.confirmation_number_outlined, const Color(0xFFE0E7FF), const Color(0xFF4338CA),
          'Set Ticket Price', SetTicketPriceView(role: role)),
      (Icons.percent_rounded, const Color(0xFFD1FAE5), const Color(0xFF047857),
          'Set DC', SetDcView(role: role)),
      (Icons.tag_rounded, const Color(0xFFDBEAFE), const Color(0xFF2563EB),
          'Set Booking Number Count', SetBookingCountView(role: role)),
      (Icons.block_rounded, const Color(0xFFFEE2E2), const Color(0xFFDC2626),
          'Block Booking Numbers', BlockNumbersView(role: role)),
      (Icons.tune_rounded, const Color(0xFFE0E7FF), const Color(0xFF3730A3),
          'Set Sale Limit', SetSaleLimitView(role: role)),
    ];

    return GameScreen(
      title: 'Manage ${child.label}',
      body: ListView.separated(
        padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
        itemCount: items.length,
        separatorBuilder: (_, _) => AppStyles.spacing8.verticalSpace,
        itemBuilder: (context, i) {
          final (icon, tint, color, title, screen) = items[i];
          return MenuRow(
            icon: icon,
            tint: tint,
            color: color,
            title: title,
            onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen)),
          );
        },
      ),
    );
  }
}
