import 'package:material_ui/material_ui.dart';
import 'package:tempo/theme/app_theme_extension.dart';

import 'package:tempo/theme/app_colors.dart';

abstract final class AppTheme {
  static final light = _build(
    brightness: Brightness.light,
    colorScheme: ColorScheme.light(
      primary: AppColors.purple,
      onPrimary: Colors.white,
      primaryContainer: const Color(0xFFEBDDFA),
      onPrimaryContainer: const Color(0xFF39234E),

      secondary: AppColors.pink,
      onSecondary: const Color(0xFF382331),
      secondaryContainer: const Color(0xFFF5DFEA),
      onSecondaryContainer: const Color(0xFF492B3B),

      tertiary: AppColors.orange,
      onTertiary: const Color(0xFF382316),
      tertiaryContainer: const Color(0xFFFFE2CE),
      onTertiaryContainer: const Color(0xFF512C17),

      error: AppColors.lightError,
      onError: Colors.white,
      errorContainer: const Color(0xFFFFDAD6),
      onErrorContainer: const Color(0xFF410002),

      surface: AppColors.lightSurface,
      onSurface: AppColors.lightText,
      onSurfaceVariant: AppColors.lightSubtleText,

      surfaceContainerLowest: Colors.white,
      surfaceContainerLow: AppColors.lightCard,
      surfaceContainer: AppColors.lightSurfaceContainer,
      surfaceContainerHigh: AppColors.lightSurfaceElevated,

      outline: AppColors.lightStrongBorder,
      outlineVariant: AppColors.lightBorder,

      shadow: const Color(0xFF000000),
      scrim: const Color(0xFF000000),
    ),
    background: AppColors.lightBackground,
    card: AppColors.lightCard,
    container: AppColors.lightSurfaceContainer,
    text: AppColors.lightText,
    subtleText: AppColors.lightSubtleText,
    disabledText: AppColors.lightDisabledText,
    border: AppColors.lightBorder,
    strongBorder: AppColors.lightStrongBorder,
    success: AppColors.lightSuccess,
    warning: AppColors.lightWarning,
    info: AppColors.lightInfo,
    calendarCompleted: AppColors.lightCalendarCompleted,
    calendarCompletedForeground: AppColors.lightCalendarCompletedForeground,
    calendarPartial: AppColors.lightCalendarPartial,
    calendarPartialForeground: AppColors.lightCalendarPartialForeground,
    calendarPending: AppColors.lightCalendarPending,
    calendarPendingForeground: AppColors.lightCalendarPendingForeground,
    calendarToday: AppColors.lightCalendarToday,
  );

  static final dark = _build(
    brightness: Brightness.dark,
    colorScheme: ColorScheme.dark(
      primary: AppColors.purpleLight,
      onPrimary: const Color(0xFF292431),
      primaryContainer: const Color(0xFF554467),
      onPrimaryContainer: const Color(0xFFF1E5FF),

      secondary: AppColors.pinkLight,
      onSecondary: const Color(0xFF382331),
      secondaryContainer: const Color(0xFF593E4D),
      onSecondaryContainer: const Color(0xFFF8DCE9),

      tertiary: AppColors.orangeLight,
      onTertiary: const Color(0xFF382316),
      tertiaryContainer: const Color(0xFF67432F),
      onTertiaryContainer: const Color(0xFFFFDCC5),

      error: AppColors.darkError,
      onError: const Color(0xFF690005),
      errorContainer: const Color(0xFF93000A),
      onErrorContainer: const Color(0xFFFFDAD6),

      surface: AppColors.darkSurface,
      onSurface: AppColors.darkText,
      onSurfaceVariant: AppColors.darkSubtleText,

      surfaceContainerLowest: AppColors.darkBackground,
      surfaceContainerLow: AppColors.darkCard,
      surfaceContainer: AppColors.darkSurfaceContainer,
      surfaceContainerHigh: AppColors.darkSurfaceElevated,

      outline: AppColors.darkStrongBorder,
      outlineVariant: AppColors.darkBorder,

      shadow: const Color(0xFF000000),
      scrim: const Color(0xFF000000),
    ),
    background: AppColors.darkBackground,
    card: AppColors.darkCard,
    container: AppColors.darkSurfaceContainer,
    text: AppColors.darkText,
    subtleText: AppColors.darkSubtleText,
    disabledText: AppColors.darkDisabledText,
    border: AppColors.darkBorder,
    strongBorder: AppColors.darkStrongBorder,
    success: AppColors.darkSuccess,
    warning: AppColors.darkWarning,
    info: AppColors.darkInfo,
    calendarCompleted: AppColors.darkCalendarCompleted,
    calendarCompletedForeground: AppColors.darkCalendarCompletedForeground,
    calendarPartial: AppColors.darkCalendarPartial,
    calendarPartialForeground: AppColors.darkCalendarPartialForeground,
    calendarPending: AppColors.darkCalendarPending,
    calendarPendingForeground: AppColors.darkCalendarPendingForeground,
    calendarToday: AppColors.darkCalendarToday,
  );

