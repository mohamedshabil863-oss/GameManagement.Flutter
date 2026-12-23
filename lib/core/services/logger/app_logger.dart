import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';

/// Debug-only logging. Release builds print nothing, so tokens, user data
/// and stack traces never reach logcat.
abstract final class AppLogger {
  static void debug(String message) {
    if (kReleaseMode) return;
    developer.log(message, name: 'app');
  }

  static void error(Object error, [StackTrace? stackTrace, String reason = 'error']) {
    if (kReleaseMode) return;
    developer.log(reason, name: 'app', error: error, stackTrace: stackTrace, level: 1000);
  }
}
