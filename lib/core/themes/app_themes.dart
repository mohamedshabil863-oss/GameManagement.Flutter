import 'package:management_app/import_bindings.dart';

/// Game Management System - application-wide ThemeData.
///
/// Design tokens are centralized in:
/// - AppColors  (colours)
/// - AppFonts   (Satoshi)
/// - AppStyles  (sizes, spacing, radius, shadows)
///
/// Light mode only (the design has no dark mode).
/// Use with: MaterialApp(theme: AppThemes.light, themeMode: ThemeMode.light)
@immutable
sealed class AppThemes {
  const AppThemes._();

  static void setSystemUIOverlay() {
    SystemChrome.setSystemUIOverlayStyle(
       SystemUiOverlayStyle(
        statusBarColor: AppColors.background,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light, // iOS
        systemNavigationBarColor: AppColors.background,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
    );
  }

  static OutlineInputBorder _inputBorder([Color color = AppColors.transparent, double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppStyles.radiusInput),
        borderSide: BorderSide(color: color, width: width),
      );

  static final ThemeData light = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,


    // FONT

    fontFamily: AppFonts.primary,


    // COLORS

    scaffoldBackgroundColor: AppColors.background,
    colorScheme:  ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.primary,
      onPrimary: AppColors.textInverse,
      primaryContainer: AppColors.primaryTint,
      onPrimaryContainer: AppColors.primary,
      secondary: AppColors.primaryLight,
      onSecondary: AppColors.textInverse,
      error: AppColors.danger,
      onError: AppColors.textInverse,
      surface: AppColors.white,
      onSurface: AppColors.textPrimary,
      onSurfaceVariant: AppColors.textSecondary,
      outline: AppColors.borderNeutral,
      outlineVariant: AppColors.border,
    ),


    // APP BAR

    appBarTheme: AppBarTheme(
      centerTitle: false,
      backgroundColor: AppColors.background,
      foregroundColor: AppColors.textPrimary,
      surfaceTintColor: AppColors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleSpacing: AppStyles.screenGutter,
      titleTextStyle: AppStyles.text18Px.w700.dark.copyWith(fontFamily: AppFonts.primary),
      iconTheme: const IconThemeData(color: AppColors.textPrimary, size: 22),
    ),


    // BUTTONS


