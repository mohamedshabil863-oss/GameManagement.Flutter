import 'package:flutter_test/flutter_test.dart';
import 'package:management_app/import_bindings.dart';

void main() {
  group('LoginThrottle', () {
    late DateTime now;
    late LoginThrottle throttle;

    setUp(() {
      now = DateTime(2026, 1, 1, 10);
      throttle = LoginThrottle(clock: () => now);
    });

    test('allows the first five failures without a lock', () {
      for (var i = 0; i < 4; i++) {
        throttle.recordFailure();
      }
      expect(throttle.isLocked, isFalse);
    });

    test('locks for 30 seconds after the fifth failure', () {
      for (var i = 0; i < 5; i++) {
        throttle.recordFailure();
      }
      expect(throttle.remaining, const Duration(seconds: 30));

      now = now.add(const Duration(seconds: 31));
      expect(throttle.isLocked, isFalse);
    });

    test('never locks for more than five minutes', () {
      for (var i = 0; i < 20; i++) {
        throttle.recordFailure();
      }
      expect(throttle.remaining, const Duration(minutes: 5));
    });

    test('reset clears the lock', () {
      for (var i = 0; i < 5; i++) {
        throttle.recordFailure();
      }
      throttle.reset();
      expect(throttle.isLocked, isFalse);
    });
  });
}
