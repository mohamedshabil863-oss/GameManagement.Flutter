// Checks every connected endpoint against the backend API docs: method,
// path, query, headers and body of each request, and how the app reads the
// documented example responses. The server is faked with MockClient.

import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:management_app/import_bindings.dart';

/// A canned answer for one endpoint.
typedef Reply = (int status, Object? body);

class FakeServer {
  final requests = <http.Request>[];
  final _routes = <String, Reply Function(http.Request)>{};

  /// [path] is relative to /api/v1, e.g. '/core/login/'.
  void on(String method, String path, Reply Function(http.Request request) reply) =>
      _routes['$method $path'] = reply;

  void reply(String method, String path, int status, Object? body) => on(method, path, (_) => (status, body));

  http.Client get client => MockClient((request) async {
        requests.add(request);
        final path = request.url.path.replaceFirst('/api/v1', '');
        final route = _routes['${request.method} $path'];
        if (route == null) return http.Response('{"detail": "Not found."}', 404);
        final (status, body) = route(request);
        return http.Response(jsonEncode(body), status, headers: {'content-type': 'application/json'});
      });

  http.Request last(String method, String path) =>
      requests.lastWhere((r) => r.method == method && r.url.path == '/api/v1$path');

  Map<String, dynamic> bodyOf(http.Request request) => jsonDecode(request.body) as Map<String, dynamic>;
}

late FakeServer server;

