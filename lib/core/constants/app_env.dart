enum AppFlavor { development, staging, production }

/// Build settings. [flavor] comes from the entry point (main_*.dart), the
/// rest from `--dart-define-from-file=assets/env/<flavor>.json`.
abstract final class AppEnv {
  static AppFlavor _flavor = AppFlavor.development;

  static AppFlavor get flavor => _flavor;

  static bool get isProduction => _flavor == AppFlavor.production;

  /// API root, e.g. https://api.example.com/api/v1
  static const String baseUrl = String.fromEnvironment('baseUrl');

  /// Lets staging and production use a plain HTTP [baseUrl]. Only for a
  /// server that has no certificate yet; remove it once the API has HTTPS.
  static const bool allowHttp = bool.fromEnvironment('allowHttp');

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