    /// Primary: SAVE, SUBMIT, SHOW REPORT, LOGIN
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.textInverse,
        disabledBackgroundColor: AppColors.disabledButton,
        disabledForegroundColor: AppColors.textSecondary,
        minimumSize: const Size(double.infinity, AppStyles.controlHeight),
        padding: const EdgeInsets.symmetric(
          horizontal: AppStyles.spacing24,
          vertical: AppStyles.spacing12,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppStyles.radiusButton),
        ),
        elevation: 0,
        textStyle: AppStyles.text14Px.w700,
      ),
    ),

    /// Same as elevated, for FilledButton
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.textInverse,
        disabledBackgroundColor: AppColors.disabledButton,
        minimumSize: const Size(double.infinity, AppStyles.controlHeight),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppStyles.radiusButton),
        ),
        textStyle: AppStyles.text14Px.w700,
      ),
    ),

    /// Outline: Logout, GAMES, Download PDF
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.textMuted,
        backgroundColor: AppColors.white,
        minimumSize: const Size(0, 32),
        padding: const EdgeInsets.symmetric(
          horizontal: AppStyles.spacing12,
          vertical: AppStyles.spacing6,
        ),
        side: const BorderSide(color: AppColors.borderNeutral),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppStyles.radiusChip),
        ),
        textStyle: AppStyles.text12Px.w600,
      ),
    ),

    /// Text: Back, Cancel
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.primary,
        minimumSize: const Size(0, AppStyles.controlHeight),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppStyles.radiusButton),
        ),
        textStyle: AppStyles.text14Px.w600,
      ),
    ),


    // INPUTS (filled, no border; blue border on focus)

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.inputFill,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppStyles.spacing16,
        vertical: AppStyles.spacing14,
      ),
      hintStyle: AppStyles.text14Px.w400.secondary,
      labelStyle: AppStyles.text14Px.w400.secondary,
      floatingLabelStyle: AppStyles.text13Px.w700.primary,
      errorStyle: AppStyles.text12Px.w400.danger,
      prefixIconColor: AppColors.textSecondary,
      suffixIconColor: AppColors.textSecondary,
      border: _inputBorder(),
      enabledBorder: _inputBorder(),
      disabledBorder: _inputBorder(),
      focusedBorder: _inputBorder(AppColors.primary, 1.5),
      errorBorder: _inputBorder(AppColors.danger),
      focusedErrorBorder: _inputBorder(AppColors.danger, 1.5),
    ),


    // CHECKBOX (Full View, All Game, Day Total)

    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? AppColors.primary : AppColors.white,
      ),
      checkColor: const WidgetStatePropertyAll(AppColors.textInverse),
      side: const BorderSide(color: AppColors.borderNeutral, width: 1.5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      visualDensity: VisualDensity.compact,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    ),


    // SWITCH (Show My Profile, Day Total, Screenshot, My Commission)

    switchTheme: SwitchThemeData(
      thumbColor: const WidgetStatePropertyAll(AppColors.white),
      trackColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? AppColors.primary : AppColors.disabledButton,
      ),
      trackOutlineColor: const WidgetStatePropertyAll(AppColors.transparent),
    ),


    // CARDS, DIALOGS, SHEETS, SNACKBAR

    cardTheme: CardThemeData(
      color: AppColors.white,
      surfaceTintColor: AppColors.transparent,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppStyles.radiusCard),
        side:  BorderSide(color: AppColors.border),
      ),
    ),

    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.white,
      surfaceTintColor: AppColors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppStyles.radiusCard),
      ),
      titleTextStyle: AppStyles.text18Px.w700.dark.copyWith(fontFamily: AppFonts.primary),
      contentTextStyle: AppStyles.text14Px.w400.secondary.copyWith(fontFamily: AppFonts.primary),
    ),

    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.white,
      surfaceTintColor: AppColors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppStyles.radiusBottomSheet)),
      ),
    ),

    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.textPrimary,
      contentTextStyle: AppStyles.text14Px.w500.light.copyWith(fontFamily: AppFonts.primary),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppStyles.radiusButton)),
    ),


    // MISC

    dividerTheme:  DividerThemeData(
      color: AppColors.border,
      thickness: 1,
      space: 1,
    ),

    progressIndicatorTheme:  ProgressIndicatorThemeData(
      color: AppColors.primary,
    ),

    iconTheme: const IconThemeData(color: AppColors.textPrimary, size: 24),

    splashColor: AppColors.transparent,
    highlightColor: AppColors.transparent,


    // TEXT

    textTheme: TextTheme(
      displayLarge: AppStyles.text28Px.w700.dark,
      headlineMedium: AppStyles.text22Px.w700.dark, // Select Game, game names
      titleLarge: AppStyles.text18Px.w700.dark, // screen titles, DR 8
      titleMedium: AppStyles.text16Px.w700.dark, // card titles
      titleSmall: AppStyles.text14Px.w700.dark, // MASTER
      bodyLarge: AppStyles.text14Px.w500.kcolor(AppColors.textBody), // tile labels
      bodyMedium: AppStyles.text14Px.w400.kcolor(AppColors.textBody), // default text
      bodySmall: AppStyles.text12Px.w400.secondary, // captions, Role:
      labelLarge: AppStyles.text14Px.w700, // buttons
      labelMedium: AppStyles.text12Px.w600.secondary, // field labels
      labelSmall: AppStyles.text11Px.w700.secondary.caps, // table headers
    ),
  );
}