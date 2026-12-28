import 'package:material_ui/material_ui.dart';
import 'package:tempo/enums/calendar_day_status.dart';
import 'package:tempo/functions/date_key.dart';

class MonthlyCalendar extends StatelessWidget {
  const MonthlyCalendar({
    super.key,
    required this.month,
    required this.statusByDate,
    required this.onDateSelected,
    required this.onMonthChanged,
    this.selectedDate,
    this.allowFutureSelection = true,
  });

  final DateTime month;
  final DateTime? selectedDate;
  final Map<String, CalendarDayStatus> statusByDate;
  final ValueChanged<DateTime> onDateSelected;
  final ValueChanged<DateTime> onMonthChanged;
  final bool allowFutureSelection;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final materialL10n = MaterialLocalizations.of(context);

    final today = DateUtils.dateOnly(DateTime.now());
    final firstDay = DateTime(month.year, month.month, 1);
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;

    final leadingDays = firstDay.weekday - 1;
    final totalCells = ((leadingDays + daysInMonth + 6) ~/ 7) * 7;

    final weekdays = materialL10n.narrowWeekdays;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Month header
        Row(
          children: [
            Expanded(
              child: Text(
                materialL10n.formatMonthYear(month),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            IconButton(
              tooltip: materialL10n.previousMonthTooltip,
              visualDensity: VisualDensity.compact,
              onPressed: () {
                onMonthChanged(DateTime(month.year, month.month - 1));
              },
              icon: const Icon(Icons.chevron_left),
            ),
            IconButton(
              tooltip: materialL10n.nextMonthTooltip,
              visualDensity: VisualDensity.compact,
              onPressed: () {
                onMonthChanged(DateTime(month.year, month.month + 1));
              },
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),

        const SizedBox(height: 12),

        // Weekday header
        Row(
          children: List.generate(7, (index) {
            final weekday = weekdays[(index + 1) % 7];

            return Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    weekday,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            );
          }),
        ),

        // Calendar days
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: totalCells,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            childAspectRatio: 1.05,
          ),
          itemBuilder: (context, index) {
            final dayNumber = index - leadingDays + 1;

            if (dayNumber < 1 || dayNumber > daysInMonth) {
              return const SizedBox.shrink();
            }

            final date = DateTime(month.year, month.month, dayNumber);
            final dateKey = dateKeyof(date);

            final isToday = date == today;
            final isSelected =
                selectedDate != null && DateUtils.isSameDay(selectedDate, date);
            final isFuture = date.isAfter(today);

            final status = statusByDate[dateKey] ?? CalendarDayStatus.none;

            final canSelect = allowFutureSelection || !isFuture;

            final statusColor = switch (status) {
              CalendarDayStatus.none => Colors.transparent,
              CalendarDayStatus.notStarted =>
                colors.onSurfaceVariant.withValues(alpha: 0.45),
              CalendarDayStatus.partial => colors.primary,
              CalendarDayStatus.completed => Colors.green,
            };

            final backgroundColor = isSelected
                ? colors.primaryContainer
                : switch (status) {
                    CalendarDayStatus.completed => Colors.green.withValues(
                      alpha: 0.09,
                    ),
                    CalendarDayStatus.partial => colors.primary.withValues(
                      alpha: 0.07,
                    ),
                    _ => Colors.transparent,
                  };

            final foregroundColor = isSelected
                ? colors.onPrimaryContainer
                : status == CalendarDayStatus.completed
                ? Colors.green
                : colors.onSurface;

            return Padding(
              padding: const EdgeInsets.all(2),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: canSelect ? () => onDateSelected(date) : null,
                child: Container(
                  decoration: BoxDecoration(
                    color: backgroundColor,
                    borderRadius: BorderRadius.circular(12),
                    border: isToday
                        ? Border.all(color: colors.primary, width: 1.5)
                        : null,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '$dayNumber',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: foregroundColor,
                          fontWeight: isToday || isSelected
                              ? FontWeight.w700
                              : FontWeight.w400,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        width: 5,
                        height: 5,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isFuture ? Colors.transparent : statusColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
