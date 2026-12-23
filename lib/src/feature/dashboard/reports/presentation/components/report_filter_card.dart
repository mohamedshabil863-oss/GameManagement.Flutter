import 'package:management_app/import_bindings.dart';

/// Filter controls for a report. Shows only [ReportState.fields].
class ReportFilterCard extends StatefulWidget {
  const ReportFilterCard({super.key, required this.state, required this.games});

  final ReportState state;

  /// Games allotted to the user (GAME dropdown).
  final List<Game> games;

  @override
  State<ReportFilterCard> createState() => _ReportFilterCardState();
}

class _ReportFilterCardState extends State<ReportFilterCard> {
  late final _number = TextEditingController(text: widget.state.filter.number);

  ReportCubit get _cubit => context.read<ReportCubit>();

  @override
  void dispose() {
    _number.dispose();
    super.dispose();
  }

  void _set(ReportFilter Function(ReportFilter f) change) => _cubit.setFilter(change);

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final f = s.filter;
    final fields = s.fields;
    final color = f.game.dark;
    final memberLabel = s.role.childRole?.label ?? 'Member';
    final gap = AppStyles.spacing14.verticalSpace;

    final children = <Widget>[
      if (fields.contains(ReportField.dateRange))
        DateRangeFields(
          from: f.from,
          to: f.to,
          onFromChanged: (d) => _set((f) => f.copyWith(from: d.startOfDay)),
          onToChanged: (d) => _set((f) => f.copyWith(to: d.startOfDay)),
        ),
            if (fields.contains(ReportField.lsk))
        CustomDropDown<LskFilter>(
          label: 'LSK',
          dropdownItem: LskFilter.values,
          value: f.lsk,
          itemLabel: (l) => l.label,
          onChanged: (v) => _set((f) => f.copyWith(lsk: v)),
        ),
      if (fields.contains(ReportField.number))
        WordField.number(
          controller: _number,
          label: 'Number',
          hintText: 'Enter Number',
          maxLength: 3,
          onChanged: (v) => _set((f) => f.copyWith(number: v.trim())),
        ),
      if (fields.contains(ReportField.salesType))
        CustomDropDown<String>(
          label: ReportType.salesTypeLabel(s.role),
          dropdownItem: ReportType.salesTypes(s.role),
          value: f.salesType,
          onChanged: (v) => _set((f) => f.copyWith(salesType: v)),
        ),
      if (fields.contains(ReportField.member))
        CustomDropDown<String>(
          label: memberLabel,
          dropdownItem: [ReportFilter.all, ...s.members],
          value: f.member,
          onChanged: (v) => _set((f) => f.copyWith(member: v)),
        ),
      if (fields.contains(ReportField.game))
        CustomDropDown<Game>(
          label: 'Game',
          dropdownItem: widget.games,
          value: f.game,
          itemLabel: (g) => g.label,
          enabled: !f.allGames,
          onChanged: (g) => _set((f) => f.copyWith(game: g)),
        ),
      if (fields.contains(ReportField.fullView) || fields.contains(ReportField.allGames))
        Row(
          children: [
            if (fields.contains(ReportField.fullView))
              Expanded(
                child: CheckboxField(
                  label: 'Full View',
                  value: f.fullView,
                  color: color,
                  onChanged: (v) => _set((f) => f.copyWith(fullView: v)),
                ),
              ),
            if (fields.contains(ReportField.allGames))
              Expanded(
                child: CheckboxField(
                  label: 'All Game',
                  value: f.allGames,
                  color: color,
                  onChanged: (v) => _set((f) => f.copyWith(allGames: v)),
                ),
              ),
          ],
        ),
      if (!s.type.autoLoad)
        Button.filled(
          title: 'Show Report',
          color: color,
          isLoading: s.isLoading,
          onTap: _cubit.load,
        ),
    ];

    return AppCard(
      title: fields.contains(ReportField.dateRange)
          ? (s.type == ReportType.commission ? 'Filter Commission' : 'Report Filters')
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) gap,
            children[i],
          ],
        ],
      ),
    );
  }
}