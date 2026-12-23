enum AppFlavor { development, staging, production }

/// Build settings. [flavor] comes from the entry point (main_*.dart), the
/// rest from `--dart-define-from-file=assets/env/<flavor>.json`.
abstract final class AppEnv {
  static AppFlavor _flavor = AppFlavor.development;

  static AppFlavor get flavor => _flavor;

  static bool get isProduction => _flavor == AppFlavor.production;

  /// API root, e.g. https://api.example.com/api/v1
  static const String baseUrl = String.fromEnvironment('baseUrl');

  static void init(AppFlavor flavor) {
    _flavor = flavor;
    // Staging and production must never talk to the API over plain HTTP.
    if (flavor != AppFlavor.development && baseUrl.isNotEmpty && !baseUrl.startsWith('https://')) {
      throw StateError('baseUrl must use https for ${flavor.name} builds');
    }
  }
}
