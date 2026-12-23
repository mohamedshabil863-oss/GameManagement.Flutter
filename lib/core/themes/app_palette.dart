import 'package:management_app/import_bindings.dart';

/// Brand colours of the whole app, in shades of the selected game.
///
/// AppColors.primary / background / border … read [AppPalette.current].
/// App (app_view.dart) sets it when the game changes and rebuilds the app.
/// Before a game is chosen (Login, first Choose Game) the original blue is used.
@immutable
class AppPalette {
  const AppPalette({
    required this.primary,
    required this.primaryLight,
    required this.primaryTint,
    required this.background,
    required this.tableHeader,
    required this.border,
    required this.borderStrong,
  });

  /// Shades of one game: its dark colour for buttons / text, and light
  /// mixes of its light colour with white for surfaces and borders.
   factory AppPalette.fromGame(Game game) {
    Color shade(double amount) => Color.lerp(AppColors.white, game.light, amount)!;
    return AppPalette(
      primary: game.dark,
      primaryLight: game.light,
      primaryTint: shade(0.08),   // was 0.10
      background: shade(0.03),    // was 0.06  → screen background
      tableHeader: shade(0.06),   // was 0.09
      border: shade(0.16),        // was 0.20
      borderStrong: shade(0.26),  // was 0.32
    );
  }

  /// Original blue design (no game selected).
  static const blue = AppPalette(
    primary: Color(0xFF1D4ED8),
    primaryLight: Color(0xFF2563EB),
    primaryTint: Color(0xFFEFF6FF),
    background: Color(0xFFF6F9FD),
    tableHeader: Color(0xFFF1F5FB),
    border: Color(0xFFDBEAFE),
    borderStrong: Color(0xFFBFDBFE),
  );

  /// Palette in use right now.
  static AppPalette current = blue;

  /// Switches the whole app to [game]'s colours (null = original blue).
  static void apply(Game? game) {
    current = game == null ? blue : AppPalette.fromGame(game);
    AppThemes.setSystemUIOverlay();
  }

  /// Buttons, links, active states, icons.
  final Color primary;

  /// Gradients, focus.
  final Color primaryLight;

  /// Icon tiles, chips, secondary buttons.
  final Color primaryTint;

  /// Screen background.
  final Color background;

  /// Table header and total rows.
  final Color tableHeader;

  /// Card borders.
  final Color border;

  /// Stronger borders (GAMES button).
  final Color borderStrong;
}