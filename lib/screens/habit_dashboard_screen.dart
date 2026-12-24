import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tempo/functions/date_key.dart';
import 'package:tempo/l10n/app_localizations.dart';
import 'package:tempo/models/habit.dart';
import 'package:tempo/models/habit_dashboard.dart';
import 'package:tempo/notifiers/habit_notifiers.dart';
import 'package:tempo/providers/habit_providers.dart';
import 'package:tempo/services/habit_dashboard_calculator.dart';
import 'package:tempo/widgets/habit_template_title.dart';
import 'package:tempo/widgets/show_app_time_picker.dart';

class HabitDashboardScreen extends ConsumerWidget {
  const HabitDashboardScreen({super.key, required this.habit});

  final Habit habit;

  Future<void> _editReminderTime(
    BuildContext context,
    WidgetRef ref,
    Habit currentHabit,
  ) async {
    final initialTime = TimeOfDay(
      hour: currentHabit.reminderMinutes ~/ 60,
      minute: currentHabit.reminderMinutes % 60,
    );

    final picked = await showAppTimePicker(
      context: context,
      initialTime: initialTime,
    );

    if (picked == null || !context.mounted) return;

    await ref
        .read(habitProviderNotifier.notifier)
        .updateHabit(
          currentHabit,
          title: currentHabit.title,
          reminderMinutes: picked.hour * 60 + picked.minute,
        );
  }

  Future<void> _deleteHabit(BuildContext context, WidgetRef ref) async {
    final localizations = AppLocalizations.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(localizations.habitDeleteConfirmTitle),
        content: Text(localizations.habitDeleteConfirmMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(localizations.cancelButton),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(localizations.habitDelete),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    await ref.read(habitProviderNotifier.notifier).deleteHabit(habit.id);

    if (!context.mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localizations = AppLocalizations.of(context);

    final logsAsync = ref.watch(habitLogsForHabitProvider(habit.id));
    final habitsAsync = ref.watch(allHabitsProvider);

    if (habitsAsync.value == null) {
      return Scaffold(
        appBar: AppBar(
          title: Text(
            localizations.habitTitle(habit),
            maxLines: 2,
            softWrap: true,
            overflow: TextOverflow.visible,
          ),
        ),
        body: Center(
          child: habitsAsync.hasError
              ? Text(localizations.errorGeneric)
              : const CircularProgressIndicator(),
        ),
      );
    }

    final currentHabit = habitsAsync.value
        ?.where((item) => item.id == habit.id)
        .firstOrNull;

    if (currentHabit == null) {
      return Scaffold(
        appBar: AppBar(
          title: Text(
            localizations.habitTitle(habit),
            maxLines: 2,
            softWrap: true,
            overflow: TextOverflow.visible,
          ),
        ),
        body: Center(child: Text(localizations.errorGeneric)),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          localizations.habitTitle(currentHabit),
          maxLines: 2,
          softWrap: true,
          overflow: TextOverflow.visible,
        ),
      ),
      body: logsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(child: Text(localizations.errorGeneric)),
        data: (logs) {
          final now = DateTime.now();

          final dashboard = HabitDashboardCalculator.calculate(
            habit: currentHabit,
            logs: logs,
            today: now,
            month: now.month,
            year: now.year,
          );

          return _DashboardContent(
            dashboard: dashboard,
            today: now,
            habit: currentHabit,
            onEditReminder: () => _editReminderTime(context, ref, currentHabit),
            onDelete: () => _deleteHabit(context, ref),
          );
        },
      ),
    );
  }
}

class _DashboardContent extends StatelessWidget {
  const _DashboardContent({
    required this.dashboard,
    required this.today,
    required this.habit,
    required this.onEditReminder,
    required this.onDelete,
  });

  final HabitDashboard dashboard;
  final DateTime today;
  final Habit habit;
  final VoidCallback onEditReminder;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        _CurrentStreakCard(dashboard: dashboard),
        const SizedBox(height: 14),
        _SummarySection(dashboard: dashboard),
        const SizedBox(height: 14),
        _MilestoneCard(dashboard: dashboard),
        const SizedBox(height: 14),
        _WeeklyFrequencyCard(dashboard: dashboard, today: today),
        const SizedBox(height: 14),
        _MonthCalendarCard(dashboard: dashboard, today: today),
        const SizedBox(height: 14),
        _StreakHistoryCard(dashboard: dashboard),
        const SizedBox(height: 14),
        _HabitSettingsCard(
          habit: habit,
          onEditReminder: onEditReminder,
          onDelete: onDelete,
        ),
      ],
    );
  }
}

