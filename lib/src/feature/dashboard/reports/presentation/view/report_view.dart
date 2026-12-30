import 'package:management_app/import_bindings.dart';

/// Every report screen (Today, Last Sale, Sales, Winning, Daily,
/// Members Daily, My Commission) for every role.
class ReportView extends StatelessWidget {
  const ReportView({super.key, required this.type, required this.role});

  final ReportType type;
  final UserRole role;

  @override
  Widget build(BuildContext context) {
    final game = context.read<GameCubit>().state.selected ?? Game.dr1;
    return BlocProvider(
      create: (_) => ReportCubit(type: type, role: role, game: game)..init(),
      child: const _ReportBody(),
    );
  }
}

class _ReportBody extends StatelessWidget {
  const _ReportBody();

  @override
  Widget build(BuildContext context) {
    final games = context.select((GameCubit c) => c.state.visibleGames);

    return BlocBuilder<ReportCubit, ReportState>(
      builder: (context, s) {
        final cubit = context.read<ReportCubit>();
        final color = s.filter.game.dark;
        final result = s.result;
        final gap = AppStyles.spacing14.verticalSpace;
        final isLastSale = s.type == ReportType.lastSale;

        final children = <Widget>[
          if (!isLastSale && s.fields.isNotEmpty)
            ReportFilterCard(state: s, games: games),
          if (s.isLoading && result != null) LinearProgressIndicator(color: color, minHeight: 2),
          if (s.error != null)
            EmptyState.error(message: s.error, onRetry: cubit.load)
          else if (s.isLoading && result == null)
            Padding(
              padding: EdgeInsets.symmetric(vertical: AppStyles.spacing48.h),
              child: Center(child: CircularProgressIndicator(color: color)),
            )
          else if (result != null) ...[
            if (result.metrics.isNotEmpty) ReportMetrics(result: result, color: color),
            if (result.isEmpty && result.tables.length > 1)
              const EmptyState.card()
            else
              for (final t in result.tables)
                ReportTableCard(table: t),
            ReportPdfButton(state: s),
          ],
        ];

        return GameScreen(
          title: s.title,
          actions: [
            if (s.type.autoLoad)
              IconButton(
                onPressed: s.isLoading ? null : cubit.load,
                icon: Icon(Icons.refresh_rounded, size: AppStyles.iconSize.r, color: AppColors.textBody),
              ),
          ],
          body: RefreshIndicator(
            color: color,
            onRefresh: cubit.load,
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                AppStyles.screenGutter.w,
                AppStyles.spacing12.h,
                AppStyles.screenGutter.w,
                AppStyles.spacing24.h,
              ),
              children: [
                for (var i = 0; i < children.length; i++) ...[
                  if (i > 0) gap,
                  children[i],
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}