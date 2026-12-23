import 'package:management_app/import_bindings.dart';

/// The signed-in user's own profile and limits (read-only).
///
/// Profile details come from the login response. With the API configured
/// the ticket price is read from the server.
/// TODO(api): booking count, block numbers and DC have no read endpoint yet.
class ProfileRepo {
  ProfileRepo._();
  static final ProfileRepo instance = ProfileRepo._();

  final _api = ApiClient.instance;

  Future<void> _delay() => Future<void>.delayed(const Duration(milliseconds: 300));

  Future<MyProfile> fetchProfile({required UserRole role, required String name}) async {
    if (AuthRepo.instance.currentUser case final user? when _api.isConfigured) {
      return MyProfile(name: user.name, username: user.username, role: user.role, games: user.games);
    }
    await _delay();
    return MyProfile(
      name: name,
      username: name.toLowerCase().replaceAll(' ', ''),
      role: role,
      games: const [Game.dr1, Game.kl, Game.dr6],
    );
  }

  Future<UserLimits> fetchMyLimits(Game game) async {
    if (_api.isConfigured) {
      final price = await PricingApi.fetchPrice(game);
      return price == null ? _sample : _sample.copyWith(ticketPrice: price);
    }
    await _delay();
    return _sample;
  }

  static const _sample = UserLimits(
    ticketPrice: TicketPrice(single: 12, double: 10, triple: 10),
    bookingCount: BookingCount(superCount: 500, box: 500, ab: 300, bc: 300, ac: 300, a: 1000, b: 1000, c: 1000),
    blockedNumbers: [
      BlockedNumber(number: '111', superLimit: 5, boxLimit: 5),
      BlockedNumber(number: '222', superLimit: 5, boxLimit: 5),
      BlockedNumber(number: '333', superLimit: 10, boxLimit: 0),
      BlockedNumber(number: '786', superLimit: 0, boxLimit: 0),
    ],
    dc: GameDc({
      DcRate.firstSuper: 400,
      DcRate.firstBoxStraight: 300,
      DcRate.firstBoxOpposite: 30,
      DcRate.firstTwoDigit: 30,
      DcRate.secondSuper: 50,
      DcRate.thirdSuper: 20,
      DcRate.fourthSuper: 20,
      DcRate.fifthSuper: 20,
      DcRate.complimentarySuper: 10,
    }),
  );
}