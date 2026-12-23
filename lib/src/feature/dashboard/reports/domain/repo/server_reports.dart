import 'package:management_app/import_bindings.dart';

/// Builds report tables from the backend's report endpoints.
///
/// today → GET /game/today-sales/, lastSale → GET /sales/latest-booking/:game/,
/// sales → GET /sales/sales-report/, winning → GET /game/winning-report/.
class ServerReports {
  const ServerReports(this._api);

  final ApiClient _api;

  static final _day = DateFormat('yyyy-MM-dd');

  Future<ReportResult> fetch(ReportType type, ReportFilter filter, UserRole role) async => switch (type) {
        ReportType.today => _today(filter),
        ReportType.lastSale => _lastSale(filter),
        ReportType.sales => _sales(filter),
        ReportType.winning => _winning(filter, role),
        // TODO(api): daily, members daily and commission reports.
        ReportType.daily || ReportType.membersDaily || ReportType.commission =>
          throw AppException('${type.titleFor(role)} is not available yet.'),
      };

  Future<ReportResult> _today(ReportFilter f) async {
    final json = _map(await _api.get(ApiUris.todaySales, query: {'game_id': f.game.apiId}));
    final rows = <ReportRow>[];
    for (final row in json.list('data')) {
      final lsk = Lsk.fromApi(row.str('lsr').toUpperCase());
      final number = row.str('number');
      if (lsk != null && !f.lsk.includes(lsk)) continue;
      if (f.number.isNotEmpty && !number.contains(f.number)) continue;
      rows.add(ReportRow([rows.length + 1, lsk?.label ?? row.str('lsr'), number, row.integer('count')]));
    }

    final volume = rows.fold<int>(0, (s, row) => s + (row.cells[3] as int));
    final date = DateTime.tryParse(json.str('date')) ?? DateTime.now();
    return ReportResult(
      metricsTitle: 'Draw Date • ${date.ddMMMYYYY}',
      metrics: [
        ReportMetric('Total Bookings', rows.length.grouped),
        ReportMetric('Total Volume', volume.grouped),
      ],
      tables: [
        ReportTableData(
          columns: const [
            ReportColumn('#', flex: 3),
            ReportColumn('LSK', flex: 5),
            ReportColumn('NUMBER', flex: 6),
            ReportColumn('COUNT', flex: 5, kind: CellKind.count, total: true),
          ],
          rows: rows,
        ),
      ],
    );
  }

  Future<ReportResult> _lastSale(ReportFilter f) async {
    final json = _map(await _api.get(ApiUris.latestBooking(f.game.apiId)));
    final bill = json['data'] is Map<String, dynamic> ? json['data'] as Map<String, dynamic> : null;
    return ReportResult(tables: [
      ReportTableData(
        columns: const [
          ReportColumn('BILL', flex: 7),
          ReportColumn('CUSTOMER', flex: 7),
          ReportColumn('COUNT', flex: 5, kind: CellKind.count, total: true),
          ReportColumn('D.AMT', flex: 6, kind: CellKind.money, total: true),
          ReportColumn('C.AMT', flex: 6, kind: CellKind.money, total: true),
        ],
        rows: [
          if (bill != null)
            ReportRow(
              [
                _bill(bill),
                bill.str('customer_name'),
                bill.integer('total_count'),
                bill.decimal('total_dc_amount'),
                bill.decimal('total_c_amount'),
              ],
              id: bill.str('id'),
            ),
        ],
      ),
    ]);
  }

