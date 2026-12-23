part of 'report_cubit.dart';

@freezed
abstract class ReportState with _$ReportState {
  const ReportState._();

  const factory ReportState({
    required ReportType type,
    required UserRole role,
    required ReportFilter filter,

    /// Usernames for the member filter.
    @Default(<String>[]) List<String> members,
    ReportResult? result,
    @Default(false) bool isLoading,
    @Default(false) bool isExporting,
    String? error,
  }) = _ReportState;

  Set<ReportField> get fields => type.fieldsFor(role);

  String get title => type.titleFor(role);

  bool get canExport => result != null && !result!.isEmpty && !isLoading;
}