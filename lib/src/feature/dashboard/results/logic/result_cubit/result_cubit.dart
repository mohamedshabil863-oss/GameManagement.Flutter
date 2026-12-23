import 'package:management_app/import_bindings.dart';

part 'result_state.dart';
part 'result_cubit.freezed.dart';

/// Result view (all roles) and Add Result (Master).
class ResultCubit extends Cubit<ResultState> {
  ResultCubit({required Game game, ResultsRepo? repo})
    : _repo = repo ?? ResultsRepo.instance,
      super(ResultState(game: game, date: DateTime.now().startOfDay));

  final ResultsRepo _repo;
  int _request = 0;

  Future<void> load([DateTime? date]) async {
    final day = (date ?? state.date).startOfDay;
    final id = ++_request;
    emit(state.copyWith(date: day, isLoading: true, error: null, result: null));
    try {
      final result = await _repo.fetch(state.game, day);
      if (isClosed || id != _request) return;
      emit(state.copyWith(isLoading: false, result: result));
    } catch (e, s) {
      AppLogger.error(e, s);
      if (isClosed || id != _request) return;
      emit(
        state.copyWith(isLoading: false, error: 'Could not load the result'),
      );
    }
  }

  Future<void> previousDay() =>
      load(state.date.subtract(const Duration(days: 1)));

  Future<void> nextDay() async {
    if (state.canGoNext) await load(state.date.add(const Duration(days: 1)));
  }

  /// Saves the values given; others keep their saved value.
  /// Returns an error message, or null on success.
  Future<String?> save({
    Map<ResultTier, String>? prizes,
    List<String>? complimentary,
  }) async {
    final values = [...?prizes?.values, ...?complimentary];
    if (values.every((v) => v.isEmpty)) return 'Enter at least one number';
    for (final v in values) {
      final error = DrawResult.validateNumber(v);
      if (error != null) return error;
    }

    final current =
        state.result ?? DrawResult(game: state.game, date: state.date);
    final next = current.copyWith(
      prizes: prizes == null ? null : {...current.prizes, ...prizes},
      complimentary: complimentary,
    );

    emit(state.copyWith(isSaving: true));
    try {
      final saved = await _repo.save(next);
      if (isClosed) return null;
      emit(state.copyWith(isSaving: false, result: saved));
      return null;
    } catch (e, s) {
      AppLogger.error(e, s);
      if (!isClosed) emit(state.copyWith(isSaving: false));
      return 'Could not save the result';
    }
  }

  /// Returns an error message, or null when the share sheet opened.
  Future<String?> exportPdf() async {
    final result = state.result;
    if (result == null || result.isEmpty) return 'No result to download';
    emit(state.copyWith(isExporting: true));
    try {
      await PdfExport.share(
        title: 'Result',
        subtitle: '${state.game.label}  |  ${state.date.ddMMMYYYY}',
        game: state.game,
        fileName: 'result',
        tables: [
          PdfTable(
            title: 'Main Prizes',
            headers: const ['PRICE', 'NUMBER'],
            rows: [
              for (final t in ResultTier.values) [t.title, result.prize(t)],
            ],
          ),
          PdfTable(
            title: 'Complimentary Numbers',
            headers: const ['SL.NO', 'NUMBER'],
            rows: [
              for (final (i, n) in result.enteredComplimentary.indexed)
                ['${i + 1}', n],
            ],
          ),
        ],
      );
      return null;
    } catch (e, s) {
      AppLogger.error(e, s);
      return 'Could not create the PDF';
    } finally {
      if (!isClosed) emit(state.copyWith(isExporting: false));
    }
  }
}
