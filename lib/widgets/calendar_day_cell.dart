import 'package:material_ui/material_ui.dart';
import 'package:tempo/enums/calendar_day_status.dart';
import 'package:tempo/theme/app_theme_extension.dart';

class CalendarDayCell extends StatelessWidget {
  const CalendarDayCell({
    super.key,
    required this.date,
    required this.status,
    this.isToday = false,
    this.isSelected = false,
    this.isFuture = false,
    this.size = 36,
    this.onTap,
    this.showTooltip = true,
  });

  final DateTime date;
  final CalendarDayStatus status;
  final bool isToday;
  final bool isSelected;
  final bool isFuture;
  final double size;
  final VoidCallback? onTap;
  final bool showTooltip;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final appColors = theme.extension<AppThemeExtension>()!;

    final effectiveStatus = isFuture ? CalendarDayStatus.none : status;

    final Color? borderColor;

    if (isFuture) {
      borderColor = null;
    } else if (isToday) {
      // Bugün her zaman yeşil/turkuaz.
      borderColor = appColors.calendarToday;
    } else if (isSelected) {
      borderColor = colors.primary;
    } else {
      borderColor = switch (effectiveStatus) {
        CalendarDayStatus.none => null,

        // Tamamlanmayan ve kısmen tamamlanan günler aynı gri.
        CalendarDayStatus.notStarted ||
        CalendarDayStatus.partial => appColors.calendarPending,

        // Tamamlanan günler mor.
        CalendarDayStatus.completed => appColors.calendarCompleted,
      };
    }

    final borderWidth = borderColor == null
        ? 0.0
        : isToday
        ? 2.0
        : isSelected
        ? 2.5
        : 1.5;

    final foregroundColor = isFuture
        ? appColors.disabledText
        : colors.onSurface;

    Widget cell = AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: colors.surface,
        border: borderColor == null
            ? null
            : Border.all(color: borderColor, width: borderWidth),
      ),
      child: Text(
        '${date.day}',
        style:
            (size <= 30
                    ? theme.textTheme.labelSmall
                    : theme.textTheme.bodyMedium)
                ?.copyWith(
                  color: foregroundColor,
                  fontWeight: isToday || isSelected
                      ? FontWeight.w800
                      : FontWeight.w600,
                ),
      ),
    );

    if (showTooltip) {
      cell = Tooltip(
        message: MaterialLocalizations.of(context).formatMediumDate(date),
        child: cell,
      );
    }

    return Center(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Padding(padding: const EdgeInsets.all(2), child: cell),
        ),
      ),
    );
  }
}
