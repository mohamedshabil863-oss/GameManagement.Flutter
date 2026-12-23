import 'package:management_app/import_bindings.dart';

/// First to Fifth Price, with the colours from the Result screen.
enum ResultTier {
  first('First Price', 'Top Tier Winner', AppColors.prize1, Color(0xFFDC2626)),
  second('Second Price', 'Tier Two Draw', AppColors.prize2, Color(0xFF2563EB)),
  third('Third Price', 'Tier Three Draw', AppColors.prize3, Color(0xFFB45309)),
  fourth('Fourth Price', 'Tier Four Draw', AppColors.prize4, Color(0xFF059669)),
  fifth('Fifth Price', 'Tier Five Draw', AppColors.prize5, Color(0xFF7C3AED));

  const ResultTier(this.title, this.caption, this.tint, this.color);

  final String title;
  final String caption;

  /// Card background.
  final Color tint;

  /// Number and badge colour.
  final Color color;

  int get position => index + 1;

  /// 01, 02 …
  String get code => position.toString().padLeft(2, '0');

  /// Second to Fifth.
  static List<ResultTier> get others => values.skip(1).toList();
}