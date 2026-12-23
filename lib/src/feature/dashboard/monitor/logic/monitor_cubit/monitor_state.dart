part of 'monitor_cubit.dart';

@freezed
abstract class MonitorState with _$MonitorState {
  const MonitorState._();

  const factory MonitorState({
    required Game game,
    MonitorLimits? limits,
    @Default(<MonitorEntry>[]) List<MonitorEntry> entries,

    /// null = all categories.
        @Default(LskFilter.all) LskFilter lsk,
    DateTime? updatedAt,
    @Default(false) bool isLoading,
    @Default(false) bool isSaving,
    String? error,
  }) = _MonitorState;

  int get totalCount => entries.fold(0, (s, e) => s + e.count);
}