class _HabitSettingsCard extends StatelessWidget {
  const _HabitSettingsCard({
    required this.habit,
    required this.onEditReminder,
    required this.onDelete,
  });

  final Habit habit;
  final VoidCallback onEditReminder;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final reminderTime = TimeOfDay(
      hour: habit.reminderMinutes ~/ 60,
      minute: habit.reminderMinutes % 60,
    );

    return Card(
      elevation: 0,
      color: colors.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: colors.outlineVariant.withValues(alpha: 0.4)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              localizations.editHabitTitle,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            InkWell(
              onTap: onEditReminder,
              borderRadius: BorderRadius.circular(14),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 4,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: colors.primaryContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.schedule_rounded,
                        color: colors.primary,
                        size: 21,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        localizations.reminderTimeLabel,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    Text(
                      reminderTime.format(context),
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colors.primary,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Icon(Icons.chevron_right, color: colors.onSurfaceVariant),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Divider(color: colors.outlineVariant.withValues(alpha: 0.5)),
            const SizedBox(height: 4),
            InkWell(
              onTap: onDelete,
              borderRadius: BorderRadius.circular(14),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 4,
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.delete_outline_rounded,
                      color: colors.error,
                      size: 22,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      localizations.habitDelete,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.error,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    Icon(
                      Icons.chevron_right,
                      color: colors.error.withValues(alpha: 0.7),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      elevation: 0,
      color: colors.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: colors.outlineVariant.withValues(alpha: 0.4)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 18),
            child,
          ],
        ),
      ),
    );
  }
}

class _CurrentStreakCard extends StatelessWidget {
  const _CurrentStreakCard({required this.dashboard});

  final HabitDashboard dashboard;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final localizations = AppLocalizations.of(context);

