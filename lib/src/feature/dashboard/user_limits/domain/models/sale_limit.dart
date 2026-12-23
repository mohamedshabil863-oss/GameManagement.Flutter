import 'package:management_app/import_bindings.dart';

/// One row of "Active Sale Limits" (user + game + amount).
class SaleLimit {
  const SaleLimit({required this.userId, required this.username, required this.game, required this.amount});

  final String userId;
  final String username;
  final Game game;
  final int amount;
}
