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
import 'package:tempo/widgets/calendar_day_cell.dart';
import 'package:tempo/widgets/habit_template_title.dart';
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

  Future<void> _pickMonth(DateTime today) async {
    final picked = await showDialog<DateTime>(
      context: context,
      builder: (dialogContext) {
        var selectedYear = _selectedMonth.year;
        var selectedMonth = _selectedMonth.month;

        return StatefulBuilder(
          builder: (context, setDialogState) {
            final colors = Theme.of(context).colorScheme;

            final years = List.generate(
              today.year - 2020 + 1,
              (index) => 2020 + index,
            );

            return AlertDialog(
              title: Text(
                MaterialLocalizations.of(context)
                    .formatMonthYear(DateTime(selectedYear, selectedMonth)),
              ),
              content: SizedBox(
                width: 320,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButton<int>(
                      value: selectedYear,
                      isExpanded: true,
                      items: years.map((year) {
                        return DropdownMenuItem<int>(
                          value: year,
                          child: Text('$year'),
                        );
                      }).toList(),
                      onChanged: (year) {
                        if (year == null) return;

                        setDialogState(() {
                          selectedYear = year;
                        });
                      },
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    GridView.count(
                      shrinkWrap: true,
                      crossAxisCount: 3,
                      mainAxisSpacing: AppSpacing.sm,
                      crossAxisSpacing: AppSpacing.sm,
                      childAspectRatio: 2,
                      children: List.generate(12, (index) {
                        final month = index + 1;
                        final isSelected = selectedMonth == month;

                        final isFuture = DateTime(
                          selectedYear,
                          month,
                        ).isAfter(DateTime(today.year, today.month));

                        return OutlinedButton(
                          onPressed: isFuture
                              ? null
                              : () {
                                  setDialogState(() {
                                    selectedMonth = month;
                                  });
                                },
                          style: OutlinedButton.styleFrom(
                            backgroundColor: isSelected ? colors.primary : null,
                            foregroundColor: isSelected
                                ? colors.onPrimary
                                : null,
                            side: BorderSide(
                              color: isSelected
                                  ? colors.primary
                                  : colors.outlineVariant,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(AppRadius.md),
                            ),
                          ),
                          child: Text('$month'.padLeft(2, '0')),
                        );
                      }),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: Text(
                    MaterialLocalizations.of(context).cancelButtonLabel,
                  ),
                ),
                FilledButton(
                  onPressed: () {
                    Navigator.pop(
                      dialogContext,
                      DateTime(selectedYear, selectedMonth, 1),
                    );
                  },
                  child: Text(MaterialLocalizations.of(context).okButtonLabel),
                ),
              ],
            );
          },
        );
      },
    );

    if (picked == null || !mounted) return;

    setState(() {
      _selectedMonth = picked;
    });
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
              onPickMonth: () => _pickMonth(today),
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
    required this.onPickMonth,
    required this.onEditReminder,
  });

  final Habit habit;
  final HabitDashboard dashboard;
  final double? rate;
  final DateTime today;
  final DateTime selectedMonth;
  final VoidCallback onPickMonth;
  final VoidCallback onEditReminder;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final materialL10n = MaterialLocalizations.of(context);

    final reminderTime = TimeOfDay(
      hour: habit.reminderMinutes ~/ 60,
      minute: habit.reminderMinutes % 60,
    );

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
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
                      child: TextButton.icon(
                        onPressed: onPickMonth,
                        style: TextButton.styleFrom(
                          foregroundColor: colors.onSurface,
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                            vertical: AppSpacing.sm,
                          ),
                          backgroundColor: colors.surfaceContainerLow,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadius.md),
                          ),
                        ),
                        iconAlignment: IconAlignment.end,
                        icon: const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          size: 20,
                        ),
                        label: Text(
                          materialL10n.formatMonthYear(selectedMonth),
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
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
                    _DotCalendar(
                      habit: habit,
                      completedDateKeys: dashboard.completedDateKeys,
                      today: today,
                      start: selectedMonth,
                      dayCount: DateTime(
                        selectedMonth.year,
                        selectedMonth.month + 1,
                        0,
                      ).day,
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

class _DotCalendar extends StatelessWidget {
  const _DotCalendar({
    required this.habit,
    required this.completedDateKeys,
    required this.today,
    required this.start,
    required this.dayCount,
  });

  final Habit habit;
  final Set<String> completedDateKeys;
  final DateTime today;
  final DateTime start;
  final int dayCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final materialL10n = MaterialLocalizations.of(context);
    final localizations = AppLocalizations.of(context);

    final offset = start.weekday - 1;

    final weekdays = [
      ...materialL10n.narrowWeekdays.skip(1),
      materialL10n.narrowWeekdays.first,
    ];

    final createdDate = DateUtils.dateOnly(habit.createdAt);

    final archivedDate = habit.archivedAt == null
        ? null
        : DateUtils.dateOnly(habit.archivedAt!);

    final appColors = theme.extension<AppThemeExtension>()!;
    final todayDate = DateUtils.dateOnly(today);

    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: 0.35),
        ),
        boxShadow: [
          BoxShadow(
            color: colors.shadow.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              for (final day in weekdays)
                Expanded(
                  child: Center(
                    child: Text(
                      day,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colors.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          GridView.builder(
            shrinkWrap: true,
            padding: EdgeInsets.zero,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 42,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisExtent: 36,
            ),
            itemBuilder: (context, index) {
              final dayIndex = index - offset;

              if (dayIndex < 0 || dayIndex >= dayCount) {
                return const SizedBox.shrink();
              }

              final date = DateTime(start.year, start.month, dayIndex + 1);
              final normalizedDate = DateUtils.dateOnly(date);

              final isWithinHabitLifetime =
                  !normalizedDate.isBefore(createdDate) &&
                  (archivedDate == null ||
                      normalizedDate.isBefore(archivedDate));

              final isScheduled =
                  isWithinHabitLifetime && habit.isActiveOn(date);

              final isCompleted =
                  isScheduled && completedDateKeys.contains(dateKeyof(date));

              final isToday = DateUtils.isSameDay(date, todayDate);
              final isFuture = normalizedDate.isAfter(todayDate);

              final status = isFuture
                  ? CalendarDayStatus.none
                  : isCompleted
                  ? CalendarDayStatus.completed
                  : isScheduled
                  ? CalendarDayStatus.notStarted
                  : CalendarDayStatus.none;

              return CalendarDayCell(
                date: date,
                status: status,
                isToday: isToday,
                isFuture: isFuture,
                size: 34,
                showTooltip: false,
              );
            },
          ),
          const SizedBox(height: AppSpacing.lg),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.sm,
            children: [
              _CalendarLegendItem(
                color: appColors.calendarCompleted,
                label: localizations.habitCompleted,
              ),
              _CalendarLegendItem(
                color: appColors.calendarPending,
                label: localizations.habitNotCompleted,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CalendarLegendItem extends StatelessWidget {
  const _CalendarLegendItem({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: AppSpacing.xs + 2),
        Text(label, style: Theme.of(context).textTheme.labelSmall),
      ],
    );
  }
}
