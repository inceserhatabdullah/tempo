import 'package:material_ui/material_ui.dart';

abstract final class AppTheme {
  static const _seed = Color(0xFF5563C1);

  static final light = _build(
    ColorScheme.fromSeed(seedColor: _seed).copyWith(
      primary: _seed,
      onPrimary: Colors.white,
      surface: const Color(0xFFF6F7FB),
      surfaceContainerLow: Colors.white,
      onSurface: const Color(0xFF23262F),
      outlineVariant: const Color(0xFFE4E6EF),
    ),
  );

  static final dark = _build(
    ColorScheme.fromSeed(
      seedColor: _seed,
      brightness: Brightness.dark,
    ).copyWith(
      primary: const Color(0xFFA9B4F2),
      onPrimary: const Color(0xFF1C2452),
      surface: const Color(0xFF1C1F26),
      surfaceContainerLow: const Color(0xFF252932),
      onSurface: const Color(0xFFE2E4EA),
      outlineVariant: const Color(0xFF353A46),
    ),
  );

  static ThemeData _build(ColorScheme colors) {
    return ThemeData(
      colorScheme: colors,
      scaffoldBackgroundColor: colors.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: colors.surface,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: colors.surface,
          fontSize: 28,
          fontWeight: FontWeight.w700,
        ),
      ),
      cardTheme: CardThemeData(
        color: colors.surfaceContainerLow,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: colors.outlineVariant),
        ),
      ),
      checkboxTheme: const CheckboxThemeData(shape: CircleBorder()),
    );
  }
}
