import 'package:management_app/import_bindings.dart';

/// The signed-in user's own profile and limits (read-only).
///
/// Profile details come from the login response; the ticket price from
/// GET /game/lottery/price-view/.
// TODO(api): no endpoint reads the caller's own booking count, block numbers
// or DC yet, so those stay empty here.
class ProfileRepo {
  ProfileRepo._();
  static final ProfileRepo instance = ProfileRepo._();

  Future<MyProfile> fetchProfile({required UserRole role, required String name}) async {
    final user = AuthRepo.instance.currentUser;
    if (user == null) throw const AppException('Session expired. Please login again.');
    return MyProfile(name: user.name, username: user.username, role: user.role, games: user.games);
  }

  Future<UserLimits> fetchMyLimits(Game game) async {
    final price = await PricingApi.fetchPrice(game);
    return UserLimits(ticketPrice: price ?? const TicketPrice());
  }
}
