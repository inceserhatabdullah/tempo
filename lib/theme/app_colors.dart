import 'package:material_ui/material_ui.dart';

abstract final class AppColors {
  // Brand (Firefox flame: orange-amber core + violet center)
  static const primaryGreen = Color(0xFFE85D2A);
  static const deepGreen = Color(0xFF9E3214);
  static const softGreen = Color(0xFFFFE7D6);
  static const accentGold = Color(0xFF7B3FE4);

  // Light theme surfaces
  static const lightBackground = Color(0xFFFBF7F4);
  static const lightSurface = Color(0xFFFFFFFF);
  static const lightCard = Color(0xFFFFFFFF);
  static const lightSurfaceContainer = Color(0xFFF6EAE2);
  static const lightSurfaceElevated = Color(0xFFFDF3EC);

  // Light theme text
  static const lightText = Color(0xFF241B18);
  static const lightSubtleText = Color(0xFF6E5C56);
  static const lightDisabledText = Color(0xFFA99790);

  // Light theme borders
  static const lightBorder = Color(0xFFEBD7CA);
  static const lightStrongBorder = Color(0xFFD2B6A5);

  // Dark theme surfaces (softer plum-slate, less ink-black crush)
  static const darkBackground = Color(0xFF251E2B);
  static const darkSurface = Color(0xFF2E2536);
  static const darkCard = Color(0xFF372C40);
  static const darkSurfaceContainer = Color(0xFF41354B);
  static const darkSurfaceElevated = Color(0xFF4C3F57);

  // Dark theme text
  static const darkText = Color(0xFFF2ECF7);
  static const darkSubtleText = Color(0xFFCBBFD6);
  static const darkDisabledText = Color(0xFF9A8CA8);

  // Dark theme borders
  static const darkBorder = Color(0xFF564763);
  static const darkStrongBorder = Color(0xFF726082);

  // Semantic colors
  static const lightSuccess = Color(0xFF2F855A);
  static const darkSuccess = Color(0xFF7ED4A6);

  static const lightWarning = Color(0xFFB45309);
  static const darkWarning = Color(0xFFF3C669);

  static const lightError = Color(0xFFC53030);
  static const darkError = Color(0xFFF39C9B);

  static const lightInfo = Color(0xFF6D28D9);
  static const darkInfo = Color(0xFFC4B5FD);

  // Habit calendar - Light
  static const lightCalendarCompletedForeground = Color(0xFFFFFFFF);

  static const lightCalendarPendingForeground = Color(0xFF3A2C27);

  static const lightCalendarPartialForeground = Color(0xFF3D2608);

  static const lightCalendarToday = primaryGreen;

  static const lightCalendarPending = Color(0xFFD9C7BD);
  static const lightCalendarPartial = Color(0xFFF59E0B);
  static const lightCalendarCompleted = Color(0xFFEA580C);

  // Habit calendar - Dark
  static const darkCalendarCompletedForeground = Color(0xFF231610);

  static const darkCalendarPendingForeground = Color(0xFFE7DFEE);

  static const darkCalendarPartialForeground = Color(0xFF2B1F0A);

  static const darkCalendarToday = Color(0xFFF3C669);

  static const darkCalendarPending = Color(0xFF5B4C69);
  static const darkCalendarPartial = Color(0xFFEAB34E);
  static const darkCalendarCompleted = Color(0xFFF28A52);

  // Reward colors
  static const rewardNewBeginning = Color(0xFF9E9E9E);
  static const rewardBronze = Color(0xFFCD7F32);
  static const rewardSilver = Color(0xFFA8B0B9);
  static const rewardGold = Color(0xFFFFB703);
  static const rewardPlatinum = Color(0xFF9D4EDD);
}