  Future<ReportResult> _sales(ReportFilter f) async {
    final json = _map(await _api.get(ApiUris.salesReport, query: {
      'from_date': _day.format(f.from),
      'to_date': _day.format(f.to),
      'game_id': f.game.apiId,
      if (f.number.isNotEmpty) 'number': f.number,
      'full_view': f.fullView,
    }));

    final rows = <ReportRow>[];
    for (final row in json.list('results')) {
      if (f.member != ReportFilter.all && row.str('user') != f.member) continue;
      final count = row.containsKey('count') ? row.integer('count') : row.integer('total_count');
      final dAmount = row.containsKey('dc_amount') ? row.decimal('dc_amount') : row.decimal('total_dc_amount');
      final cAmount = row.containsKey('c_amount') ? row.decimal('c_amount') : row.decimal('total_c_amount');
      rows.add(ReportRow([
        _shortDate(row.str('date')),
        _bill(row),
        row.str('user'),
        if (f.fullView) row.str('number'),
        count,
        dAmount,
        cAmount,
      ]));
    }

    final table = ReportTableData(
      title: 'Sales Report',
      columns: [
        const ReportColumn('DATE', flex: 5),
        const ReportColumn('BILL', flex: 7),
        const ReportColumn('USER', flex: 7),
        if (f.fullView) const ReportColumn('NUMBER', flex: 5),
        const ReportColumn('COUNT', flex: 5, kind: CellKind.count, total: true),
        const ReportColumn('D.AMT', flex: 6, kind: CellKind.money, total: true),
        const ReportColumn('C.AMT', flex: 6, kind: CellKind.money, total: true),
      ],
      rows: rows,
    );
    final bills = {for (final row in rows) row.cells[1]}.length;
    final totals = table.totals;
    final offset = f.fullView ? 1 : 0;
    return ReportResult(
      metrics: [
        ReportMetric('Total Bills', bills.grouped),
        ReportMetric('Total D.Amt', (totals[4 + offset] as num).rupee, sub: 'Debit'),
        ReportMetric('Total C.Amt', (totals[5 + offset] as num).rupee, sub: 'Credit'),
      ],
      tables: [table],
    );
  }

  Future<ReportResult> _winning(ReportFilter f, UserRole role) async {
    final lsks = f.lsk.lsks;
    final query = <String, Object?>{
      'from_date': _day.format(f.from),
      'to_date': _day.format(f.to),
      if (f.allGames) 'all_games': true else 'game_id': f.game.apiId,
      // The server takes one category; groups of three are filtered below.
      'lsr': lsks.length == 1 ? lsks.single.apiValue : 'all',
    };
    if (f.member != ReportFilter.all) {
      if (await _memberId(role, f.member) case (final key, final id)) query[key] = id;
    }

    final json = _map(await _api.get(ApiUris.winningReport, query: query));
    final rows = <ReportRow>[];
    for (final row in json.list('results')) {
      final lsk = Lsk.fromApi(row.str('lsr').toUpperCase());
      final number = row.str('number');
      if (lsk != null && !f.lsk.includes(lsk)) continue;
      if (f.number.isNotEmpty && !number.contains(f.number)) continue;
      rows.add(ReportRow(
        [
          _bill(row),
          number,
          lsk?.label ?? row.str('lsr'),
          _prize(row.str('prize_type')),
          row.integer('count'),
          row.decimal('amount'),
        ],
        subtitle: row.str('dealer').isEmpty ? null : row.str('dealer'),
      ));
    }

    return ReportResult(tables: [
      ReportTableData(
        title: 'Winning Report Result',
        columns: const [
          ReportColumn('TICKET', flex: 8),
          ReportColumn('NUMBER', flex: 6),
          ReportColumn('LSK', flex: 5),
          ReportColumn('PRIZE', flex: 4),
          ReportColumn('COUNT', flex: 5, kind: CellKind.count, total: true),
          ReportColumn('AMOUNT', flex: 7, kind: CellKind.money, total: true),
        ],
        rows: rows,
      ),
    ]);
  }

  /// Query key and server id for a child username in the member filter.
  Future<(String, String)?> _memberId(UserRole role, String username) async {
    final child = role.childRole;
    if (child == null) return null;
    final key = switch (child) {
      UserRole.admin => 'admin_id',
      UserRole.dealer => 'dealer_id',
      _ => 'sub_dealer_id',
    };
    final users = await UsersRepo.instance.fetch(child);
    for (final user in users) {
      if (user.username == username) return (key, user.id);
    }
    return null;
  }

  static Map<String, dynamic> _map(Object? data) =>
      data is Map<String, dynamic> ? data : const <String, dynamic>{};

  static String _bill(Map<String, dynamic> row) {
    final bill = row.str('bill_number');
    if (bill.isNotEmpty) return bill;
    return row.containsKey('bill_id') ? row.str('bill_id') : row.str('booking_id');
  }

  static String _shortDate(String value) {
    final date = DateTime.tryParse(value);
    return date == null ? value : DateFormat('dd/MM').format(date.toLocal());
  }

  /// "FIRST_PRICE" → "1", "COMPLIMENTARY" → "C".
  static String _prize(String type) => switch (type.toUpperCase()) {
        'FIRST_PRICE' => '1',
        'SECOND_PRICE' => '2',
        'THIRD_PRICE' => '3',
        'FOURTH_PRICE' => '4',
        'FIFTH_PRICE' => '5',
        'COMPLIMENTARY' => 'C',
        final other => other,
      };
}
