import 'package:material_ui/material_ui.dart';
import 'package:tempo/enums/calendar_day_status.dart';
import 'package:tempo/theme/app_spacing.dart';
import 'package:tempo/widgets/calendar_legend.dart';
import 'package:tempo/widgets/monthly_calendar.dart';

class MonthlyProgressCalendar extends StatelessWidget {
  const MonthlyProgressCalendar({
    super.key,
    required this.month,
    required this.statusByDate,
    required this.onMonthChanged,
    required this.legendItems,
    this.style = MonthlyCalendarStyle.standard,
  });

  final DateTime month;
  final Map<String, CalendarDayStatus> statusByDate;
  final ValueChanged<DateTime> onMonthChanged;
  final List<CalendarLegendItemData> legendItems;
  final MonthlyCalendarStyle style;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            MonthlyCalendar(
              month: month,
              statusByDate: statusByDate,
              onMonthChanged: onMonthChanged,
              style: style,
            ),
            if (legendItems.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.lg),
              CalendarLegend(items: legendItems),
            ],
          ],
        ),
      ),
    );
  }
}
