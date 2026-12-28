import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

abstract final class AppTheme {
  static final light = _build(
    ColorScheme.light(
      primary: AppColors.purple,
      onPrimary: Colors.white,
      primaryContainer: const Color(0xFFEBDDFA),
      onPrimaryContainer: const Color(0xFF39234E),

      secondary: AppColors.pink,
      onSecondary: const Color(0xFF382331),

      tertiary: AppColors.orange,
      onTertiary: const Color(0xFF382316),

      surface: AppColors.lightSurface,
      onSurface: AppColors.lightText,
      onSurfaceVariant: AppColors.lightSubtleText,
      surfaceContainerLow: AppColors.lightCard,

      outline: AppColors.lightBorder,
      outlineVariant: AppColors.lightBorder,

      error: AppColors.lightError,
    ),
  );

  static final dark = _build(
    ColorScheme.dark(
      primary: AppColors.purpleLight,
      onPrimary: const Color(0xFF292431),
      primaryContainer: const Color(0xFF554467),
      onPrimaryContainer: const Color(0xFFF1E5FF),

      secondary: AppColors.pinkLight,
      onSecondary: const Color(0xFF382331),

      tertiary: AppColors.orangeLight,
      onTertiary: const Color(0xFF382316),

      surface: AppColors.darkSurface,
      onSurface: AppColors.darkText,
      onSurfaceVariant: AppColors.darkSubtleText,
      surfaceContainerLow: AppColors.darkCard,

      outline: AppColors.darkBorder,
      outlineVariant: AppColors.darkBorder,

      error: AppColors.darkError,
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
          borderRadius: BorderRadius.circular(16),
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