  static ThemeData _build({
    required Brightness brightness,
    required ColorScheme colorScheme,
    required Color background,
    required Color card,
    required Color container,
    required Color text,
    required Color subtleText,
    required Color disabledText,
    required Color border,
    required Color strongBorder,
    required Color success,
    required Color warning,
    required Color info,
    required Color calendarCompleted,
    required Color calendarCompletedForeground,
    required Color calendarPartial,
    required Color calendarPartialForeground,
    required Color calendarPending,
    required Color calendarPendingForeground,
    required Color calendarToday,
  }) {
    final isDark = brightness == Brightness.dark;

    final extension = AppThemeExtension(
      success: success,
      warning: warning,
      info: info,
      disabledText: disabledText,
      strongBorder: strongBorder,
      calendarCompleted: calendarCompleted,
      calendarCompletedForeground: calendarCompletedForeground,
      calendarPartial: calendarPartial,
      calendarPartialForeground: calendarPartialForeground,
      calendarPending: calendarPending,
      calendarPendingForeground: calendarPendingForeground,
      calendarToday: calendarToday,
    );

    final baseTextTheme = ThemeData(
      brightness: brightness,
      useMaterial3: true,
    ).textTheme;

    final textTheme = baseTextTheme.apply(bodyColor: text, displayColor: text);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      extensions: [extension],

      scaffoldBackgroundColor: background,

      textTheme: textTheme,

      iconTheme: IconThemeData(color: colorScheme.onSurfaceVariant),

      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          color: colorScheme.onSurface,
          fontWeight: FontWeight.w600,
        ),
      ),

      cardTheme: CardThemeData(
        color: card,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: border, width: 0.8),
        ),
      ),

      dialogTheme: DialogThemeData(
        backgroundColor: card,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          color: text,
          fontWeight: FontWeight.w700,
        ),
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: subtleText),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: container,
        hintStyle: TextStyle(color: subtleText),
        labelStyle: TextStyle(color: subtleText),
        errorStyle: TextStyle(color: colorScheme.error),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colorScheme.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colorScheme.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colorScheme.error, width: 1.5),
        ),
      ),

      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          disabledBackgroundColor: colorScheme.onSurface.withValues(
            alpha: 0.12,
          ),
          disabledForegroundColor: disabledText,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colorScheme.surfaceContainerLow,
          foregroundColor: colorScheme.primary,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colorScheme.primary,
          side: BorderSide(color: border),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: colorScheme.primary),
      ),

      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: colorScheme.surface,
        indicatorColor: colorScheme.primaryContainer,
        elevation: 0,
        height: 68,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontSize: 12,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w600
                : FontWeight.w400,
            color: states.contains(WidgetState.selected)
                ? colorScheme.primary
                : colorScheme.onSurfaceVariant,
          ),
        ),
      ),

      checkboxTheme: CheckboxThemeData(
        shape: const CircleBorder(),
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return colorScheme.primary;
          }
          return Colors.transparent;
        }),
        checkColor: WidgetStatePropertyAll(colorScheme.onPrimary),
        side: BorderSide(color: colorScheme.outline),
      ),

      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return colorScheme.onPrimary;
          }
          return colorScheme.onSurfaceVariant;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return colorScheme.primary;
          }
          return colorScheme.surfaceContainerHigh;
        }),
      ),

      dividerTheme: DividerThemeData(
        color: colorScheme.outlineVariant,
        thickness: 0.8,
      ),

      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: card,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),

      snackBarTheme: SnackBarThemeData(
        backgroundColor: isDark
            ? colorScheme.surfaceContainerHigh
            : const Color(0xFF332D38),
        contentTextStyle: const TextStyle(color: Colors.white),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
