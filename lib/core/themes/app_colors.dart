import 'package:management_app/import_bindings.dart';

/// Colour tokens. Brand colours follow the selected game (see [AppPalette]);
/// screens never hard-code a game colour.
@immutable
abstract final class AppColors {
  const AppColors._();

  // Brand

  // These follow the selected game (AppPalette). They are getters, not const:
  // don't use them inside `const` widgets or as default parameter values.

  /// Primary: buttons, links, active states, "Role: Master" text.
  static Color get primary => AppPalette.current.primary;

  /// Lighter primary: gradients, avatar, focus.
  static Color get primaryLight => AppPalette.current.primaryLight;

  /// Very light primary: back button bg, secondary button bg, chips.
  static Color get primaryTint => AppPalette.current.primaryTint;

  // Surfaces

  /// App background (light shade of the selected game).
  static Color get background => AppPalette.current.background;

  /// Cards, sheets, dialogs.
  static const Color white = Color(0xFFFFFFFF);

  /// Input field fill.
  static const Color inputFill = Color(0xFFF1F5F9);

  /// Table header row and total row.
  static Color get tableHeader => AppPalette.current.tableHeader;

  // Borders

  /// Card border (light shade of the selected game).
  static Color get border => AppPalette.current.border;

  /// Neutral border: outline buttons (Logout), dividers.
  static const Color borderNeutral = Color(0xFFE2E8F0);

  /// GAMES button border.
  static Color get borderStrong => AppPalette.current.borderStrong;

  // Text

  /// Headings (MASTER, DR 8, screen titles).
  static const Color textPrimary = Color(0xFF0F172A);

  /// Tile labels and table values.
  static const Color textBody = Color(0xFF1E293B);

  /// Captions, "Role:", hints, table headers.
  static const Color textSecondary = Color(0xFF64748B);

  /// Outline button text (Logout).
  static const Color textMuted = Color(0xFF475569);

  /// Text on gradient / coloured backgrounds.
  static const Color textInverse = Color(0xFFFFFFFF);

  // Semantic

  /// Positive balance, success toast ("Saved").
  static const Color success = Color(0xFF059669);

  /// Negative balance, errors, Block / Delete.
  static const Color danger = Color(0xFFDC2626);

  /// Warnings ("Near Limit").
  static const Color warning = Color(0xFFD97706);

  /// Disabled button.
  static const Color disabledButton = Color(0xFFCBD5E1);

  static const Color transparent = Color(0x00000000);

  // Shadow (cards: 0 4 16 -2 primary 5%, 0 2 6 -1 black 3%)

  static const Color shadowPrimary = Color(0x0D2563EB);
  static const Color shadowBlack = Color(0x08000000);

  // Game colors  (light → dark gradient)

  /// DR 1 - orange
  static const Color dr1Light = Color(0xFFF97316);
  static const Color dr1Dark = Color(0xFFC2410C);

  /// KL - emerald green
  static const Color klLight = Color(0xFF10B981);
  static const Color klDark = Color(0xFF047857);

  /// DR 6 - magenta / purple
  static const Color dr6Light = Color(0xFFD946EF);
  static const Color dr6Dark = Color(0xFF9333EA);

  /// DR 8 - royal blue
  static const Color dr8Light = Color(0xFF2563EB);
  static const Color dr8Dark = Color(0xFF1E40AF);

  // Prize row tints (Result and DC tables)

  static const Color prize1 = Color(0xFFFEE2E2); // First   - red
  static const Color prize2 = Color(0xFFDBEAFE); // Second  - blue
  static const Color prize3 = Color(0xFFFEF3C7); // Third   - yellow
  static const Color prize4 = Color(0xFFD1FAE5); // Fourth  - green
  static const Color prize5 = Color(0xFFEDE9FE); // Fifth   - purple

  /// Row and column lines in bordered tables (reports).
  static const Color tableGrid = Color(0xFFCBD5E1);
}
