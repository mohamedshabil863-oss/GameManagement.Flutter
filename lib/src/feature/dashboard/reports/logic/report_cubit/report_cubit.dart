import 'package:management_app/import_bindings.dart';

part 'report_state.dart';
part 'report_cubit.freezed.dart';

/// One cubit for every report screen.
class ReportCubit extends Cubit<ReportState> {
  ReportCubit({
    required ReportType type,
    required UserRole role,
    required Game game,
    ReportsRepo? repo,
  })  : _repo = repo ?? ReportsRepo.instance,
        super(ReportState(
          type: type,
          role: role,
          filter: ReportFilter.initial(
            game,
            salesType: type.fieldsFor(role).contains(ReportField.salesType)
                ? ReportType.salesTypes(role).first
                : null,
          ),
        ));

  final ReportsRepo _repo;

  /// Ignores results of an older request when filters change fast.
  int _request = 0;

  Future<void> init() async {
    if (state.fields.contains(ReportField.member)) {
      final members = await _repo.members(state.role);
      if (isClosed) return;
      emit(state.copyWith(members: members));
    }
    if (state.type.autoLoad) await load();
  }

  /// Change one or more filter values. Auto-load reports reload at once.
  void setFilter(ReportFilter Function(ReportFilter f) change) {
    final next = change(state.filter);
    if (next == state.filter) return;
    emit(state.copyWith(filter: next));
    if (state.type.autoLoad) load();
  }

  Future<void> load() async {
    final f = state.filter;
    if (f.from.isAfter(f.to)) {
      emit(state.copyWith(error: 'From date must be before To date'));
      return;
    }
    final id = ++_request;
    emit(state.copyWith(isLoading: true, error: null));
    try {
      final result = await _repo.fetch(state.type, f, state.role);
      if (isClosed || id != _request) return;
      emit(state.copyWith(isLoading: false, result: result));
    } catch (e, s) {
      AppLogger.error(e, s);
      if (isClosed || id != _request) return;
      emit(state.copyWith(isLoading: false, error: 'Could not load report. Please try again.'));
    }
  }

  /// Returns an error message, or null when the share sheet opened.
  Future<String?> exportPdf() async {
    final result = state.result;
    if (result == null || result.isEmpty) return 'No data to download';
    emit(state.copyWith(isExporting: true));
    try {
      await PdfExport.share(
        title: state.title,
        subtitle: state.filter.summary,
        game: state.filter.game,
        fileName: state.type.fileName,
        metrics: result.pdfMetrics,
        tables: [for (final t in result.tables) t.toPdf()],
      );
      return null;
    } catch (e, s) {
      AppLogger.error(e, s);
      return 'Could not create the PDF';
    } finally {
      if (!isClosed) emit(state.copyWith(isExporting: false));
    }
  }

  /// Last Sale: delete one bill. Returns an error message or null.
  Future<String?> deleteBill(String billId) async {
    final result = state.result;
    if (result == null) return null;
    try {
      await _repo.deleteBill(billId);
      if (isClosed) return null;
      emit(state.copyWith(
        result: ReportResult(
          metricsTitle: result.metricsTitle,
          metrics: result.metrics,
          tables: [for (final t in result.tables) t.withoutRow(billId)],
        ),
      ));
      return null;
    } catch (e, s) {
      AppLogger.error(e, s);
      return 'Could not delete. The draw may be closed.';
    }
  }
}