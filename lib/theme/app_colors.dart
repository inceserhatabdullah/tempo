import 'package:material_ui/material_ui.dart';

abstract final class AppColors {
  // Brand
  static const purple = Color(0xFF8056A5);
  static const purpleLight = Color(0xFFB99ADD);
  static const purpleDark = Color(0xFF633B88);

  static const pink = Color(0xFFD987AE);
  static const pinkLight = Color(0xFFEAB3CD);

  static const orange = Color(0xFFE58A55);
  static const orangeLight = Color(0xFFF2B184);

  // Light theme surfaces
  static const lightBackground = Color(0xFFF7F4F8);
  static const lightSurface = Color(0xFFFBF9FC);
  static const lightCard = Color(0xFFFFFFFF);
  static const lightSurfaceContainer = Color(0xFFF0EBF3);
  static const lightSurfaceElevated = Color(0xFFEAE4EE);

  // Light theme text
  static const lightText = Color(0xFF292431);
  static const lightSubtleText = Color(0xFF77717D);
  static const lightDisabledText = Color(0xFFAAA4B0);

  // Light theme borders
  static const lightBorder = Color(0xFFE4DEE8);
  static const lightStrongBorder = Color(0xFFC9C0D0);

  // Dark theme surfaces
  static const darkBackground = Color(0xFF34303B);
  static const darkSurface = Color(0xFF3B3543);
  static const darkCard = Color(0xFF423B49);
  static const darkSurfaceContainer = Color(0xFF494251);
  static const darkSurfaceElevated = Color(0xFF514958);

  // Dark theme text
  static const darkText = Color(0xFFF3EFF6);
  static const darkSubtleText = Color(0xFFC0B8C7);
  static const darkDisabledText = Color(0xFF89818F);

  // Dark theme borders
  static const darkBorder = Color(0xFF554D5D);
  static const darkStrongBorder = Color(0xFF71677B);

  // Semantic colors
  static const lightSuccess = Color(0xFF54866A);
  static const darkSuccess = Color(0xFF8CC49E);

  static const lightWarning = Color(0xFFB77932);
  static const darkWarning = Color(0xFFFFC078);

  static const lightError = Color(0xFFBA454F);
  static const darkError = Color(0xFFFFB4AB);

  static const lightInfo = Color(0xFF477C9D);
  static const darkInfo = Color(0xFF91C8E8);

  // Habit calendar - Light
  static const lightCalendarCompleted = purple;
  static const lightCalendarCompletedForeground = Color(0xFFFFFFFF);

  static const lightCalendarPartial = lightCalendarPending;
  static const lightCalendarPartialForeground = lightCalendarPendingForeground;

  static const lightCalendarPending = Color(0xFFD9D5DE);
  static const lightCalendarPendingForeground = Color(0xFF292431);

  static const lightCalendarToday = Color(0xFF159A9A);

  // Habit calendar - Dark
  static const darkCalendarCompleted = purpleLight;
  static const darkCalendarCompletedForeground = Color(0xFF292431);

  static const darkCalendarPartial = darkCalendarPending;
  static const darkCalendarPartialForeground = darkCalendarPendingForeground;

  static const darkCalendarPending = Color(0xFF716A79);
  static const darkCalendarPendingForeground = Color(0xFFF3EFF6);

  static const darkCalendarToday = Color(0xFF58C7C0);
}
