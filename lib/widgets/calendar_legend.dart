import 'package:material_ui/material_ui.dart';
import 'package:tempo/theme/app_spacing.dart';

class CalendarLegendItemData {
  const CalendarLegendItemData({required this.color, required this.label});

  final Color color;
  final String label;
}

class CalendarLegend extends StatelessWidget {
  const CalendarLegend({super.key, required this.items});

  final List<CalendarLegendItemData> items;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Wrap(
      spacing: AppSpacing.lg,
      runSpacing: AppSpacing.sm,
      children: [
        for (final item in items)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: item.color,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                item.label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
      ],
    );
  }
}
