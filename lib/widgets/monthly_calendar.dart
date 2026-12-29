import 'package:material_ui/material_ui.dart';
import 'package:tempo/enums/calendar_day_status.dart';
import 'package:tempo/functions/date_key.dart';
import 'package:tempo/widgets/calendar_day_cell.dart';

enum MonthlyCalendarStyle { standard, compact }

class MonthlyCalendar extends StatelessWidget {
  const MonthlyCalendar({
    super.key,
    required this.month,
    required this.statusByDate,
    required this.onDateSelected,
    required this.onMonthChanged,
    this.selectedDate,
    this.allowFutureSelection = true,
    this.style = MonthlyCalendarStyle.standard,
  });

  final DateTime month;
  final DateTime? selectedDate;
  final Map<String, CalendarDayStatus> statusByDate;
  final ValueChanged<DateTime> onDateSelected;
  final ValueChanged<DateTime> onMonthChanged;
  final bool allowFutureSelection;
  final MonthlyCalendarStyle style;

  bool get _isCompact => style == MonthlyCalendarStyle.compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final materialL10n = MaterialLocalizations.of(context);

    final today = DateUtils.dateOnly(DateTime.now());
    final firstDay = DateTime(month.year, month.month, 1);
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;

    final leadingDays = firstDay.weekday - 1;

    final totalCells = _isCompact
        ? 42
        : ((leadingDays + daysInMonth + 6) ~/ 7) * 7;

    final weekdays = materialL10n.narrowWeekdays;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!_isCompact) ...[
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
        ],
        Row(
          children: List.generate(7, (index) {
            final weekday = weekdays[(index + 1) % 7];

            return Expanded(
              child: Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: _isCompact ? 0 : 8),
                  child: Text(
                    weekday,
                    style:
                        (_isCompact
                                ? theme.textTheme.labelSmall
                                : theme.textTheme.labelMedium)
                            ?.copyWith(
                              color: colors.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                  ),
                ),
              ),
            );
          }),
        ),
        SizedBox(height: _isCompact ? 8 : 0),
        GridView.builder(
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: totalCells,
          gridDelegate: _isCompact
              ? const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7,
                  mainAxisExtent: 36,
                )
              : const SliverGridDelegateWithFixedCrossAxisCount(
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

            final isToday = DateUtils.isSameDay(date, today);
            final isSelected =
                selectedDate != null && DateUtils.isSameDay(selectedDate, date);
            final isFuture = date.isAfter(today);

            final status = statusByDate[dateKey] ?? CalendarDayStatus.none;

            final canSelect = allowFutureSelection || !isFuture;

            return CalendarDayCell(
              date: date,
              status: status,
              isToday: isToday,
              isSelected: isSelected,
              isFuture: isFuture,
              size: _isCompact ? 29 : 34,
              showTooltip: _isCompact,
              onTap: canSelect ? () => onDateSelected(date) : null,
            );
          },
        ),
      ],
    );
  }
}
