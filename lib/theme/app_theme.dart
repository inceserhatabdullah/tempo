import 'package:material_ui/material_ui.dart';
import 'package:tempo/theme/app_colors.dart';
import 'package:tempo/theme/app_radius.dart';
import 'package:tempo/theme/app_spacing.dart';
import 'package:tempo/theme/app_theme_extension.dart';

abstract final class AppTheme {
  static final light = _build(
    brightness: Brightness.light,
    colorScheme: ColorScheme.light(
      primary: AppColors.primaryGreen,
      onPrimary: Colors.white,
      primaryContainer: AppColors.softGreen,
      onPrimaryContainer: AppColors.deepGreen,
      secondary: AppColors.accentGold,
      onSecondary: Colors.white,
      secondaryContainer: const Color(0xFFEDE3FF),
      onSecondaryContainer: const Color(0xFF361275),
      tertiary: const Color(0xFFF59E0B),
      onTertiary: const Color(0xFF2C1B00),
      tertiaryContainer: const Color(0xFFFEF0C7),
      onTertiaryContainer: const Color(0xFF5A3700),
      error: AppColors.lightError,
      onError: Colors.white,
      errorContainer: const Color(0xFFFDE2E1),
      onErrorContainer: const Color(0xFF4B0F0F),
      surface: AppColors.lightSurface,
      onSurface: AppColors.lightText,
      onSurfaceVariant: AppColors.lightSubtleText,
      surfaceContainerLowest: Colors.white,
      surfaceContainerLow: AppColors.lightCard,
      surfaceContainer: AppColors.lightSurfaceContainer,
      surfaceContainerHigh: AppColors.lightSurfaceElevated,
      outline: AppColors.lightStrongBorder,
      outlineVariant: AppColors.lightBorder,
      shadow: Colors.black,
      scrim: Colors.black,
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
    rewardNewBeginning: AppColors.rewardNewBeginning,
    rewardBronze: AppColors.rewardBronze,
    rewardSilver: AppColors.rewardSilver,
    rewardGold: AppColors.rewardGold,
    rewardPlatinum: AppColors.rewardPlatinum,
  );

  static final dark = _build(
    brightness: Brightness.dark,
    colorScheme: ColorScheme.dark(
      primary: const Color(0xFFF28A52),
      onPrimary: const Color(0xFF28140B),
      primaryContainer: const Color(0xFF6B3522),
      onPrimaryContainer: const Color(0xFFFFE7D6),
      secondary: const Color(0xFFC29BF2),
      onSecondary: const Color(0xFF24143B),
      secondaryContainer: const Color(0xFF4F3673),
      onSecondaryContainer: const Color(0xFFF1E8FF),
      tertiary: const Color(0xFFF3C669),
      onTertiary: const Color(0xFF2E2006),
      tertiaryContainer: const Color(0xFF664D1E),
      onTertiaryContainer: const Color(0xFFFFF0CA),
      error: AppColors.darkError,
      onError: const Color(0xFF3A1212),
      errorContainer: const Color(0xFF6B2D2D),
      onErrorContainer: const Color(0xFFFFE2E1),
      surface: AppColors.darkSurface,
      onSurface: AppColors.darkText,
      onSurfaceVariant: AppColors.darkSubtleText,
      surfaceContainerLowest: AppColors.darkBackground,
      surfaceContainerLow: AppColors.darkCard,
      surfaceContainer: AppColors.darkSurfaceContainer,
      surfaceContainerHigh: AppColors.darkSurfaceElevated,
      outline: AppColors.darkStrongBorder,
      outlineVariant: AppColors.darkBorder,
      shadow: Colors.black,
      scrim: Colors.black,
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
    rewardNewBeginning: AppColors.rewardNewBeginning,
    rewardBronze: AppColors.rewardBronze,
    rewardSilver: AppColors.rewardSilver,
    rewardGold: AppColors.rewardGold,
    rewardPlatinum: AppColors.rewardPlatinum,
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
    required Color rewardNewBeginning,
    required Color rewardBronze,
    required Color rewardSilver,
    required Color rewardGold,
    required Color rewardPlatinum,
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
      rewardNewBeginning: rewardNewBeginning,
      rewardBronze: rewardBronze,
      rewardSilver: rewardSilver,
      rewardGold: rewardGold,
      rewardPlatinum: rewardPlatinum,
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
        backgroundColor: background,
        surfaceTintColor: Colors.transparent,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        shadowColor: Colors.transparent,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          color: colorScheme.onSurface,
          fontWeight: FontWeight.w600,
        ),
      ),

      cardTheme: CardThemeData(
        color: card,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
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
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: container,
        hintStyle: TextStyle(color: subtleText),
        labelStyle: TextStyle(color: subtleText),
        errorStyle: TextStyle(color: colorScheme.error),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: colorScheme.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: colorScheme.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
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
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colorScheme.surfaceContainerLow,
          foregroundColor: colorScheme.primary,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colorScheme.primary,
          side: BorderSide(color: border),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: colorScheme.primary),
      ),

      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: colorScheme.surface,
        surfaceTintColor: Colors.transparent,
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
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.xl),
          ),
        ),
      ),

      snackBarTheme: SnackBarThemeData(
        backgroundColor: isDark
            ? colorScheme.surfaceContainerHigh
            : AppColors.deepGreen,
        contentTextStyle: const TextStyle(color: Colors.white),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
      ),
    );
  }
}
