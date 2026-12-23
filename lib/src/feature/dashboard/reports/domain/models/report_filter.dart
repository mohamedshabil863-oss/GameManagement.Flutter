import 'package:management_app/import_bindings.dart';

/// Values chosen in the report filter card.
@immutable
class ReportFilter {
  const ReportFilter({
    required this.from,
    required this.to,
    required this.game,
    this.lsk = LskFilter.all,
    this.number = '',
    this.member = all,
    this.salesType,
    this.fullView = false,
    this.allGames = false,
  });

  factory ReportFilter.initial(Game game, {String? salesType}) {
    final today = DateTime.now().startOfDay;
    return ReportFilter(from: today, to: today, game: game, salesType: salesType);
  }

  /// "ALL" option in the member dropdown.
  static const all = 'ALL';

  final DateTime from;
  final DateTime to;
  final Game game;
  final LskFilter lsk;
  final String number;

  /// Username of the child user, or [all].
  final String member;
  final String? salesType;
  final bool fullView;
  final bool allGames;

  ReportFilter copyWith({
    DateTime? from,
    DateTime? to,
    Game? game,
    LskFilter? lsk,
    String? number,
    String? member,
    String? salesType,
    bool? fullView,
    bool? allGames,
  }) {
    return ReportFilter(
      from: from ?? this.from,
      to: to ?? this.to,
      game: game ?? this.game,
      lsk: lsk ?? this.lsk,
      number: number ?? this.number,
      member: member ?? this.member,
      salesType: salesType ?? this.salesType,
      fullView: fullView ?? this.fullView,
      allGames: allGames ?? this.allGames,
    );
  }

  /// Query params for GET /reports/:type.
  Map<String, String> toQuery() => {
        'from': DateFormat('yyyy-MM-dd').format(from),
        'to': DateFormat('yyyy-MM-dd').format(to),
        if (!allGames) 'game': game.code,
        if (!lsk.isAll) 'lsk': lsk.apiValue,
        if (number.isNotEmpty) 'number': number,
        if (member != all) 'member': member,
        if (salesType case final type?) 'salesType': type,
        if (fullView) 'fullView': 'true',
      };

  /// One line for the PDF header.
  String get summary {
    final range = from.isSameDay(to) ? from.ddMMMYYYY : '${from.ddMMMYYYY} - ${to.ddMMMYYYY}';
    return [
      range,
      allGames ? 'All Games' : game.label,
      if (!lsk.isAll) lsk.label,
      if (number.isNotEmpty) 'No. $number',
      if (member != all) member,
      if (salesType case final type?) type,
    ].join('  |  ');
  }

  @override
  bool operator ==(Object other) =>
      other is ReportFilter &&
      other.from == from &&
      other.to == to &&
      other.game == game &&
      other.lsk == lsk &&
      other.number == number &&
      other.member == member &&
      other.salesType == salesType &&
      other.fullView == fullView &&
      other.allGames == allGames;

  @override
  int get hashCode => Object.hash(from, to, game, lsk, number, member, salesType, fullView, allGames);
}