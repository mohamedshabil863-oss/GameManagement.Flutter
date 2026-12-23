import 'package:management_app/import_bindings.dart';

/// Report data. Uses [ServerReports] when the API is configured, sample
/// data otherwise. The server only returns the caller's own hierarchy.
class ReportsRepo {
  ReportsRepo._();
  static final ReportsRepo instance = ReportsRepo._();

  final _api = ApiClient.instance;

  static const _customers = ['Khaleesi', 'Mahesh', 'Sidhheque', 'Vipi', 'Babz', 'Anu', 'Rahul'];

  Future<void> _delay() => Future<void>.delayed(const Duration(milliseconds: 400));

  /// Usernames for the member filter (direct children of [role]).
  Future<List<String>> members(UserRole role) async {
    final child = role.childRole;
    if (child == null) return const [];
    final users = await UsersRepo.instance.fetch(child);
    return users.map((u) => u.username).toList();
  }

  Future<ReportResult> fetch(ReportType type, ReportFilter filter, UserRole role) async {
    if (_api.isConfigured) return ServerReports(_api).fetch(type, filter, role);

    await _delay();
    final rnd = Random(filter.hashCode ^ type.index);
    final members = filter.member == ReportFilter.all ? await this.members(role) : [filter.member];
    final memberLabel = (role.childRole?.label ?? 'Member').toUpperCase();

    return switch (type) {
      ReportType.today => _today(rnd, filter),
      ReportType.lastSale => _lastSale(rnd, filter),
      ReportType.sales => _sales(rnd, filter, members),
      ReportType.winning => _winning(rnd, filter),
      ReportType.daily => _daily(rnd, filter),
      ReportType.membersDaily => _membersDaily(rnd, filter, members, memberLabel, detailed: role == UserRole.master),
      ReportType.commission => _commission(rnd, filter, members, memberLabel),
    };
  }

  Future<void> deleteBill(String billId) async {
    // TODO(api): no delete-bill endpoint yet.
    if (_api.isConfigured) throw const AppException('Deleting a bill is not available yet.');
    await _delay();
  }

  // Sample data

  List<Lsk> _lsks(ReportFilter f) => f.lsk.isAll ? Lsk.values : f.lsk.lsks;

  String _number(Random r, Lsk lsk, ReportFilter f) {
    if (f.number.isNotEmpty) return f.number;
    return List.generate(lsk.digits, (_) => r.nextInt(10)).join();
  }

  List<DateTime> _days(ReportFilter f) {
    final days = <DateTime>[];
    for (var d = f.from.startOfDay; !d.isAfter(f.to); d = d.add(const Duration(days: 1))) {
      days.add(d);
      if (days.length == 31) break;
    }
    return days;
  }

