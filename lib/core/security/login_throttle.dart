import 'package:management_app/import_bindings.dart';

/// Slows down password guessing from this device. After [freeAttempts]
/// failed logins each further attempt is locked for longer (30 s, 1 min,
/// 2 min … up to 5 min). The server keeps its own limit; this only stops
/// rapid retries from the app.
class LoginThrottle {
  LoginThrottle({this.freeAttempts = 5, DateTime Function()? clock}) : _now = clock ?? DateTime.now;

  final int freeAttempts;
  final DateTime Function() _now;

  static const _maxLock = Duration(minutes: 5);

  int _failures = 0;
  DateTime? _lockedUntil;

  Duration get remaining {
    final until = _lockedUntil;
    if (until == null) return Duration.zero;
    final left = until.difference(_now());
    return left.isNegative ? Duration.zero : left;
  }

  bool get isLocked => remaining > Duration.zero;

  void recordFailure() {
    _failures++;
    if (_failures < freeAttempts) return;
    final lock = Duration(seconds: 30 << min(_failures - freeAttempts, 4));
    _lockedUntil = _now().add(lock > _maxLock ? _maxLock : lock);
  }

  void reset() {
    _failures = 0;
    _lockedUntil = null;
  }
}
