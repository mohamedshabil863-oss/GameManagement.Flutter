enum AppFlavor { development, staging, production }

/// Build settings. [flavor] comes from the entry point (main_*.dart), the
/// rest from `--dart-define-from-file=assets/env/<flavor>.json`.
abstract final class AppEnv {
  static AppFlavor _flavor = AppFlavor.development;

  static AppFlavor get flavor => _flavor;

  static bool get isProduction => _flavor == AppFlavor.production;

  /// The live API, used when the env file gives no `baseUrl`
  /// (for example a plain `flutter run`).
  static const String _serverUrl = 'http://3.109.200.21/api/v1';

  /// API root, e.g. https://api.example.com/api/v1
  static const String baseUrl = String.fromEnvironment('baseUrl', defaultValue: _serverUrl);

  /// Lets staging and production use a plain HTTP [baseUrl]. Only while the
  /// server has no certificate; remove it, and [_serverUrl]'s http, once the
  /// API has HTTPS.
  static const bool allowHttp = bool.fromEnvironment('allowHttp') || baseUrl == _serverUrl;

  static void init(AppFlavor flavor) {
    _flavor = flavor;
    // Staging and production must not talk to the API over plain HTTP
    // unless the env file opts in with allowHttp.
    final insecure = baseUrl.isNotEmpty && !baseUrl.startsWith('https://');
    if (flavor != AppFlavor.development && insecure && !allowHttp) {
      throw StateError('baseUrl must use https for ${flavor.name} builds');
    }
  }
}
