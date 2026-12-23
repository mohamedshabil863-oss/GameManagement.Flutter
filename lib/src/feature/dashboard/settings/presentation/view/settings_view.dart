import 'package:management_app/import_bindings.dart';

/// Master settings for the selected game.
/// Item 7 (Enable/Disable Booking) is a direct toggle.
class SettingsView extends StatelessWidget {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    final game = context.read<GameCubit>().state.selected ?? Game.dr1;
    return BlocProvider(
      create: (_) => SettingsCubit(game: game)..load(),
      child: const _SettingsMenu(),
    );
  }
}

class _SettingsMenu extends StatelessWidget {
  const _SettingsMenu();

  Future<void> _toggleBooking(BuildContext context, bool enable) async {
    if (!enable) {
      final ok = await ConfirmDialog.show(
        context,
        title: 'Disable booking?',
        message:
            'No one will be able to book numbers for this game until you enable it again.',
        confirmText: 'Disable',
        icon: Icons.pause_circle_outline_rounded,
        isDestructive: true,
      );
      if (!ok || !context.mounted) return;
    }
    final error = await context.read<SettingsCubit>().setBookingEnabled(enable);
    if (context.mounted && error != null) AppSnack.show(context, error);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = context.select(
      (SettingsCubit c) => c.state.settings?.bookingEnabled,
    );
    final isSaving = context.select((SettingsCubit c) => c.state.isSaving);

    final before = <(IconData, Color, Color, String, Widget)>[
      (
        Icons.schedule_rounded,
        const Color(0xFFE0F2FE),
        const Color(0xFF0284C7),
        'Booking Time',
        const BookingTimeView(),
      ),
      (
        Icons.confirmation_number_outlined,
        const Color(0xFFE0E7FF),
        const Color(0xFF4338CA),
        'Ticket Price',
        const GameTicketPriceView(),
      ),
      (
        Icons.percent_rounded,
        const Color(0xFFDCFCE7),
        const Color(0xFF15803D),
        'Set DC',
        const GameDcView(),
      ),
      (
        Icons.tag_rounded,
        const Color(0xFFDBEAFE),
        const Color(0xFF2563EB),
        'Booking Number Count',
        const GameBookingCountView(),
      ),
      (
        Icons.block_rounded,
        const Color(0xFFFEE2E2),
        const Color(0xFFDC2626),
        'Block Booking Number',
        const GameBlockNumbersView(),
      ),
      (
        Icons.palette_outlined,
        const Color(0xFFF3E8FF),
        const Color(0xFF7C3AED),
        'Set Game Color',
        const GameColorView(),
      ),
      (
        Icons.emoji_events_outlined,
        const Color(0xFFFEF3C7),
        const Color(0xFFB45309),
        'Win Prices',
        const WinPricesView(),
      ),
    ];
    final after = <(IconData, Color, Color, String, Widget)>[
      (
        Icons.event_repeat_rounded,
        const Color(0xFFECFEFF),
        const Color(0xFF0891B2),
        "Tomorrow's Booking Number Count",
        const TomorrowCountView(),
      ),
      (
        Icons.timer_outlined,
        const Color(0xFFF1F5F9),
        const Color(0xFF475569),
        'Logout Time',
        const LogoutTimeView(),
      ),
      (
        Icons.lock_outline_rounded,
        const Color(0xFFDCFCE7),
        const Color(0xFF15803D),
        'Change Password',
        const ChangePasswordView(),
      ),
    ];

    Widget menu((IconData, Color, Color, String, Widget) item) {
      final (icon, tint, color, title, screen) = item;
      return Padding(
        padding: EdgeInsets.only(bottom: 8.h),
        child: MenuRow(
          icon: icon,
          tint: tint,
          color: color,
          title: title,
          onTap: () => openSettingsScreen(context, screen),
        ),
      );
    }

    return GameScreen(
      title: 'Settings',
      body: ListView(
        padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(4.w, 0, 4.w, 16.h),
            child: Text(
              'Configure operational parameters, timings, and platform access.',
              style: AppStyles.text13Px.w500.secondary,
            ),
          ),
          ...before.map(menu),
          Padding(
            padding: EdgeInsets.only(bottom: 8.h),
            child: MenuRow(
              icon: Icons.power_settings_new_rounded,
              tint: const Color(0xFFFFEDD5),
              color: const Color(0xFFC2410C),
              title: 'Enable / Disable Booking',
              onTap: () =>
                  openSettingsScreen(context, const BookingStatusView()),
              trailing: Switch(
                value: enabled ?? false,
                onChanged: (enabled == null || isSaving)
                    ? null
                    : (v) => _toggleBooking(context, v),
              ),
            ),
          ),
          ...after.map(menu),
        ],
      ),
    );
  }
}
