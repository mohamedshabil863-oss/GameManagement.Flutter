import 'package:management_app/import_bindings.dart';

/// Filter controls a report can show.
enum ReportField { dateRange, lsk, number, member, salesType, game, fullView, allGames }

/// Every report screen. One generic [ReportView] renders all of them.
enum ReportType {
  today('Today', autoLoad: true),
  lastSale('Last Sale', autoLoad: true),
  sales('Sales Report'),
  winning('Winning Report'),
  daily('Daily Report'),
  membersDaily('Daily'),
  commission('My Commission');

  const ReportType(this._title, {this.autoLoad = false});

  final String _title;

  /// true: loads on open and on every filter change (no Show Report button).
  final bool autoLoad;

  String titleFor(UserRole role) => switch (this) {
        membersDaily => '${role.childRole?.label ?? 'Members'}s Daily',
        _ => _title,
      };

  /// Filters shown for each role.
  Set<ReportField> fieldsFor(UserRole role) {
    final members = role.childRole != null;
    final isMaster = role == UserRole.master;
    final range = ReportField.dateRange, lsk = ReportField.lsk, member = ReportField.member;
    final game = ReportField.game, fullView = ReportField.fullView, allGames = ReportField.allGames;

    return switch (this) {
      // today-sales, latest-booking and sales-report return the caller's own
      // data and everyone below them; they take no member filter.
      today => <ReportField>{lsk},
      lastSale => const <ReportField>{},
      sales => <ReportField>{range, ReportField.number, fullView},
      winning => isMaster ? <ReportField>{range, lsk, member} : <ReportField>{range, lsk, if (members) member, game, allGames},
      daily => <ReportField>{range, fullView, allGames},
      membersDaily => <ReportField>{range, member, if (isMaster) ...{fullView, allGames}},
      commission => <ReportField>{range, lsk, game, if (members) member},
    };
  }

  /// "Sales type" dropdown label and options.
  static String salesTypeLabel(UserRole role) => role == UserRole.subDealer ? 'Sales' : 'Report Type';

  static List<String> salesTypes(UserRole role) => switch (role) {
        UserRole.subDealer => const ['All Sales', 'Customer Wise'],
        UserRole.dealer => const ['Own Sales', 'Sub Dealer Sales'],
        _ => const ['Dealer Sales', 'Sub Dealer Sales'],
      };

  String get fileName => name.replaceAllMapped(RegExp('[A-Z]'), (m) => '_${m[0]!.toLowerCase()}');
}