  ReportResult _today(Random r, ReportFilter f) {
    final lsks = _lsks(f);
    final rows = List.generate(12 + r.nextInt(10), (i) {
      final lsk = lsks[r.nextInt(lsks.length)];
      return ReportRow([i + 1, lsk.label, _number(r, lsk, f), 1 + r.nextInt(40)]);
    });
    final volume = rows.fold<int>(0, (s, row) => s + (row.cells[3] as int));
    return ReportResult(
      metricsTitle: 'Draw Date • ${DateTime.now().ddMMMYYYY}',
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

  ReportResult _lastSale(Random r, ReportFilter f) {
    final rows = List.generate(5 + r.nextInt(6), (i) {
      final lsk = Lsk.values[r.nextInt(Lsk.values.length)];
      final count = 1 + r.nextInt(20);
      final d = count * (lsk.digits == 1 ? 12 : 10);
      return ReportRow(
        [lsk.label, _number(r, lsk, f), count, d, d - count * 2],
        id: 'BILL${1000 + i}',
      );
    });
    return ReportResult(tables: [
      ReportTableData(
        columns: const [
          ReportColumn('LSK', flex: 5),
          ReportColumn('NUMBER', flex: 6),
          ReportColumn('COUNT', flex: 5, kind: CellKind.count, total: true),
          ReportColumn('D.AMT', flex: 6, kind: CellKind.money, total: true),
          ReportColumn('C.AMT', flex: 6, kind: CellKind.money, total: true),
        ],
        rows: rows,
      ),
    ]);
  }

  ReportResult _sales(Random r, ReportFilter f, List<String> members) {
    final names = members.isEmpty ? _customers : members;
    final rows = <ReportRow>[];
    for (final day in _days(f)) {
      for (var i = 0; i < 2 + r.nextInt(4); i++) {
        final count = 5 + r.nextInt(60);
        final d = count * 10;
        rows.add(ReportRow([
          DateFormat('dd/MM').format(day),
          '${f.game.code}${10000 + r.nextInt(90000)}',
          names[r.nextInt(names.length)],
          count,
          d,
          d - count * 2,
        ]));
      }
    }
    final table = ReportTableData(
      title: 'Sales Report',
      columns: const [
        ReportColumn('DATE', flex: 5),
        ReportColumn('BILL', flex: 7),
        ReportColumn('USER', flex: 7),
        ReportColumn('COUNT', flex: 5, kind: CellKind.count, total: true),
        ReportColumn('D.AMT', flex: 6, kind: CellKind.money, total: true),
        ReportColumn('C.AMT', flex: 6, kind: CellKind.money, total: true),
      ],
      rows: rows,
    );
    final t = table.totals;
    return ReportResult(
      metrics: [
        ReportMetric('Total Bills', rows.length.grouped),
        ReportMetric('Total D.Amt', (t[4] as num).rupee, sub: 'Debit'),
        ReportMetric('Total C.Amt', (t[5] as num).rupee, sub: 'Credit'),
      ],
      tables: [table],
    );
  }

  ReportResult _winning(Random r, ReportFilter f) {
    const prizes = [5000, 500, 250, 100, 50];
    final lsks = _lsks(f);
    final rows = List.generate(r.nextInt(7), (i) {
      final lsk = lsks[r.nextInt(lsks.length)];
      final tier = r.nextInt(prizes.length);
      final count = 1 + r.nextInt(5);
      return ReportRow(
        ['TK-${10000 + r.nextInt(90000)}', _number(r, lsk, f), lsk.label, '${tier + 1}', count, prizes[tier] * count],
        subtitle: _customers[r.nextInt(_customers.length)],
      );
    });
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

  List<Object> _ledger(Random r, Object first) {
    final sale = 2000 + r.nextInt(20000);
    final comm = (sale * 0.1).round();
    final win = r.nextInt(sale);
    return [first, sale, comm, win, sale - comm - win];
  }

  static const _ledgerCols = [
    ReportColumn('SALE', flex: 6, kind: CellKind.money, total: true),
    ReportColumn('COMM', flex: 5, kind: CellKind.money, total: true),
    ReportColumn('WIN', flex: 5, kind: CellKind.money, total: true),
    ReportColumn('BAL', flex: 6, kind: CellKind.balance, total: true),
  ];

  ReportResult _daily(Random r, ReportFilter f) {
    return ReportResult(tables: [
      ReportTableData(
        columns: const [ReportColumn('DATE', flex: 6), ..._ledgerCols],
        rows: [for (final d in _days(f)) ReportRow(_ledger(r, DateFormat('dd/MM').format(d)))],
      ),
    ]);
  }

  ReportResult _membersDaily(
    Random r,
    ReportFilter f,
    List<String> members,
    String memberLabel, {
    required bool detailed,
  }) {
    final summary = ReportTableData(
      title: 'Summary',
      columns: [ReportColumn(memberLabel, flex: 7), ..._ledgerCols],
      rows: [for (final m in members) ReportRow(_ledger(r, m))],
    );
    if (!detailed) return ReportResult(tables: [summary]);

    final detail = ReportTableData(
      title: 'Detailed',
      columns: [const ReportColumn('DATE', flex: 5), ReportColumn(memberLabel, flex: 7), ..._ledgerCols],
      rows: [
        for (final d in _days(f))
          for (final m in members)
            ReportRow([DateFormat('dd/MM').format(d), ..._ledger(r, m)]),
      ],
    );
    return ReportResult(tables: [summary, detail]);
  }

  ReportResult _commission(Random r, ReportFilter f, List<String> members, String memberLabel) {
    final lsks = _lsks(f);
    final names = members.isEmpty ? [for (final l in lsks) l.label] : members;
    final firstCol = members.isEmpty ? 'LSK' : memberLabel;

    final summary = ReportTableData(
      title: 'Summary',
      columns: [
        ReportColumn(firstCol, flex: 7),
        const ReportColumn('COUNT', flex: 5, kind: CellKind.count, total: true),
        const ReportColumn('COMM', flex: 6, kind: CellKind.money, total: true),
      ],
      rows: [
        for (final n in names)
          () {
            final count = 10 + r.nextInt(200);
            return ReportRow([n, count, count * (1 + r.nextInt(2))]);
          }(),
      ],
    );

    final detail = ReportTableData(
      title: 'Detailed Report',
      columns: const [
        ReportColumn('DATE', flex: 5),
        ReportColumn('LSK', flex: 4),
        ReportColumn('COUNT', flex: 5, kind: CellKind.count, total: true),
        ReportColumn('DC', flex: 3, kind: CellKind.money),
        ReportColumn('COMM', flex: 5, kind: CellKind.money, total: true),
      ],
      rows: [
        for (final d in _days(f))
          for (final l in lsks)
            () {
              final count = r.nextInt(80);
              final dc = l.digits == 1 ? 2 : 1;
              return ReportRow([DateFormat('dd/MM').format(d), l.label, count, dc, count * dc]);
            }(),
      ],
    );
    return ReportResult(tables: [summary, detail]);
  }
}