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

class HabitDashboardScreen extends ConsumerStatefulWidget {
  const HabitDashboardScreen({super.key, required this.habit});

  final Habit habit;

  @override
  ConsumerState<HabitDashboardScreen> createState() =>
      _HabitDashboardScreenState();
}

class _HabitDashboardScreenState extends ConsumerState<HabitDashboardScreen> {
  late DateTime _selectedMonth;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedMonth = DateTime(now.year, now.month, 1);
  }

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

  Future<void> _deleteHabit() async {
    final l10n = AppLocalizations.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.habitDeleteConfirmTitle),
        content: Text(l10n.habitDeleteConfirmMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancelButton),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.habitDelete),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    await ref.read(habitProviderNotifier.notifier).deleteHabit(widget.habit.id);

    if (!mounted) return;
    Navigator.of(context).pop();
  }

  Future<void> _pickMonth(DateTime today) async {
    final picked = await showDialog<DateTime>(
      context: context,
      builder: (dialogContext) {
        var selectedYear = _selectedMonth.year;
        var selectedMonth = _selectedMonth.month;

        return StatefulBuilder(
          builder: (context, setDialogState) {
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
                    const SizedBox(height: 16),
                    GridView.count(
                      shrinkWrap: true,
                      crossAxisCount: 3,
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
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
                            backgroundColor: isSelected
                                ? const Color(0xFF7935C4)
                                : null,
                            foregroundColor: isSelected ? Colors.white : null,
                            side: BorderSide(
                              color: isSelected
                                  ? const Color(0xFF7935C4)
                                  : Theme.of(context)
                                        .colorScheme
                                        .outlineVariant,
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

          return ListView(
            padding: const EdgeInsets.all(12),
            children: [
              _ProgressCard(
                habit: currentHabit,
                dashboard: dashboard,
                rate: rate,
                today: today,
                selectedMonth: _selectedMonth,
                onPickMonth: () => _pickMonth(today),
                onEditReminder: () => _editReminderTime(currentHabit),
                onDelete: _deleteHabit,
              ),
            ],
          );
        },
      );
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        toolbarHeight: 0,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: SafeArea(child: body),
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
    required this.onDelete,
  });

  final Habit habit;
  final HabitDashboard dashboard;
  final double? rate;
  final DateTime today;
  final DateTime selectedMonth;
  final VoidCallback onPickMonth;
  final VoidCallback onEditReminder;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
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
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF6B35B8), Color(0xFF8E72CC)],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Spacer(),
                  IconButton(
                    onPressed: onEditReminder,
                    tooltip: l10n.reminderTimeLabel,
                    color: Colors.white,
                    icon: const Icon(Icons.schedule_rounded),
                  ),
                  IconButton(
                    onPressed: onDelete,
                    tooltip: l10n.habitDelete,
                    color: Colors.white,
                    icon: const Icon(Icons.delete_outline_rounded),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 8, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.habitTitle(habit),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.notifications_none_rounded,
                          size: 15,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          reminderTime.format(context),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
                child: TextButton.icon(
                  onPressed: onPickMonth,
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  iconAlignment: IconAlignment.end,
                  icon: const Icon(Icons.keyboard_arrow_down_rounded),
                  label: Text(
                    materialL10n.formatMonthYear(selectedMonth),
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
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
                          dimension: 130,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              CircularProgressIndicator(
                                value: (rate ?? 0).clamp(0.0, 1.0),
                                strokeWidth: 10,
                                strokeCap: StrokeCap.round,
                                color: Colors.white,
                                backgroundColor: Colors.white24,
                              ),
                              Center(
                                child: Text(
                                  rate == null
                                      ? '—'
                                      : '${(rate! * 100).round()}%',
                                  style: theme.textTheme.headlineMedium
                                      ?.copyWith(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w800,
                                      ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          l10n.dashboardCompletionRate,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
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
              const SizedBox(height: 20),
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
        Positioned(
          top: 8,
          left: 8,
          child: Material(
            color: Colors.white,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () => Navigator.of(context).pop(),
              child: const SizedBox(
                width: 36,
                height: 36,
                child: Icon(
                  Icons.close_rounded,
                  size: 21,
                  color: Color(0xFF6B35B8),
                ),
              ),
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
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: textTheme.titleLarge?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            label,
            style: textTheme.labelMedium?.copyWith(color: Colors.white70),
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

    final offset = start.weekday - 1;

    final weekdays = [
      ...materialL10n.narrowWeekdays.skip(1),
      materialL10n.narrowWeekdays.first,
    ];

    const completedColor = Color(0xFF7935C4);
    const pendingColor = Color(0xFFDCCCF0);

    final createdDate = DateTime(
      habit.createdAt.year,
      habit.createdAt.month,
      habit.createdAt.day,
    );

    final archivedDate = habit.archivedAt == null
        ? null
        : DateTime(
            habit.archivedAt!.year,
            habit.archivedAt!.month,
            habit.archivedAt!.day,
          );

    return Container(
      padding: const EdgeInsets.fromLTRB(10, 14, 10, 14),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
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
          const SizedBox(height: 8),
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

              final isWithinHabitLifetime =
                  !date.isBefore(createdDate) &&
                  (archivedDate == null || date.isBefore(archivedDate));

              final isScheduled =
                  isWithinHabitLifetime && habit.isActiveOn(date);

              final isCompleted =
                  isScheduled && completedDateKeys.contains(dateKeyof(date));

              final isToday = DateUtils.isSameDay(date, today);

              final backgroundColor = isCompleted
                  ? completedColor
                  : isScheduled
                  ? pendingColor
                  : Colors.transparent;

              final foregroundColor = isCompleted
                  ? Colors.white
                  : isScheduled
                  ? const Color(0xFF55466A)
                  : colors.onSurface;

              return Center(
                child: Tooltip(
                  message: materialL10n.formatMediumDate(date),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: 29,
                    height: 29,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: backgroundColor,
                      border: isToday
                          ? Border.all(
                              color: const Color(0xFF54218A),
                              width: 2.5,
                            )
                          : null,
                    ),
                    child: Text(
                      '${date.day}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: foregroundColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 16,
            runSpacing: 10,
            children: const [
              _CalendarLegendItem(color: completedColor, label: 'Completed'),
              _CalendarLegendItem(color: pendingColor, label: 'Not completed'),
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
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: Theme.of(context).textTheme.labelSmall),
      ],
    );
  }
}
