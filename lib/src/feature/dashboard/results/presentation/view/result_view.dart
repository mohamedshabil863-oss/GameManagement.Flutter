import 'package:management_app/import_bindings.dart';

/// Result screen (Admin / Dealer / Sub Dealer): day picker, 5 prizes,
/// complimentary numbers and Download PDF.
class ResultView extends StatelessWidget {
  const ResultView({super.key});

  @override
  Widget build(BuildContext context) {
    final game = context.read<GameCubit>().state.selected ?? Game.dr1;
    return BlocProvider(
      create: (_) => ResultCubit(game: game)..load(),
      child: const _ResultBody(),
    );
  }
}

class _ResultBody extends StatelessWidget {
  const _ResultBody();

  Future<void> _export(BuildContext context) async {
    final error = await context.read<ResultCubit>().exportPdf();
    if (error != null && context.mounted) AppSnack.show(context, error);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ResultCubit, ResultState>(
      builder: (context, s) {
        final cubit = context.read<ResultCubit>();
        final result = s.result;

        final Widget content;
        if (s.isLoading) {
          content = Padding(
            padding: EdgeInsets.symmetric(vertical: AppStyles.spacing48.h),
            child: const Center(child: CircularProgressIndicator()),
          );
        } else if (s.error != null) {
          content = EmptyState.error(message: s.error, onRetry: cubit.load);
        } else if (!s.hasResult) {
          content = const EmptyState.card(
            title: 'Result not published',
            description: 'The result for this date is not added yet.',
          );
        } else {
          content = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final t in ResultTier.values) ...[
                PrizeCard(tier: t, number: result!.prize(t)),
                AppStyles.spacing8.verticalSpace,
              ],
              AppStyles.spacing8.verticalSpace,
              AppCard(
                title: 'Complimentary Numbers',
                child: ComplimentaryGrid(numbers: result!.enteredComplimentary),
              ),
            ],
          );
        }

        return GameScreen(
          title: 'Result',
          bottom: s.hasResult
              ? Button.tonal(
                  title: 'Download PDF',
                  icon: Icons.picture_as_pdf_outlined,
                  isLoading: s.isExporting,
                  onTap: () => _export(context),
                )
              : null,
          body: RefreshIndicator(
            onRefresh: cubit.load,
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                AppStyles.screenGutter.w,
                AppStyles.spacing12.h,
                AppStyles.screenGutter.w,
                AppStyles.spacing24.h,
              ),
              children: [
                ResultDateBar(
                  date: s.date,
                  canGoNext: s.canGoNext && !s.isLoading,
                  onPrevious: cubit.previousDay,
                  onNext: cubit.nextDay,
                  onPick: cubit.load,
                ),
                AppStyles.spacing14.verticalSpace,
                content,
              ],
            ),
          ),
        );
      },
    );
  }
}