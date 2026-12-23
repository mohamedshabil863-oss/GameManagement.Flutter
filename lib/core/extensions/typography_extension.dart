import 'package:management_app/import_bindings.dart';

/// Typography helpers.
/// Font: Plus Jakarta Sans (set in the theme).
///
/// Usage:
///   context.textTheme.bodyMedium!.w600.secondary
///   style.kcolor(game.dark)
extension TextStyleX on TextStyle {
  // Font weights

  TextStyle get w400 => copyWith(fontWeight: FontWeight.w400);
  TextStyle get w500 => copyWith(fontWeight: FontWeight.w500);
  TextStyle get w600 => copyWith(fontWeight: FontWeight.w600);
  TextStyle get w700 => copyWith(fontWeight: FontWeight.w700);
  TextStyle get w800 => copyWith(fontWeight: FontWeight.w800);

  TextStyle get regular => w400;
  TextStyle get bold => w700;

  // Colors

  TextStyle get dark => copyWith(color: AppColors.textPrimary);
  TextStyle get light => copyWith(color: AppColors.textInverse);
  TextStyle get primary => copyWith(color: AppColors.primary);
  TextStyle get secondary => copyWith(color: AppColors.textSecondary);

  // Semantic colors

  /// Positive balance, success messages
  TextStyle get success => copyWith(color: AppColors.success);

  /// Negative balance, errors, Block / Delete
  TextStyle get danger => copyWith(color: AppColors.danger);

  /// Red when [value] is negative, unchanged otherwise (BAL column)
  TextStyle balance(num value) => value < 0 ? danger : this;

  // Custom color (game colours: style.kcolor(game.dark))

  TextStyle kcolor(Color color) => copyWith(color: color);

  // Size / spacing

  TextStyle size(double fontSize) => copyWith(fontSize: fontSize);

  /// Table headers: SL.NO, NUMBER, COUNT...
  TextStyle get caps => copyWith(letterSpacing: 0.6);

  // Opacity

  TextStyle opacity(double opacity) {
    final currentColor = color;
    if (currentColor == null) return this;
    return copyWith(
      color: currentColor.withValues(alpha: opacity.clamp(0.0, 1.0)),
    );
  }
}