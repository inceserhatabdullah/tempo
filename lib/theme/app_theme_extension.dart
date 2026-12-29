import 'package:material_ui/material_ui.dart';

@immutable
class AppThemeExtension extends ThemeExtension<AppThemeExtension> {
  const AppThemeExtension({
    required this.success,
    required this.warning,
    required this.info,
    required this.disabledText,
    required this.strongBorder,
    required this.calendarCompleted,
    required this.calendarCompletedForeground,
    required this.calendarPartial,
    required this.calendarPartialForeground,
    required this.calendarPending,
    required this.calendarPendingForeground,
    required this.calendarToday,
  });

  final Color success;
  final Color warning;
  final Color info;

  final Color disabledText;
  final Color strongBorder;

  final Color calendarCompleted;
  final Color calendarCompletedForeground;

  final Color calendarPartial;
  final Color calendarPartialForeground;

  final Color calendarPending;
  final Color calendarPendingForeground;

  final Color calendarToday;

  @override
  AppThemeExtension copyWith({
    Color? success,
    Color? warning,
    Color? info,
    Color? disabledText,
    Color? strongBorder,
    Color? calendarCompleted,
    Color? calendarCompletedForeground,
    Color? calendarPartial,
    Color? calendarPartialForeground,
    Color? calendarPending,
    Color? calendarPendingForeground,
    Color? calendarToday,
  }) {
    return AppThemeExtension(
      success: success ?? this.success,
      warning: warning ?? this.warning,
      info: info ?? this.info,
      disabledText: disabledText ?? this.disabledText,
      strongBorder: strongBorder ?? this.strongBorder,
      calendarCompleted: calendarCompleted ?? this.calendarCompleted,
      calendarCompletedForeground:
          calendarCompletedForeground ?? this.calendarCompletedForeground,
      calendarPartial: calendarPartial ?? this.calendarPartial,
      calendarPartialForeground:
          calendarPartialForeground ?? this.calendarPartialForeground,
      calendarPending: calendarPending ?? this.calendarPending,
      calendarPendingForeground:
          calendarPendingForeground ?? this.calendarPendingForeground,
      calendarToday: calendarToday ?? this.calendarToday,
    );
  }

  @override
  AppThemeExtension lerp(covariant AppThemeExtension? other, double t) {
    if (other == null) return this;

    return AppThemeExtension(
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      info: Color.lerp(info, other.info, t)!,
      disabledText: Color.lerp(disabledText, other.disabledText, t)!,
      strongBorder: Color.lerp(strongBorder, other.strongBorder, t)!,
      calendarCompleted: Color.lerp(
        calendarCompleted,
        other.calendarCompleted,
        t,
      )!,
      calendarCompletedForeground: Color.lerp(
        calendarCompletedForeground,
        other.calendarCompletedForeground,
        t,
      )!,
      calendarPartial: Color.lerp(calendarPartial, other.calendarPartial, t)!,
      calendarPartialForeground: Color.lerp(
        calendarPartialForeground,
        other.calendarPartialForeground,
        t,
      )!,
      calendarPending: Color.lerp(calendarPending, other.calendarPending, t)!,
      calendarPendingForeground: Color.lerp(
        calendarPendingForeground,
        other.calendarPendingForeground,
        t,
      )!,
      calendarToday: Color.lerp(calendarToday, other.calendarToday, t)!,
    );
  }
}