Future<AuthUser> loginWith(Object? response, {int status = 200}) {
  server.reply('POST', '/core/login/', status, response);
  return AuthRepo.instance.login(username: 'master1', password: 'secret');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    AppEnv.init(AppFlavor.development);
    server = FakeServer();
    ApiClient.instance
      ..client = server.client
      ..configure(token: () => 'tok123', onUnauthorized: () {});
    await AuthRepo.instance.logout();
  });

  group('Login POST /core/login/', () {
    test('sends {username, password} as JSON without a token', () async {
      await loginWith({'token': 'abc', 'user': {'id': 1, 'username': 'master1', 'user_type': 'MASTER'}});
      final request = server.last('POST', '/core/login/');
      expect(request.url.toString(), 'http://3.109.200.21/api/v1/core/login/');
      expect(server.bodyOf(request), {'username': 'master1', 'password': 'secret'});
      expect(request.headers['Content-Type'], startsWith('application/json'));
      expect(request.headers.containsKey('Authorization'), isFalse);
    });

    test('the real login response: "Token <key>" is sent once on later calls', () async {
      ApiClient.instance.configure(token: () => null, onUnauthorized: () {});
      final user = await loginWith({
        'token': 'Token 0123456789abcdef',
        'user_id': 1,
        'username': 'master',
        'user_type': 'MASTER',
        'show_my_profile': true,
        'day_total': true,
        'screenshot': true,
        'my_commission': true,
        'today': true,
        'blocked': false,
        'games': [
          {'id': 1, 'name': 'DR 1'},
          {'id': 2, 'name': 'KL'},
          {'id': 3, 'name': 'DR 6'},
          {'id': 4, 'name': 'DR 8'},
        ],
      });
      expect(user.id, '1');
      expect(user.username, 'master');
      expect(user.role, UserRole.master);
      expect(user.games, Game.values);
      expect(user.permissions, UserPermission.values.toSet());
      expect(await AuthRepo.instance.token(), '0123456789abcdef');

      // Later calls carry the stored token exactly once.
      final stored = await AuthRepo.instance.token();
      ApiClient.instance.configure(token: () => stored, onUnauthorized: () {});
      server.reply('GET', '/core/list/users/', 200, {'status': 'success', 'data': []});
      await UsersRepo.instance.fetch(UserRole.admin);
      expect(server.last('GET', '/core/list/users/').headers['Authorization'], 'Token 0123456789abcdef');
    });

    test('a prefixed token is never sent twice', () {
      expect(ApiClient.authorizationHeader('Token abc'), 'Token abc');
      expect(ApiClient.authorizationHeader('abc'), 'Token abc');
    });

    test('reads token and user, and stores the session', () async {
      final user = await loginWith({
        'token': 'abc',
        'user': {'id': 7, 'username': 'admin1', 'full_name': 'Admin One', 'user_type': 'ADMIN', 'games': [1, 3]},
      });
      expect(user.role, UserRole.admin);
      expect(user.id, '7');
      expect(user.name, 'Admin One');
      expect(user.games, [Game.dr1, Game.dr6]);
      expect(await AuthRepo.instance.token(), 'abc');
      expect((await AuthRepo.instance.me())?.role, UserRole.admin);
    });

    test('accepts a flat response with key and user_type', () async {
      final user = await loginWith({'key': 'abc', 'id': 3, 'username': 'd1', 'user_type': 'DEALER'});
      expect(user.role, UserRole.dealer);
      expect(await AuthRepo.instance.token(), 'abc');
    });

    test('accepts {status, data: {token, ...}}', () async {
      final user = await loginWith({
        'status': 'success',
        'data': {'token': 'abc', 'user_type': 'SUB_DEALER', 'id': 9},
      });
      expect(user.role, UserRole.subDealer);
    });

    test('token only: Master found through the Master-only endpoint', () async {
      server.reply('GET', '/core/list/sub-dealer/0/', 200, {'status': 'success', 'data': []});
      final user = await loginWith({'token': 'abc'});
      expect(user.role, UserRole.master);
      expect(server.last('GET', '/core/list/sub-dealer/0/').headers['Authorization'], 'Token abc');
    });

    test('token only: Sub Dealer found when list/users is refused', () async {
      server
        ..reply('GET', '/core/list/sub-dealer/0/', 403, {'status': 'failed', 'detail': "you don't have permission"})
        ..reply('GET', '/core/list/users/', 403, {'status': 'failed', 'detail': "you don't have permission"});
      expect((await loginWith({'token': 'abc'})).role, UserRole.subDealer);
    });

    test('token only: Admin found from its dealers', () async {
      server
        ..reply('GET', '/core/list/sub-dealer/0/', 403, {'status': 'failed', 'detail': 'no'})
        ..reply('GET', '/core/list/users/', 200, {
          'status': 'success',
          'data': [
            {'id': 21, 'username': 'dealer_one', 'user_type': 'DEALER'},
          ],
        });
      expect((await loginWith({'token': 'abc'})).role, UserRole.admin);
    });

    test('wrong password shows the server message', () async {
      final login = loginWith(
        {'non_field_errors': ['Unable to log in with provided credentials.']},
        status: 400,
      );
      await expectLater(
        login,
        throwsA(isA<AuthException>()
            .having((e) => e.wrongCredentials, 'wrongCredentials', isTrue)
            .having((e) => e.message, 'message', contains('Unable to log in'))),
      );
    });

    test('a 200 failure message is shown, not "no token"', () async {
      await expectLater(
        loginWith({'status': 'failed', 'message': 'Invalid username or password'}),
        throwsA(isA<AuthException>().having((e) => e.message, 'message', 'Invalid username or password')),
      );
    });

    test('a blocked account cannot log in', () async {
      await expectLater(
        loginWith({'token': 'abc', 'user': {'user_type': 'DEALER', 'blocked': true}}),
        throwsA(isA<AuthException>()),
      );
    });
  });

  group('Core users', () {
    test('GET /core/list/users/ reads the documented example', () async {
      server.reply('GET', '/core/list/users/', 200, {
        'status': 'success',
        'data': [
          {
            'id': 10,
            'full_name': 'John Doe',
            'username': 'john_admin',
            'user_type': 'ADMIN',
            'show_my_profile': true,
            'day_total': 1500.0,
            'screenshot': false,
            'my_commission': 5.0,
            'today': 250.0,
            'blocked': false,
          },
        ],
      });
      final users = await UsersRepo.instance.fetch(UserRole.admin);
      final request = server.last('GET', '/core/list/users/');
      expect(request.headers['Authorization'], 'Token tok123');
      expect(users.single.id, '10');
      expect(users.single.username, 'john_admin');
      expect(users.single.status, UserStatus.active);
      expect(users.single.permissions, {
        UserPermission.myProfile,
        UserPermission.dayTotal,
        UserPermission.myCommission,
        UserPermission.today,
      });
    });

    test('PATCH /core/user/edit/<id>/ sends games ids and switches, no username or password', () async {
      server.reply('PATCH', '/core/user/edit/21/', 200, {
        'username': 'dealer_one',
        'games': [1, 2],
        'show_my_profile': true,
        'day_total': 1.0,
        'screenshot': false,
        'my_commission': 0.0,
        'today': 0.0,
        'blocked': false,
      });
      const user = ManagedUser(id: '21', username: 'dealer_one', role: UserRole.dealer);
      final updated = await UsersRepo.instance.update(
        user,
        const UserDraft(
          username: 'dealer_one',
          password: 'x',
          games: [Game.dr1, Game.kl],
          permissions: {UserPermission.myProfile, UserPermission.dayTotal},
        ),
      );
      expect(server.bodyOf(server.last('PATCH', '/core/user/edit/21/')), {
        'games': [1, 2],
        'show_my_profile': true,
        'day_total': 1,
        'screenshot': false,
        'my_commission': 0,
        'today': 0,
      });
      expect(updated.role, UserRole.dealer);
      expect(updated.games, [Game.dr1, Game.kl]);
    });

    test('block sends {"blocked": true}', () async {
      server.reply('PATCH', '/core/user/edit/21/', 200, {'username': 'dealer_one', 'blocked': true});
      const user = ManagedUser(id: '21', username: 'dealer_one', role: UserRole.dealer);
      final updated = await UsersRepo.instance.setStatus(user, UserStatus.blocked);
      expect(server.bodyOf(server.last('PATCH', '/core/user/edit/21/')), {'blocked': true});
      expect(updated.status, UserStatus.blocked);
    });

    test('a games error from edit is shown as is', () async {
      server.reply('PATCH', '/core/user/edit/21/', 400, {
        'games': ["You cannot assign games outside the parent user's assigned games."],
      });
      const user = ManagedUser(id: '21', username: 'd', role: UserRole.dealer);
      await expectLater(
        UsersRepo.instance.setStatus(user, UserStatus.active),
        throwsA(isA<AppException>().having((e) => e.message, 'message', contains('outside the parent'))),
      );
    });
  });

  group('Games', () {
    test('POST /game/create/booking/ body and documented 201 response', () async {
      server.reply('POST', '/game/create/booking/', 201, {
        'id': 120,
        'game_id': 1,
        'game_name': 'Morning Draw',
        'booking_date': '2026-12-22',
        'status': 'CONFIRMED',
        'total_count': 11,
        'total_c_amount': '110.00',
        'total_d_amount': '0.00',
        'total_line_total': '110.00',
        'items_created': 4,
      });
      final receipt = await BookingRepo.instance.submit(
        game: Game.dr1,
        customerName: 'Walk-in Customer',
        entries: const [
          BookingEntry(lsk: Lsk.superNo, number: '123', count: 5, dAmount: 50, cAmount: 45),
          BookingEntry(lsk: Lsk.ab, number: '12', count: 2, dAmount: 20, cAmount: 18),
        ],
      );
      expect(server.bodyOf(server.last('POST', '/game/create/booking/')), {
        'game_id': 1,
        'booking_date': DateFormat('yyyy-MM-dd').format(DateTime.now()),
        'customer_name': 'Walk-in Customer',
        'items': [
          {'bet_type': 'SUPER', 'entry_mode': 'BOOK', 'number': '123', 'unit_count': 5},
          {'bet_type': 'AB', 'entry_mode': 'BOOK', 'number': '12', 'unit_count': 2},
        ],
      });
      expect(receipt.billId, '120');
      expect(receipt.count, 11);
      expect(receipt.cAmount, 110);
      expect(receipt.dAmount, 0);
    });

    test('booking errors show the server detail', () async {
      server.reply('POST', '/game/create/booking/', 400, {'detail': 'Number 123 exceeds SUPER block limit (10).'});
      await expectLater(
        BookingRepo.instance.submit(
          game: Game.dr1,
          customerName: '',
          entries: const [BookingEntry(lsk: Lsk.superNo, number: '123', count: 50, dAmount: 0, cAmount: 0)],
        ),
        throwsA(isA<AppException>().having((e) => e.message, 'message', contains('exceeds SUPER block limit'))),
      );
    });

    test('POST /game/add-result/ uses result_Date and complementary_prices', () async {
      server.reply('POST', '/game/add-result/', 201, {'message': 'Result added', 'result_id': 15});
      await ResultsRepo.instance.save(DrawResult(
        game: Game.dr1,
        date: DateTime(2026, 12, 22),
        prizes: const {
          ResultTier.first: '456',
          ResultTier.second: '789',
          ResultTier.third: '112',
          ResultTier.fourth: '334',
          ResultTier.fifth: '556',
        },
        complimentary: const ['457', '458', ''],
      ));
      expect(server.bodyOf(server.last('POST', '/game/add-result/')), {
        'game_id': 1,
        'result_Date': '2026-12-22',
        'result_type': 'FIRST_PRICE',
        'first_price': '456',
        'second_price': '789',
        'third_price': '112',
        'fourth_price': '334',
        'fifth_price': '556',
        'complementary_prices': ['457', '458'],
      });
    });

    test('POST /game/set-monitor/ per category, GET /game/monitor/ example', () async {
      server
        ..reply('POST', '/game/set-monitor/', 200, {'message': 'Monitor threshold saved successfully.'})
        ..reply('GET', '/game/monitor/', 200, {
          'date': '2026-12-22',
          'monitored_count': 1,
          'data': [
            {
              'id': 510,
              'booking_id': 120,
              'user': 'subdealer_one',
              'number': '123',
              'category': 'SUPER',
              'count': 60,
              'threshold': 50,
            },
          ],
        });
      await MonitorRepo.instance.saveLimits(Game.kl, const MonitorLimits({Lsk.superNo: 50, Lsk.box: 30}));
      final posts = server.requests.where((r) => r.url.path.endsWith('/game/set-monitor/')).map(server.bodyOf);
      expect(posts, [
        {'game_id': 2, 'category': 'SUPER', 'min_count': 50},
        {'game_id': 2, 'category': 'BOX', 'min_count': 30},
      ]);

      final live = await MonitorRepo.instance.fetchLive(Game.kl);
      expect(server.last('GET', '/game/monitor/').url.queryParameters, {'game_id': '2'});
      expect(live.single.number, '123');
      expect(live.single.lsk, Lsk.superNo);
      expect(live.single.count, 60);
      expect(live.single.limit, 50);
    });

    test('monitor with no thresholds is an empty list', () async {
      server.reply('GET', '/game/monitor/', 200, {'detail': 'No monitor thresholds configured.'});
      expect(await MonitorRepo.instance.fetchLive(Game.dr1), isEmpty);
    });

    test('GET /game/lottery/price-view/ reads single, double and triple prices', () async {
      server.reply('GET', '/game/lottery/price-view/', 200, {
        'count': 1,
        'results': [
          {
            'id': 14,
            'user_id': 5,
            'username': 'agent_01',
            'game_id': 2,
            'game_name': 'KL',
            'price': {'single_price': '10.00', 'double_price': '20.00', 'triple_price': '30.00'},
          },
        ],
      });
      final price = await PricingApi.fetchPrice(Game.kl, userId: '5');
      expect(server.last('GET', '/game/lottery/price-view/').url.queryParameters, {'game_id': '2', 'user_id': '5'});
      expect([price?.single, price?.double, price?.triple], [10, 20, 30]);
    });

    test('POST /game/lottery/add-rate/ sends all three prices', () async {
      server.reply('POST', '/game/lottery/add-rate/', 200, {
        'status': 'success',
        'message': 'Lottery price Created successfully.',
        'data': {'id': 14, 'user_id': 5, 'game_id': 2},
      });
      await PricingApi.savePrice(Game.kl, userId: '5', price: const TicketPrice(single: 10, double: 20, triple: 30));
      expect(server.bodyOf(server.last('POST', '/game/lottery/add-rate/')), {
        'game_id': 2,
        'user_id': 5,
        'single_price': '10.00',
        'double_price': '20.00',
        'triple_price': '30.00',
      });
    });

    test('add-rate validation errors are shown', () async {
      server.reply('POST', '/game/lottery/add-rate/', 400, {
        'non_field_errors': ['Invalid user ID.'],
      });
      await expectLater(
        PricingApi.savePrice(Game.kl, userId: '999', price: const TicketPrice(single: 1, double: 1, triple: 1)),
        throwsA(isA<AppException>().having((e) => e.message, 'message', contains('Invalid user ID.'))),
      );
    });
  });

  group('Block numbers and booking number counts', () {
    const countRecord = {
      'id': 9,
      'user': 5,
      'user_username': 'agent_01',
      'game': 2,
      'game_name': 'KL',
      'super_count': 50,
      'box_count': 50,
      'ab_count': 200,
      'bc_count': 200,
      'ac_count': 200,
      'a_count': 5000,
      'b_count': 5000,
      'c_count': 5000,
      'created_at': '2026-12-30T10:15:00Z',
      'updated_at': '2026-12-30T10:15:00Z',
    };

    test('GET booking-number-counts/list/ for one user and game', () async {
      server.reply('GET', '/game/booking-number-counts/list/', 200, [countRecord]);
      final count = await LimitsApi.fetchBookingCount('5', Game.kl);
      expect(
        server.last('GET', '/game/booking-number-counts/list/').url.queryParameters,
        {'user_id': '5', 'game_id': '2'},
      );
      expect(count?.toServer(), {
        'super_count': 50,
        'box_count': 50,
        'ab_count': 200,
        'bc_count': 200,
        'ac_count': 200,
        'a_count': 5000,
        'b_count': 5000,
        'c_count': 5000,
      });
    });

    test('a global default (user null) is used when the user has none', () async {
      server.reply('GET', '/game/booking-number-counts/list/', 200, [
        {...countRecord, 'user': null, 'super_count': 10},
      ]);
      expect((await LimitsApi.fetchBookingCount('5', Game.kl))?.superCount, 10);
    });

    test('POST booking-number-counts/create/ body', () async {
      server.reply('POST', '/game/booking-number-counts/create/', 201, countRecord);
      await LimitsApi.saveBookingCount(
        '5',
        Game.kl,
        const BookingCount(superCount: 50, box: 50, ab: 200, bc: 200, ac: 200, a: 5000, b: 5000, c: 5000),
      );
      expect(server.bodyOf(server.last('POST', '/game/booking-number-counts/create/')), {
        'user': 5,
        'game': 2,
        'super_count': 50,
        'box_count': 50,
        'ab_count': 200,
        'bc_count': 200,
        'ac_count': 200,
        'a_count': 5000,
        'b_count': 5000,
        'c_count': 5000,
        'propagate_to_downline': false,
      });
    });

    test('the game maximum error is shown', () async {
      server.reply('POST', '/game/booking-number-counts/create/', 400, {
        'detail': '3-Digit total cannot exceed 125 for DR 1.',
      });
      await expectLater(
        LimitsApi.saveBookingCount('5', Game.dr1, const BookingCount(superCount: 100, box: 100)),
        throwsA(isA<AppException>().having((e) => e.message, 'message', contains('cannot exceed 125'))),
      );
    });

    test('POST block/booking-number/ body and GET blocked-numbers/', () async {
      server
        ..reply('POST', '/game/block/booking-number/', 201,
            {'id': 42, 'user': 5, 'game': 2, 'number': '123', 'super_limit': 0, 'box_limit': 0})
        ..reply('GET', '/game/blocked-numbers/', 200, [
          {'id': 42, 'game': 2, 'game_name': 'KL', 'number': '123', 'super_limit': 0, 'box_limit': 0, 'user': 5},
          {'id': 41, 'game': 1, 'game_name': 'DR 1', 'number': '999', 'super_limit': 2, 'box_limit': 1, 'user': 5},
        ]);
      await LimitsApi.blockNumber('5', Game.kl, const BlockedNumber(number: '123'));
      expect(server.bodyOf(server.last('POST', '/game/block/booking-number/')), {
        'user': 5,
        'game': 2,
        'number': '123',
        'super_limit': 0,
        'box_limit': 0,
      });
      final list = await LimitsApi.fetchBlockedNumbers('5', Game.kl);
      expect(list.map((b) => (b.number, b.superLimit, b.boxLimit)), [('123', 0, 0)]);
    });

    test('block errors are shown', () async {
      server.reply('POST', '/game/block/booking-number/', 400, {
        'non_field_errors': ['The game is not assigned to the provided user.'],
      });
      await expectLater(
        LimitsApi.blockNumber('5', Game.dr8, const BlockedNumber(number: '1')),
        throwsA(isA<AppException>().having((e) => e.message, 'message', contains('not assigned'))),
      );
    });
  });

  group('Manage Admin screens (UserLimitsCubit, end to end)', () {
    void serveAdmin({List<Object> blocked = const []}) {
      server
        ..reply('GET', '/core/list/users/', 200, {
          'status': 'success',
          'data': [
            {'id': 5, 'username': 'agent_01', 'user_type': 'ADMIN', 'blocked': false},
          ],
        })
        ..reply('GET', '/game/lottery/price-view/', 200, {
          'count': 1,
          'results': [
            {
              'user_id': 5,
              'username': 'agent_01',
              'game_id': 1,
              'price': {'single_price': '12.00', 'double_price': '10.00', 'triple_price': '10.00'},
            },
          ],
        })
        ..reply('GET', '/game/booking-number-counts/list/', 200, [
          {'user': 5, 'game': 1, 'super_count': 40, 'box_count': 40, 'ab_count': 100},
        ])
        ..reply('GET', '/game/blocked-numbers/', 200, blocked)
        ..reply('POST', '/game/lottery/add-rate/', 200, {'status': 'success'})
        ..reply('POST', '/game/booking-number-counts/create/', 200, {'id': 9})
        ..reply('POST', '/game/block/booking-number/', 201, {'id': 43});
    }

    Future<UserLimitsCubit> openManageAdmin() async {
      final cubit = UserLimitsCubit(childRole: UserRole.admin, preferredGame: Game.dr1);
      await cubit.init();
      return cubit;
    }

    test('opening loads the admin, price, counts and blocked numbers', () async {
      serveAdmin(blocked: [
        {'id': 42, 'game': 1, 'number': '777', 'super_limit': 3, 'box_limit': 1, 'user': 5},
      ]);
      final cubit = await openManageAdmin();
      final limits = cubit.state.limits!;
      expect(cubit.state.error, isNull);
      expect(cubit.state.user?.username, 'agent_01');
      expect([limits.ticketPrice.single, limits.ticketPrice.double, limits.ticketPrice.triple], [12, 10, 10]);
      expect(limits.bookingCount.superCount, 40);
      expect(limits.bookingCount.ab, 100);
      expect(limits.blockedNumbers.single.number, '777');
      await cubit.close();
    });

    test('Set Ticket Price calls add-rate only', () async {
      serveAdmin();
      final cubit = await openManageAdmin();
      server.requests.clear();
      final error = await cubit.saveTicketPrice(const TicketPrice(single: 15, double: 11, triple: 9));
      expect(error, isNull);
      expect(server.requests.map((r) => r.url.path), ['/api/v1/game/lottery/add-rate/']);
      expect(server.bodyOf(server.requests.single)['single_price'], '15.00');
      await cubit.close();
    });

    test('Booking Number Count calls booking-number-counts/create only', () async {
      serveAdmin();
      final cubit = await openManageAdmin();
      server.requests.clear();
      final error = await cubit.saveBookingCount(const BookingCount(superCount: 60, box: 60, a: 100));
      expect(error, isNull);
      expect(server.requests.map((r) => r.url.path), ['/api/v1/game/booking-number-counts/create/']);
      expect(server.bodyOf(server.requests.single)['super_count'], 60);
      expect(cubit.state.limits?.bookingCount.superCount, 60);
      await cubit.close();
    });

    test('Block Numbers posts only the new number', () async {
      serveAdmin(blocked: [
        {'id': 42, 'game': 1, 'number': '777', 'super_limit': 3, 'box_limit': 1, 'user': 5},
      ]);
      final cubit = await openManageAdmin();
      server.requests.clear();
      final error = await cubit.saveBlockedNumbers(const [
        BlockedNumber(number: '777', superLimit: 3, boxLimit: 1),
        BlockedNumber(number: '123', superLimit: 5, boxLimit: 2),
      ]);
      expect(error, isNull);
      expect(server.requests.map((r) => r.url.path), ['/api/v1/game/block/booking-number/']);
      expect(server.bodyOf(server.requests.single), {
        'user': 5,
        'game': 1,
        'number': '123',
        'super_limit': 5,
        'box_limit': 2,
      });
      await cubit.close();
    });

    test('removing a blocked number says it is not available yet', () async {
      serveAdmin(blocked: [
        {'id': 42, 'game': 1, 'number': '777', 'super_limit': 3, 'box_limit': 1, 'user': 5},
      ]);
      final cubit = await openManageAdmin();
      final error = await cubit.saveBlockedNumbers(const []);
      expect(error, contains('not available yet'));
      await cubit.close();
    });

    test('a server error on save reaches the screen', () async {
      serveAdmin();
      server.reply('POST', '/game/booking-number-counts/create/', 400, {
        'detail': '3-Digit total cannot exceed 125 for DR 1.',
      });
      final cubit = await openManageAdmin();
      final error = await cubit.saveBookingCount(const BookingCount(superCount: 100, box: 100));
      expect(error, contains('cannot exceed 125'));
      await cubit.close();
    });
  });

  group('Commission', () {
    test('POST /commision/set/commission/ sends the 9 Set DC rows', () async {
      server.reply('POST', '/commision/set/commission/', 200, {
        'message': 'Commission rates saved successfully.',
        'user_id': 5,
        'username': 'admin',
        'game_id': 4,
        'rates': [
          {'id': 1, 'result_type': 'FIRST_PRICE', 'category': 'SUPER', 'dc_value': '400.00'},
        ],
      });
      await PricingApi.saveDc(Game.dr8, userId: '5', dc: GameDc.defaults);
      final body = server.bodyOf(server.last('POST', '/commision/set/commission/'));
      expect(body['user_id'], 5);
      expect(body['game_id'], 4);
      expect(body['rates'], [
        {'result_type': 'FIRST_PRICE', 'category': 'SUPER', 'dc_value': '400.00'},
        {'result_type': 'FIRST_PRICE', 'category': 'BOX_STRAIGHT', 'dc_value': '300.00'},
        {'result_type': 'FIRST_PRICE', 'category': 'BOX_OPPOSIT', 'dc_value': '30.00'},
        {'result_type': 'FIRST_PRICE', 'category': 'TWO_DIGIT_NO', 'dc_value': '30.00'},
        {'result_type': 'SECOND_PRICE', 'category': 'SUPER', 'dc_value': '50.00'},
        {'result_type': 'THIRD_PRICE', 'category': 'SUPER', 'dc_value': '20.00'},
        {'result_type': 'FOURTH_PRICE', 'category': 'SUPER', 'dc_value': '20.00'},
        {'result_type': 'FIFTH_PRICE', 'category': 'SUPER', 'dc_value': '20.00'},
        {'result_type': 'COMPLIMENTARY', 'category': 'SUPER', 'dc_value': '10.00'},
      ]);
    });

    test('a nested DC limit error is readable', () async {
      server.reply('POST', '/commision/set/commission/', 400, {
        'detail': {
          'dc_value': ['DC cannot exceed parent (admin_one) rate of 4.00.'],
        },
      });
      await expectLater(
        PricingApi.saveDc(Game.dr1, userId: '5', dc: GameDc.defaults),
        throwsA(isA<AppException>().having((e) => e.message, 'message', contains('DC cannot exceed parent'))),
      );
    });
  });

  group('Reports', () {
    final day = DateTime(2026, 12, 22);
    ReportFilter filter({bool fullView = false}) =>
        ReportFilter(from: day, to: day, game: Game.dr1, fullView: fullView);

    test('Today: GET /game/today-sales/?game_id=', () async {
      server.reply('GET', '/game/today-sales/', 200, {
        'date': '2026-12-22',
        'total_items': 2,
        'data': [
          {'sl_no': 1, 'number': '123', 'lsr': 'SUPER', 'count': 5},
          {'sl_no': 2, 'number': '100', 'lsr': 'BOX', 'count': 2},
        ],
      });
      final result = await ReportsRepo.instance.fetch(ReportType.today, filter(), UserRole.dealer);
      expect(server.last('GET', '/game/today-sales/').url.queryParameters, {'game_id': '1'});
      expect(result.tables.single.rows.map((r) => r.cells), [
        [1, 'SUPER', '123', 5],
        [2, 'BOX', '100', 2],
      ]);
    });

    test('Today: the "today is False" message is shown', () async {
      server.reply('GET', '/game/today-sales/', 400, {
        'status': 'failed',
        'detail': "your today is False, so you can't see your today list.",
      });
      await expectLater(
        ReportsRepo.instance.fetch(ReportType.today, filter(), UserRole.dealer),
        throwsA(isA<AppException>().having((e) => e.message, 'message', contains('your today is False'))),
      );
    });

    test('Last Sale: GET /sales/latest-booking/<game_id>/', () async {
      server.reply('GET', '/sales/latest-booking/1/', 200, {
        'message': 'Latest booking fetched successfully.',
        'data': {
          'id': 105,
          'bill_number': 'BILL-2026-00105',
          'game': 1,
          'sub_dealer': 34,
          'customer_name': 'Rahul',
          'status': 'CONFIRMED',
          'total_count': 10,
          'total_c_amount': '100.00',
          'total_dc_amount': '90.00',
          'created_at': '2026-12-22',
        },
      });
      final result = await ReportsRepo.instance.fetch(ReportType.lastSale, filter(), UserRole.dealer);
      expect(result.tables.single.rows.single.cells, ['BILL-2026-00105', 'Rahul', 10, 90.0, 100.0]);
    });

    test('Last Sale with no booking today is empty', () async {
      server.reply('GET', '/sales/latest-booking/1/', 200, {'message': 'No bookings found for this game.', 'data': null});
      final result = await ReportsRepo.instance.fetch(ReportType.lastSale, filter(), UserRole.dealer);
      expect(result.tables.single.rows, isEmpty);
    });

    test('Sales: GET /sales/sales-report/ booking rows', () async {
      server.reply('GET', '/sales/sales-report/', 200, {
        'full_view': false,
        'results': [
          {
            'booking_id': 105,
            'bill_number': 'BILL-2026-00105',
            'date': '2026-12-22',
            'user': 'subdealer_one',
            'role': 'SUB_DEALER',
            'game_id': 1,
            'game_name': 'Morning Draw',
            'total_count': 10,
            'total_c_amount': '100.00',
            'total_dc_amount': '90.00',
          },
        ],
        'totals': {'total_count': 10, 'total_c_amount': '100.00', 'total_dc_amount': '90.00'},
      });
      final result = await ReportsRepo.instance.fetch(ReportType.sales, filter(), UserRole.dealer);
      expect(server.last('GET', '/sales/sales-report/').url.queryParameters, {
        'from_date': '2026-12-22',
        'to_date': '2026-12-22',
        'game_id': '1',
        'full_view': 'false',
      });
      expect(result.tables.single.rows.single.cells, ['22/12', 'BILL-2026-00105', 'subdealer_one', 10, 90.0, 100.0]);
    });

    test('Sales: full_view=true item rows', () async {
      server.reply('GET', '/sales/sales-report/', 200, {
        'full_view': true,
        'results': [
          {
            'id': 512,
            'booking_id': 105,
            'bill_number': 'BILL-2026-00105',
            'date': '2026-12-22',
            'user': 'subdealer_one',
            'role': 'SUB_DEALER',
            'game_id': 1,
            'game_name': 'Morning Draw',
            'number': '42',
            'count': 5,
            'c_amount': '50.00',
            'dc_amount': '45.00',
          },
        ],
      });
      final result = await ReportsRepo.instance.fetch(ReportType.sales, filter(fullView: true), UserRole.dealer);
      expect(server.last('GET', '/sales/sales-report/').url.queryParameters['full_view'], 'true');
      expect(result.tables.single.rows.single.cells, ['22/12', 'BILL-2026-00105', 'subdealer_one', '42', 5, 45.0, 50.0]);
    });

    test('Winning: GET /game/winning-report/', () async {
      server.reply('GET', '/game/winning-report/', 200, {
        'results': [
          {
            'date': '2026-12-22',
            'game': 'Morning Draw',
            'number': '456',
            'lsr': 'SUPER',
            'count': 2,
            'dealer': 'subdealer_one',
            'bill_id': 120,
            'price': '5000.00',
            'prize_type': 'FIRST_PRICE',
            'dc': '200.00',
            'amount': '5200.00',
          },
        ],
        'summary': {'count': 2, 'dc': '200.00', 'price': '5000.00', 'total': '5200.00'},
      });
      final result = await ReportsRepo.instance.fetch(ReportType.winning, filter(), UserRole.dealer);
      expect(server.last('GET', '/game/winning-report/').url.queryParameters, {
        'from_date': '2026-12-22',
        'to_date': '2026-12-22',
        'game_id': '1',
        'lsr': 'all',
      });
      expect(result.tables.single.rows.single.cells, ['120', '456', 'SUPER', '1', 2, 5200.0]);
    });
  });

  group('Number Booking screen (BookingCubit)', () {
    test('without a ticket price, adding a number shows why', () async {
      server.reply('GET', '/game/lottery/price-view/', 200, {'count': 0, 'results': []});
      final cubit = BookingCubit(game: Game.dr1);
      await cubit.loadRates();
      final error = cubit.add(lsks: const [Lsk.superNo], start: '232', count: 3423);
      expect(error, contains('No ticket price is set for DR 1'));
      expect(cubit.state.entries, isEmpty);
      await cubit.close();
    });

    test('with a price, SUPER adds a row and C.AMOUNT is count × price', () async {
      server
        ..reply('GET', '/game/lottery/price-view/', 200, {
          'count': 1,
          'results': [
            {
              'user_id': 3,
              'username': 'sub_dealer',
              'game_id': 1,
              'price': {'single_price': '12.00', 'double_price': '10.00', 'triple_price': '11.00'},
            },
          ],
        })
        ..reply('POST', '/game/create/booking/', 201, {
          'id': 3,
          'total_count': 43232,
          'total_c_amount': '475552.00',
          'total_d_amount': '0.00',
          'booking_date': '2026-12-30',
        });
      server.reply('POST', '/core/login/', 200, {'token': 'Token k', 'user_id': 3, 'username': 'sub_dealer', 'user_type': 'SUB_DEALER'});
      await AuthRepo.instance.login(username: 'sub_dealer', password: 'x');

      final cubit = BookingCubit(game: Game.dr1)..setDigits(3);
      await cubit.loadRates();
      expect(cubit.add(lsks: const [Lsk.superNo], start: '122', count: 43232), isNull);
      expect(cubit.state.entries.single.cAmount, 475552);
      expect(cubit.state.entries.single.dAmount, 0);

      final result = await cubit.submit('thomas');
      expect(result, isA<SubmitSaved>());
      final receipt = (result! as SubmitSaved).receipt;
      expect(receipt.cAmount, 475552);
      await cubit.close();
    });
  });

  test('Today, Last Sale and Sales take no member filter', () {
    for (final role in UserRole.values) {
      expect(ReportType.today.fieldsFor(role), isNot(contains(ReportField.member)));
      expect(ReportType.lastSale.fieldsFor(role), isEmpty);
      expect(ReportType.sales.fieldsFor(role), isNot(contains(ReportField.member)));
    }
  });

  test('401 on a call ends the session', () async {
    var expired = false;
    ApiClient.instance.configure(token: () => 'old', onUnauthorized: () => expired = true);
    server.reply('GET', '/core/list/users/', 401, {'detail': 'Invalid token.'});
    await expectLater(UsersRepo.instance.fetch(UserRole.admin), throwsA(isA<AppException>()));
    expect(expired, isTrue);
  });
}
