import 'package:management_app/import_bindings.dart';

/// Turns Android's FLAG_SECURE on and off (see MainActivity.kt). While it is
/// on, screenshots, screen recording and the Recent apps preview show a
/// blank screen. Debug builds always allow screenshots.
abstract final class SecureScreen {
  static const _channel = MethodChannel('management_app/secure_screen');

  static Future<void> protect() => _set(secure: true);

  static Future<void> allow() => _set(secure: false);

  static Future<void> _set({required bool secure}) async {
    if (defaultTargetPlatform != TargetPlatform.android) return;
    try {
      await _channel.invokeMethod<void>('setSecure', {'on': secure && !kDebugMode});
    } on PlatformException catch (e, s) {
      AppLogger.error(e, s, 'SecureScreen');
    }
  }
}
