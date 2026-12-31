import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tempo/enums/calendar_day_status.dart';
import 'package:tempo/functions/date_key.dart';
import 'package:tempo/theme/app_radius.dart';
import 'package:tempo/theme/app_spacing.dart';

class WeeklyCalendar extends StatelessWidget {
  const WeeklyCalendar({
    super.key,
    required this.selectedDate,
    required this.onDateSelected,
    this.statusByDate = const {},
    this.completedByDate = const {},
    this.plannedByDate = const {},
    this.onWeekChanged,
    this.showWeekNavigation = true,
    this.allowFutureSelection = true,
  });

  final DateTime selectedDate;
  final ValueChanged<DateTime> onDateSelected;

  final Map<String, CalendarDayStatus> statusByDate;
  final Map<String, int> completedByDate;
  final Map<String, int> plannedByDate;

  final ValueChanged<int>? onWeekChanged;
  final bool showWeekNavigation;
  final bool allowFutureSelection;

  DateTime get _weekStart {
    final date = DateUtils.dateOnly(selectedDate);
    return date.subtract(Duration(days: date.weekday - 1));
  }

  CalendarDayStatus _getStatus(String key) {
    final existingStatus = statusByDate[key];

    if (existingStatus != null) {
      return existingStatus;
    }

    final planned = plannedByDate[key] ?? 0;
    final completed = completedByDate[key] ?? 0;

    if (planned == 0) return CalendarDayStatus.none;
    if (completed >= planned) return CalendarDayStatus.completed;
    if (completed > 0) return CalendarDayStatus.partial;

    return CalendarDayStatus.notStarted;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final today = DateUtils.dateOnly(DateTime.now());

    final weekDates = List.generate(
      7,
      (index) => _weekStart.add(Duration(days: index)),
    );

    return Column(
      children: [
        if (showWeekNavigation) ...[
          Row(
            children: [
              Expanded(
                child: Text(
                  DateFormat.yMMMM(Localizations.localeOf(context).toString())
                      .format(selectedDate),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colors.onSurface,
                  ),
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: onWeekChanged == null
                    ? null
                    : () => onWeekChanged!(-1),
                icon: const Icon(Icons.chevron_left_rounded),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: onWeekChanged == null
                    ? null
                    : () => onWeekChanged!(1),
                icon: const Icon(Icons.chevron_right_rounded),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        Row(
          children: [
            for (final date in weekDates)
              Expanded(
                child: _DayItem(
                  date: date,
                  selected: DateUtils.isSameDay(date, selectedDate),
                  isToday: DateUtils.isSameDay(date, today),
                  isFuture: date.isAfter(today),
                  status: _getStatus(dateKeyof(date)),
                  allowSelection: allowFutureSelection || !date.isAfter(today),
                  onTap: () => onDateSelected(date),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _DayItem extends StatelessWidget {
  const _DayItem({
    required this.date,
    required this.selected,
    required this.isToday,
    required this.isFuture,
    required this.status,
    required this.allowSelection,
    required this.onTap,
  });

  final DateTime date;
  final bool selected;
  final bool isToday;
  final bool isFuture;
  final CalendarDayStatus status;
  final bool allowSelection;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final locale = Localizations.localeOf(context).toString();
    final weekdayLabel = DateFormat.E(locale).format(date);

    final foregroundColor = selected
        ? colors.onPrimary
        : isFuture && !allowSelection
        ? colors.onSurface.withValues(alpha: 0.38)
        : colors.onSurface;

    Color? statusColor;

    if (status == CalendarDayStatus.completed) {
      statusColor = selected ? colors.onPrimary : colors.primary;
    } else if (status == CalendarDayStatus.partial) {
      statusColor = selected
          ? colors.onPrimary.withValues(alpha: 0.7)
          : colors.tertiary;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Material(
        color: selected ? colors.primary : Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: InkWell(
          onTap: allowSelection ? onTap : null,
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  weekdayLabel,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: selected
                        ? foregroundColor.withValues(alpha: 0.85)
                        : isFuture && !allowSelection
                        ? colors.onSurfaceVariant.withValues(alpha: 0.5)
                        : colors.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 9),
                Container(
                  width: 34,
                  height: 34,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: isToday && !selected
                        ? Border.all(color: colors.primary, width: 1.3)
                        : null,
                  ),
                  child: Text(
                    '${date.day}',
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: foregroundColor,
                      fontWeight: selected || isToday
                          ? FontWeight.w700
                          : FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(height: 7),
                SizedBox(
                  height: 5,
                  child: statusColor == null
                      ? null
                      : Container(
                          width: 5,
                          height: 5,
                          decoration: BoxDecoration(
                            color: statusColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
