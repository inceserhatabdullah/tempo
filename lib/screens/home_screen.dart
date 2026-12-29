import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tempo/enums/calendar_day_status.dart';
import 'package:tempo/functions/date_key.dart';
import 'package:tempo/l10n/app_localizations.dart';
import 'package:tempo/models/habit.dart';
import 'package:tempo/models/habit_log.dart';
import 'package:tempo/providers/daily_reward_providers.dart' as daily;
import 'package:tempo/providers/habit_providers.dart';
import 'package:tempo/providers/main_tab.providers.dart';
import 'package:tempo/screens/daily_reward_screen.dart';
import 'package:tempo/screens/settings_screen.dart';
import 'package:tempo/services/streak_calculator.dart';
import 'package:tempo/widgets/add_habit_sheet.dart';
import 'package:tempo/widgets/calendar_day_cell.dart';
import 'package:tempo/widgets/habit_list_item.dart';
import 'package:tempo/widgets/notification_bell_button.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  void _openAddSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const AddHabitSheet(),
    );
  }

  void _openSettings(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    showDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierColor: colorScheme.scrim.withValues(alpha: 0.48),
      builder: (dialogContext) {
        return Dialog(
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 28,
          ),
          backgroundColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          clipBehavior: Clip.none,
          child: SizedBox(
            width: double.maxFinite,
            height: MediaQuery.sizeOf(dialogContext).height * 0.86,
            child: const SettingsScreen(),
          ),
        );
      },
    );
  }

  void _openRewards(BuildContext context) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const DailyRewardsScreen()));
  }

  Widget _buildHeader(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
  ) {
    final colors = Theme.of(context).colorScheme;

    return Row(
      children: [
        IconButton(
          tooltip: l10n.navSettings,
          style: IconButton.styleFrom(
            backgroundColor: colors.primaryContainer,
            foregroundColor: colors.onPrimaryContainer,
            fixedSize: const Size(48, 48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
          ),
          onPressed: () => _openSettings(context),
          icon: const Icon(Icons.settings_rounded, size: 27),
        ),
        const Spacer(),
        IconButton(
          tooltip: l10n.dailyRewardsTitle,
          style: IconButton.styleFrom(
            backgroundColor: colors.tertiaryContainer,
            foregroundColor: colors.onTertiaryContainer,
            fixedSize: const Size(48, 48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
          ),
          onPressed: () => _openRewards(context),
          icon: const Icon(Icons.star_rounded, size: 29),
        ),
        const SizedBox(width: 9),
        const NotificationBellButton(),
      ],
    );
  }

  Widget _buildWelcome(
    BuildContext context,
    DateTime now,
    AppLocalizations l10n,
  ) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final greeting = now.hour < 12
        ? l10n.homeGreetingMorning
        : now.hour < 18
        ? l10n.homeGreetingAfternoon
        : l10n.homeGreetingEvening;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          greeting,
          style: theme.textTheme.titleMedium?.copyWith(
            color: colors.onSurfaceVariant,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 5),
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: l10n.homeHeadline.replaceFirst('tempo', ''),
                style: theme.textTheme.headlineMedium?.copyWith(
                  color: colors.onSurface,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1,
                ),
              ),
              TextSpan(
                text: 'tempo',
                style: theme.textTheme.headlineMedium?.copyWith(
                  color: colors.primary,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDailyProgress(
    BuildContext context, {
    required AppLocalizations l10n,
    required int completedCount,
    required int totalCount,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final progress = totalCount == 0
        ? 0.0
        : (completedCount / totalCount).clamp(0.0, 1.0);

    final percentage = (progress * 100).round();
    final isCompleted = totalCount > 0 && completedCount >= totalCount;

    final status = totalCount == 0
        ? l10n.dailyRewardsNoPlan
        : isCompleted
        ? l10n.dailyProgressComplete
        : completedCount == 0
        ? l10n.dailyProgressNotStarted
        : l10n.dailyProgressInProgress;

    final description = totalCount == 0
        ? l10n.dailyRewardsNoPlanDescription
        : isCompleted
        ? l10n.dailyRewardCelebrationMessage
        : completedCount == 0
        ? l10n.dailyProgressNotStartedMessage
        : l10n.dailyProgressInProgressMessage;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(25),
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: 0.35),
        ),
        boxShadow: [
          BoxShadow(
            color: colors.shadow.withValues(alpha: 0.045),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      status,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: colors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      description,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              SizedBox(
                width: 82,
                height: 82,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox.expand(
                      child: CircularProgressIndicator(
                        value: progress,
                        strokeWidth: 7,
                        strokeCap: StrokeCap.round,
                        backgroundColor: colors.surfaceContainerHighest,
                        color: colors.primary,
                      ),
                    ),
                    Text(
                      '$percentage%',
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: colors.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 9,
                    backgroundColor: colors.surfaceContainerHighest,
                    color: colors.primary,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '$completedCount/$totalCount',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colors.onSurface,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
    required Color color,
    required Color backgroundColor,
  }) {
    final theme = Theme.of(context);

    return Expanded(
      child: Row(
        children: [
          Container(
            width: 47,
            height: 47,
            decoration: BoxDecoration(
              color: backgroundColor,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: color, size: 27),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.6,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  maxLines: 2,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatistics(
    BuildContext context, {
    required AppLocalizations l10n,
    required int currentStreak,
    required int weeklyPercentage,
    required int totalBadges,
  }) {
    final colors = Theme.of(context).colorScheme;

    return Row(
      children: [
        _buildStatItem(
          context,
          icon: Icons.local_fire_department_rounded,
          label: l10n.homeDayStreak,
          value: '$currentStreak',
          color: colors.tertiary,
          backgroundColor: colors.tertiaryContainer,
        ),
        const SizedBox(width: 8),
        _buildStatItem(
          context,
          icon: Icons.trending_up_rounded,
          label: l10n.homeThisWeek,
          value: '$weeklyPercentage%',
          color: colors.primary,
          backgroundColor: colors.primaryContainer,
        ),
        const SizedBox(width: 8),
        _buildStatItem(
          context,
          icon: Icons.workspace_premium_rounded,
          label: l10n.homeTotalBadges,
          value: '$totalBadges',
          color: colors.secondary,
          backgroundColor: colors.secondaryContainer,
        ),
      ],
    );
  }

  Widget _buildWeeklyCalendar(
    BuildContext context, {
    required DateTime selectedDate,
    required DateTime today,
    required Map<String, int> completedByDate,
    required Map<String, int> plannedByDate,
    required ValueChanged<DateTime> onDateSelected,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final materialLocalizations = MaterialLocalizations.of(context);

    final weekStart = selectedDate.subtract(
      Duration(days: selectedDate.weekday - 1),
    );

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 17, 12, 15),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: 0.35),
        ),
        boxShadow: [
          BoxShadow(
            color: colors.shadow.withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: List.generate(7, (index) {
          final date = weekStart.add(Duration(days: index));
          final isSelected = DateUtils.isSameDay(date, selectedDate);
          final isToday = DateUtils.isSameDay(date, today);
          final isFuture = date.isAfter(today);

          final key = dateKeyof(date);
          final completed = completedByDate[key] ?? 0;
          final planned = plannedByDate[key] ?? 0;

          final CalendarDayStatus status;

          if (planned == 0) {
            status = CalendarDayStatus.none;
          } else if (completed >= planned) {
            status = CalendarDayStatus.completed;
          } else if (completed > 0) {
            status = CalendarDayStatus.partial;
          } else {
            status = CalendarDayStatus.notStarted;
          }

          final weekdayLabel =
              materialLocalizations.narrowWeekdays[date.weekday % 7];

          return Expanded(
            child: Column(
              children: [
                Text(
                  weekdayLabel,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 12),
                CalendarDayCell(
                  date: date,
                  status: status,
                  isToday: isToday,
                  isSelected: isSelected,
                  isFuture: isFuture,
                  size: 42,
                  showTooltip: false,
                  onTap: isFuture ? null : () => onDateSelected(date),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildHabitTimeline(
    BuildContext context, {
    required List<Habit> habits,
    required DateTime selectedDate,
    required bool isReadOnly,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Column(
      children: habits.asMap().entries.map((entry) {
        final index = entry.key;
        final habit = entry.value;

        return Padding(
          key: ValueKey(habit.id),
          padding: const EdgeInsets.only(bottom: 12),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 25,
                  child: Column(
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        margin: const EdgeInsets.only(top: 23),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: colors.primary,
                          border: Border.all(color: colors.surface, width: 2),
                        ),
                      ),
                      Expanded(
                        child: Container(
                          width: 2,
                          margin: const EdgeInsets.only(top: 5),
                          decoration: BoxDecoration(
                            color: colors.outlineVariant.withValues(alpha: 0.8),
                            borderRadius: BorderRadius.circular(5),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: HabitListItem(
                    habit: habit,
                    date: selectedDate,
                    isReadOnly: isReadOnly,
                    index: index,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildMotivationCard(BuildContext context, AppLocalizations l10n) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 17),
      decoration: BoxDecoration(
        color: colors.secondaryContainer,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Icon(Icons.format_quote_rounded, color: colors.secondary, size: 37),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.homeMotivationTitle,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: colors.onSecondaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  l10n.homeMotivationDescription,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSecondaryContainer,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);

    final habitsAsync = ref.watch(allHabitsProvider);
    final rewardsAsync = ref.watch(daily.dailyRewardsProvider);

    final pastDate = ref.watch(selectedPastHabitDateProvider);
    final dateNotifier = ref.read(selectedPastHabitDateProvider.notifier);

    final now = DateTime.now();
    final today = DateUtils.dateOnly(now);

    final isToday = pastDate == null;
    final selectedDate = DateUtils.dateOnly(pastDate ?? today);

    return Scaffold(
      body: SafeArea(
        child: habitsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) => Center(child: Text(l10n.errorGeneric)),
          data: (habits) {
            final logsByHabitId = <String, List<HabitLog>>{};
            var logsLoading = false;
            var logsError = false;

            for (final habit in habits) {
              final logsAsync = ref.watch(habitLogsForHabitProvider(habit.id));

              if (logsAsync.isLoading) logsLoading = true;
              if (logsAsync.hasError) logsError = true;

              logsByHabitId[habit.id] = logsAsync.value ?? const <HabitLog>[];
            }

            bool isPlannedOn(Habit habit, DateTime date) {
              final day = DateUtils.dateOnly(date);
              final createdDay = DateUtils.dateOnly(habit.createdAt);
              final archivedDay = habit.archivedAt == null
                  ? null
                  : DateUtils.dateOnly(habit.archivedAt!);

              return !createdDay.isAfter(day) &&
                  (archivedDay == null || archivedDay.isAfter(day)) &&
                  habit.isActiveOn(day);
            }

            final visibleHabits = habits
                .where((habit) => isPlannedOn(habit, selectedDate))
                .toList();

            final selectedWeekStart = selectedDate.subtract(
              Duration(days: selectedDate.weekday - 1),
            );

            final completedByDate = <String, int>{};
            final plannedByDate = <String, int>{};

            for (var i = 0; i < 7; i++) {
              final date = selectedWeekStart.add(Duration(days: i));
              final key = dateKeyof(date);

              plannedByDate[key] = habits
                  .where((habit) => isPlannedOn(habit, date))
                  .length;

              completedByDate[key] = 0;
            }

            var completedCount = 0;

            for (final habit in visibleHabits) {
              final logs = logsByHabitId[habit.id] ?? const <HabitLog>[];
              final key = dateKeyof(selectedDate);

              if (logs.any((log) => log.dateKey == key)) {
                completedCount++;
              }
            }

            for (final habit in habits) {
              final logs = logsByHabitId[habit.id] ?? const <HabitLog>[];

              for (final log in logs) {
                if (!completedByDate.containsKey(log.dateKey)) {
                  continue;
                }

                for (var i = 0; i < 7; i++) {
                  final date = selectedWeekStart.add(Duration(days: i));

                  if (dateKeyof(date) == log.dateKey &&
                      isPlannedOn(habit, date)) {
                    completedByDate[log.dateKey] =
                        (completedByDate[log.dateKey] ?? 0) + 1;
                    break;
                  }
                }
              }
            }

            final rewards = rewardsAsync.value ?? const [];
            final totalBadges = rewards
                .where((reward) => reward.earnedAt != null)
                .length;

            final currentWeekStart = today.subtract(
              Duration(days: today.weekday - 1),
            );

            var weeklyPlanned = 0;
            var weeklyCompleted = 0;

            for (var i = 0; i < 7; i++) {
              final date = currentWeekStart.add(Duration(days: i));

              if (date.isAfter(today)) continue;

              final plannedHabits = habits
                  .where((habit) => isPlannedOn(habit, date))
                  .toList();

              weeklyPlanned += plannedHabits.length;

              final key = dateKeyof(date);

              for (final habit in plannedHabits) {
                final logs = logsByHabitId[habit.id] ?? const <HabitLog>[];

                if (logs.any((log) => log.dateKey == key)) {
                  weeklyCompleted++;
                }
              }
            }

            final weeklyPercentage = weeklyPlanned == 0
                ? 0
                : ((weeklyCompleted / weeklyPlanned) * 100).round();

            var currentStreak = 0;

            final todayHabits = habits.where(
              (habit) => isPlannedOn(habit, today),
            );

            for (final habit in todayHabits) {
              final logs = logsByHabitId[habit.id] ?? const <HabitLog>[];

              final streak = StreakCalculator.calculate(
                habit: habit,
                logs: logs,
                today: today,
              );

              if (streak.current > currentStreak) {
                currentStreak = streak.current;
              }
            }

            return CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      _buildHeader(context, ref, l10n),
                      const SizedBox(height: 25),
                      _buildWelcome(context, now, l10n),
                      const SizedBox(height: 24),
                      _buildDailyProgress(
                        context,
                        l10n: l10n,
                        completedCount: completedCount,
                        totalCount: visibleHabits.length,
                      ),
                      const SizedBox(height: 25),
                      _buildStatistics(
                        context,
                        l10n: l10n,
                        currentStreak: currentStreak,
                        weeklyPercentage: weeklyPercentage,
                        totalBadges: totalBadges,
                      ),
                      const SizedBox(height: 30),
                      _buildWeeklyCalendar(
                        context,
                        selectedDate: selectedDate,
                        today: today,
                        completedByDate: completedByDate,
                        plannedByDate: plannedByDate,
                        onDateSelected: (date) {
                          final difference = date
                              .difference(selectedDate)
                              .inDays;
                          dateNotifier.shiftDays(difference);
                        },
                      ),
                      const SizedBox(height: 30),
                      if (logsLoading)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 30),
                          child: Center(child: CircularProgressIndicator()),
                        )
                      else if (logsError)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 30),
                          child: Center(child: Text(l10n.errorGeneric)),
                        )
                      else if (visibleHabits.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 40),
                          child: Center(
                            child: Text(
                              isToday
                                  ? l10n.homeEmptyMessage
                                  : l10n.pastDayEmptyMessage,
                              textAlign: TextAlign.center,
                            ),
                          ),
                        )
                      else
                        _buildHabitTimeline(
                          context,
                          habits: visibleHabits,
                          selectedDate: selectedDate,
                          isReadOnly: false,
                        ),
                      const SizedBox(height: 16),
                      _buildMotivationCard(context, l10n),
                    ]),
                  ),
                ),
              ],
            );
          },
        ),
      ),
      floatingActionButton: isToday
          ? FloatingActionButton(
              heroTag: 'addHabitButton',
              tooltip: l10n.addHabitTitle,
              backgroundColor: Theme.of(context).colorScheme.primary,
              foregroundColor: Theme.of(context).colorScheme.onPrimary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(19),
              ),
              onPressed: () => _openAddSheet(context),
              child: const Icon(Icons.add_rounded, size: 34),
            )
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
}
