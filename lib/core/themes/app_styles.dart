import 'package:management_app/import_bindings.dart';

abstract final class AppStyles {
  // Text sizes

  static const TextStyle text10Px = TextStyle(
    fontSize: 10,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// Table headers, captions, "Role:", subtitles
  static const TextStyle text11Px = TextStyle(
    fontSize: 11,
    leadingDistribution: TextLeadingDistribution.even,
  );

  static const TextStyle text12Px = TextStyle(
    fontSize: 12,
    leadingDistribution: TextLeadingDistribution.even,
  );

  static const TextStyle text13Px = TextStyle(
    fontSize: 13,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// Tile labels, body, table values
  static const TextStyle text14Px = TextStyle(
    fontSize: 14,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// Card titles, Choose Game, Draw Session
  static const TextStyle text16Px = TextStyle(
    fontSize: 16,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// Top bar game name, screen titles
  static const TextStyle text18Px = TextStyle(
    fontSize: 18,
    leadingDistribution: TextLeadingDistribution.even,
  );

  static const TextStyle text20Px = TextStyle(
    fontSize: 20,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// Game card names (Choose Game)
  static const TextStyle text22Px = TextStyle(
    fontSize: 22,
    leadingDistribution: TextLeadingDistribution.even,
  );

  static const TextStyle text24Px = TextStyle(
    fontSize: 24,
    leadingDistribution: TextLeadingDistribution.even,
  );

  static const TextStyle text26Px = TextStyle(
    fontSize: 26,
    leadingDistribution: TextLeadingDistribution.even,
  );

  static const TextStyle text28Px = TextStyle(
    fontSize: 28,
    leadingDistribution: TextLeadingDistribution.even,
  );

  static const TextStyle text30Px = TextStyle(
    fontSize: 30,
    leadingDistribution: TextLeadingDistribution.even,
  );

  static const TextStyle text32Px = TextStyle(
    fontSize: 32,
    leadingDistribution: TextLeadingDistribution.even,
  );

  static const TextStyle text34Px = TextStyle(
    fontSize: 34,
    leadingDistribution: TextLeadingDistribution.even,
  );

  static const TextStyle text36Px = TextStyle(
    fontSize: 36,
    leadingDistribution: TextLeadingDistribution.even,
  );

  // Helpers

  /// Design line-height (px) → Flutter `height` multiplier.
  /// e.g. calculateHeight(17.5, 14) → 1.25
  static double calculateHeight(double height, double fontSize) {
    return height / fontSize;
  }

  /// em → px (16px base).
  static double calculateSpacing(double em) {
    return 16 * em;
  }

  // Spacing

  static const double spacing2 = 2;
  static const double spacing4 = 4;
  static const double spacing6 = 6;
  static const double spacing8 = 8;
  static const double spacing10 = 10;
  static const double spacing12 = 12;

  /// Gap between dashboard sections (cards).
  static const double spacing14 = 14;
  static const double spacing16 = 16;
  static const double spacing20 = 20;
  static const double spacing24 = 24;
  static const double spacing32 = 32;
  static const double spacing48 = 48;

  /// Screen left/right padding (content).
  static const double screenGutter = 16;

  /// Top bar left/right padding.
  static const double topBarGutter = 20;

  /// Gap between dashboard tiles (both directions).
  static const double tileGap = 12;

  /// Inner padding of cards and tiles.
  static const double cardPadding = 16;

  // Radius

  /// Tickets pill, small badges.
  static const double radiusPill = 6;

  /// Game chip, Logout button.
  static const double radiusChip = 8;

  /// Buttons, icon tiles, back button.
  static const double radiusButton = 12;
  static const double radiusInput = 12;

  /// Cards, tiles, game cards.
  static const double radiusCard = 16;
  static const double radiusBottomSheet = 24;
  static const double radiusCircle = 999;

  // Dimensions (from figma)

  /// Standard buttons and inputs.
  static const double controlHeight = 48;

  /// Dashboard tile height.
  static const double tileHeight = 78;

  /// Icon square inside tiles and menu rows.
  static const double iconTileSize = 44;

  /// Icon size inside the icon tile.
  static const double iconSize = 20;

  /// Profile card avatar.
  static const double avatarSize = 44;

  /// App bar avatar (inner screens).
  static const double avatarSmall = 34;

  /// Top bar game icon.
  static const double gameIconSize = 36;

  /// Inner screen back button.
  static const double backButtonSize = 40;

  /// Circular arrow on Choose Game / game cards.
  static const double arrowCircleSize = 36;

  /// Live dot on session card.
  static const double liveDotSize = 10;

  // Shadows

  /// Cards and tiles.
  static const List<BoxShadow> cardShadow = [
    BoxShadow(
      color: AppColors.shadowPrimary,
      offset: Offset(0, 4),
      blurRadius: 16,
      spreadRadius: -2,
    ),
    BoxShadow(
      color: AppColors.shadowBlack,
      offset: Offset(0, 2),
      blurRadius: 6,
      spreadRadius: -1,
    ),
  ];

  /// Gradient cards (session, Choose Game). Pass the game's light colour.
  static List<BoxShadow> gradientShadow(Color color) => [
        BoxShadow(
          color: color.withValues(alpha: 0.30),
          offset: const Offset(0, 8),
          blurRadius: 24,
          spreadRadius: -4,
        ),
      ];
}