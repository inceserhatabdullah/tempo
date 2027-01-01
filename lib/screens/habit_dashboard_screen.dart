import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tempo/enums/calendar_day_status.dart';
import 'package:tempo/functions/date_key.dart';
import 'package:tempo/l10n/app_localizations.dart';
import 'package:tempo/models/habit.dart';
import 'package:tempo/models/habit_dashboard.dart';
import 'package:tempo/notifiers/habit_notifiers.dart';
import 'package:tempo/providers/habit_providers.dart';
import 'package:tempo/services/habit_dashboard_calculator.dart';
import 'package:tempo/theme/app_radius.dart';
import 'package:tempo/theme/app_spacing.dart';
import 'package:tempo/theme/app_theme_extension.dart';
import 'package:tempo/widgets/calendar_legend.dart';
import 'package:tempo/widgets/habit_template_title.dart';
import 'package:tempo/widgets/monthly_progress_calendar.dart';
import 'package:tempo/widgets/show_app_time_picker.dart';

class HabitDashboardScreen extends ConsumerStatefulWidget {
  const HabitDashboardScreen({super.key, required this.habit});

  final Habit habit;

  @override
  ConsumerState<HabitDashboardScreen> createState() =>
      _HabitDashboardScreenState();
}

class _HabitDashboardScreenState extends ConsumerState<HabitDashboardScreen> {
  late DateTime _selectedMonth;

