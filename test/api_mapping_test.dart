import 'package:flutter_test/flutter_test.dart';
import 'package:management_app/import_bindings.dart';

void main() {
  group('Game.fromApi', () {
    test('reads ids, id objects and codes', () {
      expect(Game.fromApi(1), Game.dr1);
      expect(Game.fromApi('4'), Game.dr8);
      expect(Game.fromApi({'id': 2, 'name': 'KL'}), Game.kl);
      expect(Game.fromApi('DR6'), Game.dr6);
      expect(Game.fromApi(99), isNull);
    });
  });

  group('JsonRead', () {
    test('tolerates numbers sent as strings', () {
      final json = <String, dynamic>{'count': '5', 'amount': '12.50', 'today': 1, 'blocked': false};
      expect(json.integer('count'), 5);
      expect(json.decimal('amount'), 12.5);
      expect(json.flag('today'), isTrue);
      expect(json.flag('blocked'), isFalse);
      expect(json.integer('missing'), 0);
    });
  });

  test('permissions map to server user fields', () {
    final json = UserPermission.toUserJson({UserPermission.today, UserPermission.screenshot});
    expect(json['today'], 1);
    expect(json['screenshot'], isTrue);
    expect(json['day_total'], 0);
    expect(json['show_my_profile'], isFalse);
    expect(UserPermission.fromUserJson({'today': 1, 'my_commission': 0}), {UserPermission.today});
  });

  test('DC rows map to commission result type and category', () {
    final rates = GameDc.defaults.toApiRates();
    expect(rates, hasLength(DcRate.values.length));
    expect(rates.first, {'result_type': 'FIRST_PRICE', 'category': 'SUPER', 'dc_value': '400.00'});
    expect(rates[1]['category'], 'BOX_STRAIGHT');
    expect(rates.last, {'result_type': 'COMPLIMENTARY', 'category': 'SUPER', 'dc_value': '10.00'});
  });
}
