part of 'result_cubit.dart';

@freezed
abstract class ResultState with _$ResultState {
  const ResultState._();

  const factory ResultState({
    required Game game,
    required DateTime date,

    /// null = not published for [date].
    DrawResult? result,
    @Default(false) bool isLoading,
    @Default(false) bool isSaving,
    @Default(false) bool isExporting,
    String? error,
  }) = _ResultState;

  /// No results for future dates.
  bool get canGoNext => date.isBefore(DateTime.now().startOfDay);

  bool get hasResult => result != null && !result!.isEmpty;
}