    return Card(
      elevation: 0,
      color: colors.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(color: colors.outlineVariant.withValues(alpha: 0.4)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    Icons.local_fire_department_rounded,
                    color: colors.primary,
                    size: 25,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    localizations.dashboardCurrentStreak,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Text(
                    localizations.dashboardDays(dashboard.currentStreak),
                    style: theme.textTheme.headlineLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      height: 1,
                      color: colors.primary,
                    ),
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      localizations.dashboardLongestStreak,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      localizations.dashboardDays(dashboard.longestStreak),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SummarySection extends StatelessWidget {
  const _SummarySection({required this.dashboard});

  final HabitDashboard dashboard;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final rate = dashboard.completionRate;

    return Row(
      children: [
        Expanded(
          child: _SummaryCard(
            title: localizations.dashboardCompletedDays,
            value: '${dashboard.totalCompletedDays}',
            icon: Icons.check_circle_outline,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _SummaryCard(
            title: localizations.dashboardCompletionRate,
            value: rate == null ? '—' : '${(rate * 100).round()}%',
            icon: Icons.trending_up,
          ),
        ),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.title,
    required this.value,
    required this.icon,
  });

  final String title;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      elevation: 0,
      color: colors.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: colors.outlineVariant.withValues(alpha: 0.4)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: colors.primaryContainer,
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(icon, size: 20, color: colors.primary),
            ),
            const SizedBox(height: 16),
            Text(
              value,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              title,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
                height: 1.3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MilestoneCard extends StatelessWidget {
  const _MilestoneCard({required this.dashboard});

  final HabitDashboard dashboard;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final localizations = AppLocalizations.of(context);

    final current = dashboard.currentStreak;
    final next = dashboard.nextMilestone ?? 21;

    final previous = next == 7 ? 0 : next - 7;
    final progress = ((current - previous) / (next - previous)).clamp(0.0, 1.0);

    return _SectionCard(
      title: localizations.dashboardProgress,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    localizations.dashboardDays(current),
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: colors.primary,
                    ),
                  ),
                  Text(
                    localizations.dashboardCurrentStreak,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              Text(
                dashboard.nextMilestone == null
                    ? localizations.dashboardDays(21)
                    : localizations.dashboardNextMilestone(next),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 9,
              color: colors.primary,
              backgroundColor: colors.surfaceContainerHighest,
            ),
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [7, 14, 21].map((day) {
              final reached = current >= day;

              return Column(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: reached
                          ? colors.primaryContainer
                          : colors.surfaceContainerHighest,
                    ),
                    child: Icon(
                      reached ? Icons.flag_rounded : Icons.outlined_flag,
                      size: 17,
                      color: reached ? colors.primary : colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    localizations.dashboardDays(day),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: reached
                          ? colors.onSurface
                          : colors.onSurfaceVariant,
                      fontWeight: reached ? FontWeight.w700 : null,
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _WeeklyFrequencyCard extends StatelessWidget {
  const _WeeklyFrequencyCard({required this.dashboard, required this.today});

  final HabitDashboard dashboard;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final localizations = AppLocalizations.of(context);
    final materialLocalizations = MaterialLocalizations.of(context);

    final normalizedToday = DateTime(today.year, today.month, today.day);

    final weekStart = normalizedToday.subtract(
      Duration(days: normalizedToday.weekday - 1),
    );

    final weekdays = [
      ...materialLocalizations.narrowWeekdays.skip(1),
      materialLocalizations.narrowWeekdays.first,
    ];

    return _SectionCard(
      title: localizations.dashboardWeeklyFrequency,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                localizations.dashboardThisWeek,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              Text(
                localizations.dashboardDays(
                  dashboard.thisWeekCompletions.length,
                ),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: List.generate(7, (index) {
              final date = weekStart.add(Duration(days: index));

              final completed = dashboard.thisWeekCompletions.contains(
                dateKeyof(date),
              );

              final isToday = date == normalizedToday;

              return Expanded(
                child: Column(
                  children: [
                    Text(
                      weekdays[index],
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: isToday
                            ? colors.primary
                            : colors.onSurfaceVariant,
                        fontWeight: isToday ? FontWeight.w700 : null,
                      ),
                    ),
                    const SizedBox(height: 9),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: completed
                            ? colors.primary
                            : colors.surfaceContainerHighest,
                        border: isToday
                            ? Border.all(color: colors.primary, width: 1.5)
                            : null,
                      ),
                      child: completed
                          ? Icon(
                              Icons.check_rounded,
                              size: 17,
                              color: colors.onPrimary,
                            )
                          : null,
                    ),
                  ],
                ),
              );
            }),
          ),
          const SizedBox(height: 18),
          Divider(color: colors.outlineVariant.withValues(alpha: 0.5)),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                localizations.dashboardLastWeek,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              Text(
                localizations.dashboardDays(
                  dashboard.lastWeekCompletions.length,
                ),
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MonthCalendarCard extends StatelessWidget {
  const _MonthCalendarCard({required this.dashboard, required this.today});

  final HabitDashboard dashboard;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final localizations = AppLocalizations.of(context);
    final materialLocalizations = MaterialLocalizations.of(context);

    final firstDay = DateTime(today.year, today.month, 1);
    final daysInMonth = DateTime(today.year, today.month + 1, 0).day;
    final offset = firstDay.weekday - 1;

    final weekdays = [
      ...materialLocalizations.narrowWeekdays.skip(1),
      materialLocalizations.narrowWeekdays.first,
    ];

    return _SectionCard(
      title: localizations.dashboardMonthlyProgress,
      child: Column(
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              materialLocalizations.formatMonthYear(today),
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: weekdays.map((day) {
              return Expanded(
                child: Center(
                  child: Text(
                    day,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: offset + daysInMonth,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 8,
              crossAxisSpacing: 4,
            ),
            itemBuilder: (context, index) {
              if (index < offset) {
                return const SizedBox.shrink();
              }

              final day = index - offset + 1;
              final date = DateTime(today.year, today.month, day);
              final completed = dashboard.monthCompletions.contains(
                dateKeyof(date),
              );

              final isToday = day == today.day;
              final isFuture = date.isAfter(
                DateTime(today.year, today.month, today.day),
              );

              final backgroundColor = completed
                  ? colors.primary
                  : Colors.transparent;

              final textColor = completed
                  ? colors.onPrimary
                  : isFuture
                  ? colors.onSurfaceVariant.withValues(alpha: 0.45)
                  : colors.onSurface;

              return Center(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: backgroundColor,
                    border: isToday
                        ? Border.all(color: colors.primary, width: 1.7)
                        : null,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '$day',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: textColor,
                      fontWeight: isToday || completed
                          ? FontWeight.w700
                          : FontWeight.w400,
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _StreakHistoryCard extends StatelessWidget {
  const _StreakHistoryCard({required this.dashboard});

  final HabitDashboard dashboard;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final localizations = AppLocalizations.of(context);
    final isEmpty = dashboard.streakHistory.isEmpty;

    return _SectionCard(
      title: localizations.dashboardStreakHistory,
      child: SizedBox(
        height: 160,
        width: double.infinity,
        child: isEmpty
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.show_chart_rounded,
                    size: 30,
                    color: colors.onSurfaceVariant.withValues(alpha: 0.55),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    localizations.dashboardNoData,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              )
            : CustomPaint(
                painter: _StreakHistoryPainter(
                  points: dashboard.streakHistory,
                  lineColor: colors.primary,
                  gridColor: colors.outlineVariant,
                  fillColor: colors.primaryContainer,
                  pointColor: colors.primary,
                  surfaceColor: colors.surfaceContainerLow,
                ),
              ),
      ),
    );
  }
}

class _StreakHistoryPainter extends CustomPainter {
  _StreakHistoryPainter({
    required this.points,
    required this.lineColor,
    required this.gridColor,
    required this.fillColor,
    required this.pointColor,
    required this.surfaceColor,
  });

  final List<DailyStreakPoint> points;
  final Color lineColor;
  final Color gridColor;
  final Color fillColor;
  final Color pointColor;
  final Color surfaceColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty || size.isEmpty) return;

    const horizontalPadding = 5.0;
    const verticalPadding = 8.0;

    final chartWidth = size.width - horizontalPadding * 2;
    final chartHeight = size.height - verticalPadding * 2;

    if (chartWidth <= 0 || chartHeight <= 0) return;

    canvas.save();
    canvas.clipRect(Offset.zero & size);

    final maxValue = points
        .map((point) => point.streak)
        .fold<int>(1, (a, b) => a > b ? a : b);

    final gridPaint = Paint()
      ..color = gridColor.withValues(alpha: 0.45)
      ..strokeWidth = 0.8;

    for (var i = 0; i < 4; i++) {
      final y = verticalPadding + chartHeight * i / 3;

      canvas.drawLine(
        Offset(horizontalPadding, y),
        Offset(size.width - horizontalPadding, y),
        gridPaint,
      );
    }

    final offsets = <Offset>[];

    for (var i = 0; i < points.length; i++) {
      final x = points.length == 1
          ? size.width / 2
          : horizontalPadding + chartWidth * i / (points.length - 1);

      final value = points[i].streak.clamp(0, maxValue);

      final y =
          verticalPadding + chartHeight - (value / maxValue) * chartHeight;

      offsets.add(Offset(x, y));
    }

    final pointPaint = Paint()
      ..color = pointColor
      ..style = PaintingStyle.fill;

    final pointBorderPaint = Paint()
      ..color = surfaceColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    // Tek veri noktası varsa yalnızca noktayı göster.
    if (offsets.length == 1) {
      canvas.drawCircle(offsets.first, 4, pointPaint);
      canvas.drawCircle(offsets.first, 4, pointBorderPaint);
      canvas.restore();
      return;
    }

    final linePath = Path()..moveTo(offsets.first.dx, offsets.first.dy);

    for (var i = 1; i < offsets.length; i++) {
      final previous = offsets[i - 1];
      final current = offsets[i];
      final middleX = (previous.dx + current.dx) / 2;

      linePath.cubicTo(
        middleX,
        previous.dy,
        middleX,
        current.dy,
        current.dx,
        current.dy,
      );
    }

    final fillPath = Path.from(linePath)
      ..lineTo(offsets.last.dx, size.height - verticalPadding)
      ..lineTo(offsets.first.dx, size.height - verticalPadding)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          fillColor.withValues(alpha: 0.65),
          fillColor.withValues(alpha: 0.05),
        ],
      ).createShader(Offset.zero & size);

    canvas.drawPath(fillPath, fillPaint);

    final linePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(linePath, linePaint);

    for (final offset in offsets) {
      canvas.drawCircle(offset, 3.5, pointPaint);
      canvas.drawCircle(offset, 3.5, pointBorderPaint);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _StreakHistoryPainter oldDelegate) {
    return oldDelegate.points != points ||
        oldDelegate.lineColor != lineColor ||
        oldDelegate.gridColor != gridColor ||
        oldDelegate.fillColor != fillColor ||
        oldDelegate.pointColor != pointColor ||
        oldDelegate.surfaceColor != surfaceColor;
  }
}
