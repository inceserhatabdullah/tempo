import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

abstract final class AppTheme {
  static final light = _build(
    ColorScheme.light(
      primary: AppColors.lightPrimary,
      onPrimary: Colors.white,
      primaryContainer: const Color(0xFFE1E9DF),
      onPrimaryContainer: const Color(0xFF263D2B),
      secondary: AppColors.lightSecondary,
      onSecondary: AppColors.lightText,
      surface: AppColors.lightSurface,
      onSurface: AppColors.lightText,
      surfaceContainerLow: AppColors.lightCard,
      outline: AppColors.lightBorder,
      outlineVariant: AppColors.lightBorder,
      error: const Color(0xFFBA1A1A),
    ),
  );

  static final dark = _build(
    ColorScheme.dark(
      primary: AppColors.darkPrimary,
      onPrimary: const Color(0xFF263D2B),
      primaryContainer: const Color(0xFF354A38),
      onPrimaryContainer: AppColors.darkText,
      secondary: AppColors.darkSecondary,
      onSecondary: AppColors.darkText,
      surface: AppColors.darkSurface,
      onSurface: AppColors.darkText,
      surfaceContainerLow: AppColors.darkCard,
      outline: AppColors.darkBorder,
      outlineVariant: AppColors.darkBorder,
      error: const Color(0xFFFFB4AB),
    ),
  );

  static ThemeData _build(ColorScheme colors) {
    final isDark = colors.brightness == Brightness.dark;

    return ThemeData(
      useMaterial3: true,
      brightness: colors.brightness,
      colorScheme: colors,

      scaffoldBackgroundColor: isDark
          ? AppColors.darkBackground
          : AppColors.lightBackground,

      appBarTheme: AppBarTheme(
        backgroundColor: colors.surface,
        foregroundColor: colors.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: colors.onSurface,
          fontSize: 21,
          fontWeight: FontWeight.w600,
        ),
      ),

      cardTheme: CardThemeData(
        color: colors.surfaceContainerLow,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: colors.outlineVariant, width: 0.8),
        ),
      ),

      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: colors.surface,
        indicatorColor: colors.primaryContainer,
        elevation: 0,
        height: 68,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontSize: 12,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w600
                : FontWeight.w400,
            color: states.contains(WidgetState.selected)
                ? colors.primary
                : colors.onSurfaceVariant,
          ),
        ),
      ),

      checkboxTheme: const CheckboxThemeData(shape: CircleBorder()),

      dividerTheme: DividerThemeData(
        color: colors.outlineVariant,
        thickness: 0.8,
      ),
    );
  }
}
