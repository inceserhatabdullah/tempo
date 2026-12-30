import 'package:material_ui/material_ui.dart';

abstract final class AppColors {
  // Brand
  static const primaryGreen = Color(0xFF5D806F);
  static const deepGreen = Color(0xFF3E6254);
  static const softGreen = Color(0xFFE4EBE1);
  static const accentGold = Color(0xFFD9B77E);

  // Light theme surfaces
  static const lightBackground = Color(0xFFF5F6F0);
  static const lightSurface = Color(0xFFFFFFFF);
  static const lightCard = Color(0xFFFFFFFF);
  static const lightSurfaceContainer = Color(0xFFE4EBE1);
  static const lightSurfaceElevated = Color(0xFFEDF1E9);

  // Light theme text
  static const lightText = Color(0xFF28332C);
  static const lightSubtleText = Color(0xFF7D897F);
  static const lightDisabledText = Color(0xFFADB6AD);

  // Light theme borders
  static const lightBorder = Color(0xFFDDE5DC);
  static const lightStrongBorder = Color(0xFFBCCBBE);

  // Dark theme surfaces
  static const darkBackground = Color(0xFF303B34);
  static const darkSurface = Color(0xFF39473E);
  static const darkCard = Color(0xFF435348);
  static const darkSurfaceContainer = Color(0xFF4B5C4F);
  static const darkSurfaceElevated = Color(0xFF566957);

  // Dark theme text
  static const darkText = Color(0xFFF0F3EB);
  static const darkSubtleText = Color(0xFFC2CDC0);
  static const darkDisabledText = Color(0xFF9AA99A);

  // Dark theme borders
  static const darkBorder = Color(0xFF586A5B);
  static const darkStrongBorder = Color(0xFF788C78);

  // Semantic colors
  static const lightSuccess = Color(0xFF52796F);
  static const darkSuccess = Color(0xFFA0C5A8);

  static const lightWarning = Color(0xFF98743D);
  static const darkWarning = Color(0xFFE2C48B);

  static const lightError = Color(0xFFB84F4F);
  static const darkError = Color(0xFFFFAAA3);

  static const lightInfo = Color(0xFF527D91);
  static const darkInfo = Color(0xFF9CC7D8);

  // Habit calendar - Light
  static const lightCalendarCompletedForeground = Color(0xFFFFFFFF);

  static const lightCalendarPendingForeground = Color(0xFF35423B);

  static const lightCalendarPartialForeground = Color(0xFF594626);

  static const lightCalendarToday = primaryGreen;

  static const lightCalendarPending = Color(0xFF9E9E9E);
  static const lightCalendarPartial = Color(0xFFD69A38);
  static const lightCalendarCompleted = Color(0xFF65A982);

  // Habit calendar - Dark
  static const darkCalendarCompletedForeground = Color(0xFF192421);

  static const darkCalendarPendingForeground = Color(0xFFE8EFEB);

  static const darkCalendarPartialForeground = Color(0xFFF2E5C9);

  static const darkCalendarToday = Color(0xFFD9B77E);

  static const darkCalendarPending = Color(0xFF858585);
  static const darkCalendarPartial = Color(0xFFE0AD55);
  static const darkCalendarCompleted = Color(0xFF75C497);

  // Reward colors
  static const rewardNewBeginning = Color(0xFF9E9E9E);
  static const rewardBronze = Color(0xFFCD9A45);
  static const rewardSilver = Color(0xFF9B9B9B);
  static const rewardGold = Color(0xFFD6A849);
  static const rewardPlatinum = Color(0xFFB68AE0);
}
