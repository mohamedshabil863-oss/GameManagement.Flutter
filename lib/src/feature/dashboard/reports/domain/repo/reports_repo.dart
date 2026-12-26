import 'package:management_app/import_bindings.dart';

/// Report data from the server (see [ServerReports]). The server only
/// returns the caller's own hierarchy.
class ReportsRepo {
  ReportsRepo._();
  static final ReportsRepo instance = ReportsRepo._();

  final _server = ServerReports(ApiClient.instance);

  /// Usernames for the member filter (direct children of [role]).
  Future<List<String>> members(UserRole role) async {
    final child = role.childRole;
    if (child == null) return const [];
    final users = await UsersRepo.instance.fetch(child);
    return users.map((u) => u.username).toList();
  }

  Future<ReportResult> fetch(ReportType type, ReportFilter filter, UserRole role) =>
      _server.fetch(type, filter, role);

  // TODO(api): no delete-bill endpoint yet.
  Future<void> deleteBill(String billId) async =>
      throw const AppException('Deleting a bill is not available yet.');
}
