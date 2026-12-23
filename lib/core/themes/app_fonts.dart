/// App font family.
/// Satoshi: Light 300, Regular 400, Medium 500, Bold 700, Black 900.
/// Files: assets/fonts/, registered in pubspec.yaml.
abstract final class AppFonts {
  AppFonts._();

  /// Must match `family:` in pubspec.yaml.
  static const String satoshi = 'Satoshi';

  /// Default font for the whole app.
  static const String primary = satoshi;
}