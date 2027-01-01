import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tempo/functions/date_key.dart';
import 'package:tempo/l10n/app_localizations.dart';
import 'package:tempo/models/habit.dart';
import 'package:tempo/models/habit_log.dart';
import 'package:tempo/notifiers/habit_notifiers.dart';
import 'package:tempo/providers/daily_reward_providers.dart' as daily;
import 'package:tempo/providers/habit_providers.dart';
import 'package:tempo/providers/main_tab.providers.dart';
import 'package:tempo/theme/app_radius.dart';
import 'package:tempo/theme/app_spacing.dart';
import 'package:tempo/widgets/habit_list_item.dart';
import 'package:tempo/widgets/weekly_calendart.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  static DateTime _dateOnly(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

  static DateTime _addDays(DateTime date, int days) =>
      DateTime(date.year, date.month, date.day + days);

  static bool _isPlannedOn(Habit habit, DateTime date) {
    final day = _dateOnly(date);
    final createdDay = _dateOnly(habit.createdAt);
    final archivedDay = habit.archivedAt == null
        ? null
        : _dateOnly(habit.archivedAt!);

    return !createdDay.isAfter(day) &&
        (archivedDay == null || archivedDay.isAfter(day)) &&
        habit.isActiveOn(day);
  }

  static int _calculatePerfectDayStreak({
    required List<Habit> habits,
    required Map<String, List<HabitLog>> logsByHabitId,
    required DateTime today,
  }) {
    if (habits.isEmpty) return 0;

    final normalizedToday = _dateOnly(today);

    DateTime earliest = normalizedToday;
    for (final habit in habits) {
      final created = _dateOnly(habit.createdAt);
      if (created.isBefore(earliest)) {
        earliest = created;
      }
    }

    final completedKeysByHabit = <String, Set<String>>{
      for (final habit in habits)
        habit.id: {
          for (final log in (logsByHabitId[habit.id] ?? const <HabitLog>[]))
            log.dateKey,
        },
    };

    bool isDayPerfect(DateTime day) {
      final planned = habits.where((h) => _isPlannedOn(h, day)).toList();
      if (planned.isEmpty) return false;

      final key = dateKeyof(day);
      return planned.every(
        (h) => completedKeysByHabit[h.id]?.contains(key) ?? false,
      );
    }

    var streak = 0;
    var cursor = normalizedToday;

    // Bugün henüz tam değilse (veya hiç planlı habit yoksa) dünden başlat;
    // ama bugünü tamamlamayı geri aldığında bugün sayılmayacağı için doğru düşer.
    if (!isDayPerfect(cursor)) {
      cursor = _addDays(normalizedToday, -1);
    }

    while (!cursor.isBefore(earliest)) {
      final plannedCount = habits.where((h) => _isPlannedOn(h, cursor)).length;
      if (plannedCount == 0) {
        cursor = _addDays(cursor, -1);
        continue;
      }

      if (!isDayPerfect(cursor)) {
        break;
      }

      streak++;
      cursor = _addDays(cursor, -1);
    }

    return streak;
  }

  Future<void> _deleteHabit(
    BuildContext context,
    WidgetRef ref,
    Habit habit,
    AppLocalizations l10n,
  ) async {
    final colors = Theme.of(context).colorScheme;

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
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(foregroundColor: colors.error),
            child: Text(l10n.habitDelete),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    final notifier = ref.read(habitProviderNotifier.notifier);

    try {
      final deletedHabit = await notifier.deleteHabit(habit.id);
      if (!context.mounted) return;

      _showHabitUndoSnackBar(
        context: context,
        message: l10n.habitDeleted,
        undoLabel: l10n.habitUndo,
        onUndo: () {
          unawaited(notifier.restoreHabit(deletedHabit));
        },
      );
    } catch (_) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.errorGeneric)));
    }
  }

  void _showHabitUndoSnackBar({
    required BuildContext context,
    required String message,
    required String undoLabel,
    required VoidCallback onUndo,
  }) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();

    final controller = messenger.showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
        action: SnackBarAction(label: undoLabel, onPressed: onUndo),
      ),
    );

    Timer(const Duration(seconds: 2), controller.close);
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
        const SizedBox(height: AppSpacing.xs + 1),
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
      padding: const EdgeInsets.all(AppSpacing.xl - AppSpacing.xs),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.xl + AppSpacing.xs),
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
                    const SizedBox(height: AppSpacing.xs + 3),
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
              const SizedBox(width: AppSpacing.lg),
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
          const SizedBox(height: AppSpacing.lg + AppSpacing.xs),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.full),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 9,
                    backgroundColor: colors.surfaceContainerHighest,
                    color: colors.primary,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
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
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: Icon(icon, color: color, size: 27),
          ),
          const SizedBox(width: AppSpacing.sm + 1),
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
                const SizedBox(height: AppSpacing.xs / 2),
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
        const SizedBox(width: AppSpacing.sm),
        _buildStatItem(
          context,
          icon: Icons.trending_up_rounded,
          label: l10n.homeThisWeek,
          value: '$weeklyPercentage%',
          color: colors.primary,
          backgroundColor: colors.primaryContainer,
        ),
        const SizedBox(width: AppSpacing.sm),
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

  Widget _buildHabitTimeline(
    BuildContext context, {
    required List<Habit> habits,
    required DateTime selectedDate,
    required WidgetRef ref,
  }) {
    final colors = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);

    return Column(
      children: habits.asMap().entries.map((entry) {
        final index = entry.key;
        final habit = entry.value;

        return Padding(
          key: ValueKey(habit.id),
          padding: const EdgeInsets.only(bottom: AppSpacing.md),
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
                          margin: const EdgeInsets.only(top: AppSpacing.xs + 1),
                          decoration: BoxDecoration(
                            color: colors.outlineVariant.withValues(alpha: 0.8),
                            borderRadius: BorderRadius.circular(AppRadius.sm),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Slidable(
                    key: ValueKey(habit.id),
                    endActionPane: ActionPane(
                      motion: const DrawerMotion(),
                      extentRatio: 0.28,
                      children: [
                        SlidableAction(
                          onPressed: (_) {
                            _deleteHabit(context, ref, habit, l10n);
                          },
                          backgroundColor: colors.error,
                          foregroundColor: colors.onError,
                          icon: Icons.delete_outline_rounded,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                      ],
                    ),
                    child: HabitListItem(
                      habit: habit,
                      date: selectedDate,
                      isReadOnly: false,
                      index: index,
                    ),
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
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg + AppSpacing.xs / 2,
        vertical: AppSpacing.lg + AppSpacing.xs / 4,
      ),
      decoration: BoxDecoration(
        color: colors.secondaryContainer,
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      child: Row(
        children: [
          Icon(Icons.format_quote_rounded, color: colors.secondary, size: 37),
          const SizedBox(width: AppSpacing.md),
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
                const SizedBox(height: AppSpacing.xs - 1),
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
    final today = _dateOnly(now);
    final selectedDate = _dateOnly(pastDate ?? today);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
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

            final visibleHabits = habits
                .where((habit) => _isPlannedOn(habit, selectedDate))
                .toList();

            final selectedWeekStart = _addDays(
              selectedDate,
              -(selectedDate.weekday - 1),
            );

            final completedByDate = <String, int>{};
            final plannedByDate = <String, int>{};

            for (var i = 0; i < 7; i++) {
              final date = _addDays(selectedWeekStart, i);
              final key = dateKeyof(date);

              plannedByDate[key] = habits
                  .where((habit) => _isPlannedOn(habit, date))
                  .length;

              completedByDate[key] = 0;
            }

            final selectedDateKey = dateKeyof(selectedDate);
            var completedCount = 0;

            for (final habit in visibleHabits) {
              final logs = logsByHabitId[habit.id] ?? const <HabitLog>[];
              if (logs.any((log) => log.dateKey == selectedDateKey)) {
                completedCount++;
              }
            }

            for (final habit in habits) {
              final logs = logsByHabitId[habit.id] ?? const <HabitLog>[];

              for (final log in logs) {
                if (!completedByDate.containsKey(log.dateKey)) continue;
                final parsedDate = DateTime.tryParse(log.dateKey);
                if (parsedDate == null || !_isPlannedOn(habit, parsedDate)) {
                  continue;
                }

                completedByDate[log.dateKey] =
                    (completedByDate[log.dateKey] ?? 0) + 1;
              }
            }

            final rewards = rewardsAsync.value ?? const [];
            final totalBadges = rewards
                .where((reward) => reward.earnedAt != null)
                .length;

            final currentWeekStart = _addDays(today, -(today.weekday - 1));

            var weeklyPlanned = 0;
            var weeklyCompleted = 0;

            for (var i = 0; i < 7; i++) {
              final date = _addDays(currentWeekStart, i);
              if (date.isAfter(today)) continue;

              final plannedHabits = habits.where(
                (habit) => _isPlannedOn(habit, date),
              );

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

            final currentStreak = logsLoading
                ? 0
                : _calculatePerfectDayStreak(
                    habits: habits,
                    logsByHabitId: logsByHabitId,
                    today: today,
                  );

            return CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.xl - AppSpacing.xs,
                    AppSpacing.sm,
                    AppSpacing.xl - AppSpacing.xs,
                    120,
                  ),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      _buildWelcome(context, now, l10n),
                      const SizedBox(height: AppSpacing.xxl - AppSpacing.sm),
                      _buildDailyProgress(
                        context,
                        l10n: l10n,
                        completedCount: completedCount,
                        totalCount: visibleHabits.length,
                      ),
                      const SizedBox(height: AppSpacing.xxl - AppSpacing.xs),
                      _buildStatistics(
                        context,
                        l10n: l10n,
                        currentStreak: currentStreak,
                        weeklyPercentage: weeklyPercentage,
                        totalBadges: totalBadges,
                      ),
                      const SizedBox(height: AppSpacing.xxl - AppSpacing.xs),
                      Container(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.md,
                          AppSpacing.lg + AppSpacing.xs / 4,
                          AppSpacing.md,
                          AppSpacing.lg - AppSpacing.xs / 4,
                        ),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surface,
                          borderRadius: BorderRadius.circular(AppRadius.xl),
                          border: Border.all(
                            color: Theme.of(context).colorScheme.outlineVariant
                                .withValues(alpha: 0.35),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Theme.of(context).colorScheme.shadow
                                  .withValues(alpha: 0.04),
                              blurRadius: 16,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: WeeklyCalendar(
                          selectedDate: selectedDate,
                          completedByDate: completedByDate,
                          plannedByDate: plannedByDate,
                          showWeekNavigation: false,
                          allowFutureSelection: false,
                          onDateSelected: (date) {
                            final difference = _dateOnly(date)
                                .difference(selectedDate)
                                .inDays;
                            dateNotifier.shiftDays(difference);
                          },
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xxl - AppSpacing.xs),
                      if (logsLoading)
                        const Padding(
                          padding: EdgeInsets.symmetric(
                            vertical: AppSpacing.xxl - AppSpacing.xs,
                          ),
                          child: Center(child: CircularProgressIndicator()),
                        )
                      else if (logsError)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.xxl - AppSpacing.xs,
                          ),
                          child: Center(child: Text(l10n.errorGeneric)),
                        )
                      else if (visibleHabits.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.xxl + AppSpacing.lg,
                          ),
                          child: Center(
                            child: Text(
                              l10n.homeEmptyMessage,
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                                  ),
                            ),
                          ),
                        )
                      else
                        _buildHabitTimeline(
                          context,
                          habits: visibleHabits,
                          selectedDate: selectedDate,
                          ref: ref,
                        ),
                      const SizedBox(height: AppSpacing.lg),
                      _buildMotivationCard(context, l10n),
                    ]),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
