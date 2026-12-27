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

    test('GET/POST /game/lottery/price-view/', () async {
      server
        ..reply('GET', '/game/lottery/price-view/', 200, {
          'count': 1,
          'results': [
            {'id': 7, 'user_id': 21, 'username': 'dealer_one', 'game_id': 1, 'game_name': 'Morning Draw', 'price': '10.00'},
          ],
        })
        ..reply('POST', '/game/lottery/price-view/', 200, {'message': 'Lottery price updated and cascaded.'});
      final price = await PricingApi.fetchPrice(Game.dr1, userId: '21');
      expect(server.last('GET', '/game/lottery/price-view/').url.queryParameters, {'game_id': '1', 'user_id': '21'});
      expect(price?.triple, 10);

      await PricingApi.savePrice(Game.dr1, userId: '21', price: const TicketPrice(single: 12, double: 10, triple: 10));
      expect(server.bodyOf(server.last('POST', '/game/lottery/price-view/')), {'game_id': 1, 'user_id': 21, 'price': 10});
    });
  });

  group('Commission', () {
    test('POST /commision/set/commission/ sends the 9 Set DC rows', () async {
      server.reply('POST', '/commision/set/commission/', 200, {'message': 'Commission rates saved successfully.'});
      await PricingApi.saveDc(Game.dr8, userId: '5', dc: GameDc.defaults);
      final body = server.bodyOf(server.last('POST', '/commision/set/commission/'));
      expect(body['user_id'], 5);
      expect(body['game_id'], 4);
      expect(body['rates'], [
        {'result_type': 'FIRST_PRICE', 'category': 'SUPER', 'dc_value': 400},
        {'result_type': 'FIRST_PRICE', 'category': 'BOX_STRAIGHT', 'dc_value': 300},
        {'result_type': 'FIRST_PRICE', 'category': 'BOX_OPPOSIT', 'dc_value': 30},
        {'result_type': 'FIRST_PRICE', 'category': 'TWO_DIGIT_NO', 'dc_value': 30},
        {'result_type': 'SECOND_PRICE', 'category': 'SUPER', 'dc_value': 50},
        {'result_type': 'THIRD_PRICE', 'category': 'SUPER', 'dc_value': 20},
        {'result_type': 'FOURTH_PRICE', 'category': 'SUPER', 'dc_value': 20},
        {'result_type': 'FIFTH_PRICE', 'category': 'SUPER', 'dc_value': 20},
        {'result_type': 'COMPLIMENTARY', 'category': 'SUPER', 'dc_value': 10},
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

  test('401 on a call ends the session', () async {
    var expired = false;
    ApiClient.instance.configure(token: () => 'old', onUnauthorized: () => expired = true);
    server.reply('GET', '/core/list/users/', 401, {'detail': 'Invalid token.'});
    await expectLater(UsersRepo.instance.fetch(UserRole.admin), throwsA(isA<AppException>()));
    expect(expired, isTrue);
  });
}
