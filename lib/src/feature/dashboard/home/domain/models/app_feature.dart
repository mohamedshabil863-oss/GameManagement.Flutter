import 'package:management_app/import_bindings.dart';

/// Every dashboard tile.
/// Every tile icon uses the selected game's colour (FeatureTile).
enum AppFeature {
  numberBooking('Number Booking', Icons.dialpad_rounded),
  today('Today', Icons.calendar_today_outlined),
  monitor('Monitor', Icons.desktop_windows_outlined),
  lastSale('Last Sale', Icons.schedule_rounded),
  salesReport('Sales Report', Icons.bar_chart_rounded),
  winning('Winning', Icons.workspace_premium_outlined),
  dailyReport('Daily Report', Icons.event_note_outlined),
  adminsDaily('Admins Daily', Icons.group_outlined),
  dealersDaily('Dealers Daily', Icons.group_outlined),
  subDealersDaily('Sub Dealers Daily', Icons.group_outlined),
  result('Result', Icons.emoji_events_outlined),
  myCommission('My Commission', Icons.percent_rounded),
  manageAdmin('Manage Admin', Icons.person_add_alt_outlined),
  manageDealer('Manage Dealer', Icons.person_add_alt_outlined),
  manageSubDealer('Manage Sub Dealer', Icons.person_add_alt_outlined),
  myProfile('My Profile', Icons.person_outline_rounded),
  addResult('Add Result', Icons.add_circle_outline_rounded),
  setMonitor('Set Monitor', Icons.tune_rounded),
  settings('Settings', Icons.settings_outlined);

  const AppFeature(this.label, this.icon);

  final String label;
  final IconData icon;

  /// Tiles for [role], in dashboard order.
  /// [showMyProfile] / [showMyCommission] come from the user's permissions.
  static List<AppFeature> forRole(
    UserRole role, {
    bool showMyProfile = true,
    bool showMyCommission = true,
  }) {
    final list = switch (role) {
      UserRole.master => const [
          today, monitor,
          lastSale, salesReport,
          winning, adminsDaily,
          manageAdmin, addResult,
          setMonitor, settings,
        ],
      UserRole.admin => const [
          today, lastSale,
          salesReport, winning,
          dailyReport, dealersDaily,
          result, myCommission,
          manageDealer, myProfile,
          monitor,
        ],
      UserRole.dealer => const [
          numberBooking, lastSale,
          salesReport, winning,
          dailyReport, subDealersDaily,
          result, myCommission,
          manageSubDealer, myProfile,
        ],
      UserRole.subDealer => const [
          numberBooking, lastSale,
          salesReport, winning,
          dailyReport, result,
          myCommission, myProfile,
        ],
    };

    return list
        .where((f) => showMyProfile || f != myProfile)
        .where((f) => showMyCommission || f != myCommission)
        .toList();
  }
}