  Future<void> _editReminderTime(Habit habit) async {
    final picked = await showAppTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: habit.reminderMinutes ~/ 60,
        minute: habit.reminderMinutes % 60,
      ),
    );

    if (picked == null || !mounted) return;

    await ref
        .read(habitProviderNotifier.notifier)
        .updateHabit(
          habit,
          title: habit.title,
          reminderMinutes: picked.hour * 60 + picked.minute,
        );
  }

  @override
  void initState() {
    super.initState();

    final now = DateTime.now();
    _selectedMonth = DateTime(now.year, now.month);
  }


  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    final logsAsync = ref.watch(habitLogsForHabitProvider(widget.habit.id));
    final habitsAsync = ref.watch(allHabitsProvider);

    final currentHabit = habitsAsync.value
        ?.where((item) => item.id == widget.habit.id)
        .firstOrNull;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    Widget body;

    if (habitsAsync.value == null) {
      body = Center(
        child: habitsAsync.hasError
            ? Text(l10n.errorGeneric)
            : const CircularProgressIndicator(),
      );
    } else if (currentHabit == null) {
      body = Center(child: Text(l10n.errorGeneric));
    } else {
      body = logsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(child: Text(l10n.errorGeneric)),
        data: (logs) {
          final dashboard = HabitDashboardCalculator.calculate(
            habit: currentHabit,
            logs: logs,
            today: today,
            month: _selectedMonth.month,
            year: _selectedMonth.year,
          );

          final rate = HabitDashboardCalculator.calculatePeriodRate(
            habit: currentHabit,
            dashboard: dashboard,
            period: HabitDashboardPeriod.month,
            today: today,
            month: _selectedMonth.month,
            year: _selectedMonth.year,
          );

          return Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: _ProgressCard(
              habit: currentHabit,
              dashboard: dashboard,
              rate: rate,
              today: today,
              selectedMonth: _selectedMonth,
              onMonthChanged: (month) {
                setState(() {
                  _selectedMonth = month;
                });
              },
              onEditReminder: () => _editReminderTime(currentHabit),
            ),
          );
        },
      );
    }

    return SizedBox(
      width: 520,
      height: MediaQuery.sizeOf(context).height * 0.88,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          toolbarHeight: 0,
          elevation: 0,
          backgroundColor: Colors.transparent,
        ),
        body: SafeArea(child: body),
      ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({
    required this.habit,
    required this.dashboard,
    required this.rate,
    required this.today,
    required this.selectedMonth,
    required this.onMonthChanged,
    required this.onEditReminder,
  });

  final Habit habit;
  final HabitDashboard dashboard;
  final double? rate;
  final DateTime today;
  final DateTime selectedMonth;
  final ValueChanged<DateTime> onMonthChanged;
  final VoidCallback onEditReminder;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = AppLocalizations.of(context);

    final reminderTime = TimeOfDay(
      hour: habit.reminderMinutes ~/ 60,
      minute: habit.reminderMinutes % 60,
    );

    final dayCount = DateTime(
      selectedMonth.year,
      selectedMonth.month + 1,
      0,
    ).day;

    final statusByDate = <String, CalendarDayStatus>{};

    final createdDate = DateUtils.dateOnly(habit.createdAt);

    final archivedDate = habit.archivedAt == null
        ? null
        : DateUtils.dateOnly(habit.archivedAt!);

    for (var day = 1; day <= dayCount; day++) {
      final date = DateTime(selectedMonth.year, selectedMonth.month, day);

      final normalizedDate = DateUtils.dateOnly(date);

      final isWithinHabitLifetime =
          !normalizedDate.isBefore(createdDate) &&
          (archivedDate == null || normalizedDate.isBefore(archivedDate));

      if (!isWithinHabitLifetime || !habit.isActiveOn(date)) {
        continue;
      }

      final isFuture = normalizedDate.isAfter(today);

      final isCompleted = dashboard.completedDateKeys.contains(dateKeyof(date));

      statusByDate[dateKeyof(date)] = isFuture
          ? CalendarDayStatus.none
          : isCompleted
          ? CalendarDayStatus.completed
          : CalendarDayStatus.notStarted;
    }

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(AppRadius.xl),
            border: Border.all(
              color: colors.outlineVariant.withValues(alpha: 0.4),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.sm,
                  AppSpacing.xxl + AppSpacing.lg,
                  AppSpacing.xxl + AppSpacing.sm,
                  AppSpacing.lg,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.habitTitle(habit),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: colors.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      children: [
                        Icon(
                          Icons.notifications_none_rounded,
                          size: 14,
                          color: colors.onSurfaceVariant,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Text(
                          reminderTime.format(context),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            children: [
                              SizedBox.square(
                                dimension: 116,
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    CircularProgressIndicator(
                                      value: (rate ?? 0).clamp(0.0, 1.0),
                                      strokeWidth: 9,
                                      strokeCap: StrokeCap.round,
                                      color: colors.primary,
                                      backgroundColor:
                                          colors.surfaceContainerHighest,
                                    ),
                                    Center(
                                      child: Text(
                                        rate == null
                                            ? '—'
                                            : '${(rate! * 100).round()}%',
                                        style: theme.textTheme.headlineMedium
                                            ?.copyWith(
                                              color: colors.onSurface,
                                              fontWeight: FontWeight.w700,
                                            ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              Text(
                                l10n.dashboardCompletionRate,
                                textAlign: TextAlign.center,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: AppSpacing.lg),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _Stat(
                                value: '${dashboard.totalCompletedDays}',
                                label: l10n.dashboardCompletedDays,
                              ),
                              _Stat(
                                value: '${dashboard.currentStreak}',
                                label: l10n.dashboardCurrentStreak,
                              ),
                              _Stat(
                                value: '${dashboard.longestStreak}',
                                label: l10n.dashboardLongestStreak,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xxl),
                    MonthlyProgressCalendar(
                      month: selectedMonth,
                      statusByDate: statusByDate,
                      onMonthChanged: onMonthChanged,
                      legendItems: [
                        CalendarLegendItemData(
                          color: Theme.of(context)
                              .extension<AppThemeExtension>()!
                              .calendarCompleted,
                          label: l10n.habitCompleted,
                        ),
                        CalendarLegendItemData(
                          color: Theme.of(context)
                              .extension<AppThemeExtension>()!
                              .calendarPending,
                          label: l10n.habitNotCompleted,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Positioned(
          top: AppSpacing.sm,
          left: AppSpacing.sm,
          child: IconButton(
            onPressed: () => Navigator.of(context).pop(),
            tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
            icon: const Icon(Icons.close_rounded),
          ),
        ),
        Positioned(
          top: AppSpacing.sm,
          right: AppSpacing.sm,
          child: IconButton(
            onPressed: onEditReminder,
            tooltip: l10n.habitReminderChannelName,
            icon: Icon(
              Icons.access_time_rounded,
              color: colors.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs + 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(
              color: colors.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}