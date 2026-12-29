import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:tempo/enums/calendar_day_status.dart';
import 'package:tempo/functions/date_key.dart';
import 'package:tempo/l10n/app_localizations.dart';
import 'package:tempo/models/daily_reward.dart';
import 'package:tempo/notifiers/daily_reward_notifiers.dart';
import 'package:tempo/providers/daily_reward_providers.dart';
import 'package:tempo/theme/app_theme_extension.dart';
import 'package:tempo/widgets/monthly_calendar.dart';

import 'package:tempo/providers/habit_providers.dart' hide dailyRewardsProvider;

class DailyRewardsScreen extends ConsumerStatefulWidget {
  const DailyRewardsScreen({super.key});

  @override
  ConsumerState<DailyRewardsScreen> createState() => _DailyRewardsScreenState();
}

class _DailyRewardsScreenState extends ConsumerState<DailyRewardsScreen> {
  late DateTime _visibleMonth;
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();

    final now = DateTime.now();
    _visibleMonth = DateTime(now.year, now.month);

    Future.microtask(() {
      ref
          .read(dailyRewardNotifierProvider.notifier)
          .refreshForDate(DateTime.now());
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(historicalDailyRewardSyncProvider);
    final l10n = AppLocalizations.of(context);

    final rewardsAsync = ref.watch(dailyRewardsProvider);

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final todayKey = dateKeyof(today);

    final todayRewardAsync = ref.watch(dailyRewardForDateProvider(todayKey));

    return Scaffold(
      appBar: AppBar(title: Text(l10n.dailyRewardsTitle)),
      body: rewardsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) =>
            Center(child: Text(l10n.dailyRewardsLoadError)),
        data: (rewards) {
          final sortedRewards = [...rewards]
            ..sort((a, b) => b.dateKey.compareTo(a.dateKey));

          final weeklyRewards = sortedRewards.where((reward) {
            final date = DateTime.parse(reward.dateKey);
            final difference = today.difference(date).inDays;

            return difference >= 0 && difference < 7;
          }).toList();

          final monthlyRewards = sortedRewards.where((reward) {
            final date = DateTime.parse(reward.dateKey);

            return date.year == _visibleMonth.year &&
                date.month == _visibleMonth.month;
          }).toList();

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              todayRewardAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stackTrace) => Text(l10n.dailyRewardsLoadError),
                data: (todayReward) =>
                    _TodayProgressCard(reward: todayReward, l10n: l10n),
              ),
              const SizedBox(height: 24),
              _WeeklyProgressOverview(
                rewards: weeklyRewards,
                today: today,
                l10n: l10n,
              ),
              const SizedBox(height: 24),
              _MonthlyProgressCalendar(
                rewards: monthlyRewards,
                month: _visibleMonth,
                selectedDate: _selectedDate,
                onDateSelected: (date) {
                  setState(() {
                    _selectedDate = date;
                  });
                },
                onMonthChanged: (month) {
                  setState(() {
                    _visibleMonth = DateTime(month.year, month.month);
                    _selectedDate = null;
                  });
                },
                l10n: l10n,
              ),
              const SizedBox(height: 24),
            ],
          );
        },
      ),
    );
  }
}

class _TodayProgressCard extends StatelessWidget {
  const _TodayProgressCard({required this.reward, required this.l10n});

  final DailyReward? reward;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = theme.extension<AppThemeExtension>()!;

    if (reward == null || reward!.plannedCount == 0) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Icon(
                Icons.event_available_outlined,
                size: 44,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(height: 12),
              Text(
                l10n.dailyRewardsNoPlan,
                style: theme.textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Text(
                l10n.dailyRewardsNoPlanDescription,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final currentReward = reward!;
    final progress = currentReward.completionRate.clamp(0.0, 1.0).toDouble();

    final isCompleted = currentReward.isCompleted;

    final status = isCompleted
        ? l10n.dailyProgressComplete
        : currentReward.completedCount == 0
        ? l10n.dailyProgressNotStarted
        : l10n.dailyProgressInProgress;

    final color = isCompleted
        ? appColors.calendarCompleted
        : appColors.calendarPartial;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.dailyRewardsToday, style: theme.textTheme.titleMedium),
            const SizedBox(height: 20),
            Row(
              children: [
                Icon(
                  isCompleted ? Icons.check_circle : Icons.trending_up,
                  size: 34,
                  color: color,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    status,
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: color,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.dailyRewardsCompletion(
                      currentReward.completedCount,
                      currentReward.plannedCount,
                    ),
                    textAlign: TextAlign.end,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 10,
                color: color,
                backgroundColor: color.withValues(alpha: 0.15),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WeeklyProgressOverview extends StatelessWidget {
  const _WeeklyProgressOverview({
    required this.rewards,
    required this.today,
    required this.l10n,
  });

  final List<DailyReward> rewards;
  final DateTime today;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = theme.extension<AppThemeExtension>()!;

    final rewardMap = {for (final reward in rewards) reward.dateKey: reward};

    final normalizedToday = DateTime(today.year, today.month, today.day);

    final days = List.generate(
      7,
      (index) => normalizedToday.subtract(Duration(days: 6 - index)),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.dailyRewardsWeeklyOverview,
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 18),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: days.map((date) {
                final key = dateKeyof(date);
                final reward = rewardMap[key];

                final isToday = date == normalizedToday;
                final hasPlan = reward != null && reward.plannedCount > 0;

                final isCompleted = hasPlan && reward.isCompleted;

                final hasProgress = hasPlan && reward.completedCount > 0;

                final color = isCompleted
                    ? appColors.calendarCompleted
                    : hasProgress
                    ? appColors.calendarPartial
                    : appColors.calendarPending;

                final icon = isCompleted
                    ? Icons.check
                    : hasProgress
                    ? Icons.more_horiz
                    : Icons.remove;

                return Column(
                  children: [
                    Text(
                      DateFormat('EEE', l10n.localeName).format(date),
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: 10),
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                        border: isToday
                            ? Border.all(
                                color: theme.colorScheme.primary,
                                width: 2,
                              )
                            : null,
                      ),
                      child: Icon(icon, size: 19, color: color),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${date.day}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: isToday
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }
}

class _MonthlyProgressCalendar extends StatelessWidget {
  const _MonthlyProgressCalendar({
    required this.rewards,
    required this.month,
    required this.selectedDate,
    required this.onDateSelected,
    required this.onMonthChanged,
    required this.l10n,
  });

  final List<DailyReward> rewards;
  final DateTime month;
  final DateTime? selectedDate;
  final ValueChanged<DateTime> onDateSelected;
  final ValueChanged<DateTime> onMonthChanged;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = theme.extension<AppThemeExtension>()!;

    final rewardMap = {for (final reward in rewards) reward.dateKey: reward};

    final statusByDate = <String, CalendarDayStatus>{};

    for (final reward in rewards) {
      if (reward.plannedCount == 0) continue;

      statusByDate[reward.dateKey] = reward.isCompleted
          ? CalendarDayStatus.completed
          : reward.completedCount > 0
          ? CalendarDayStatus.partial
          : CalendarDayStatus.notStarted;
    }

    final completedDays = rewards
        .where((reward) => reward.isCompleted && reward.plannedCount > 0)
        .length;

    final progressDays = rewards
        .where(
          (reward) =>
              reward.plannedCount > 0 &&
              reward.completedCount > 0 &&
              !reward.isCompleted,
        )
        .length;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            MonthlyCalendar(
              month: month,
              selectedDate: selectedDate,
              statusByDate: statusByDate,
              allowFutureSelection: false,
              onDateSelected: onDateSelected,
              onMonthChanged: onMonthChanged,
            ),

            if (selectedDate != null) ...[
              const SizedBox(height: 16),
              _SelectedDayProgress(
                date: selectedDate!,
                reward: rewardMap[dateKeyof(selectedDate!)],
                l10n: l10n,
              ),
            ],

            const SizedBox(height: 16),

            Wrap(
              spacing: 16,
              runSpacing: 10,
              children: [
                _CalendarLegend(
                  color: appColors.calendarCompleted,
                  label: l10n.dailyProgressComplete,
                ),
                _CalendarLegend(
                  color: appColors.calendarPartial,
                  label: l10n.dailyProgressInProgress,
                ),
                _CalendarLegend(
                  color: appColors.calendarPending,
                  label: l10n.dailyProgressNotStarted,
                ),
              ],
            ),

            const SizedBox(height: 20),
            Divider(color: theme.colorScheme.outlineVariant),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: _MonthlyStat(
                    icon: Icons.check_circle,
                    color: appColors.calendarCompleted,
                    value: completedDays.toString(),
                    label: l10n.dailyRewardsCompletedDays(completedDays),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _MonthlyStat(
                    icon: Icons.trending_up,
                    color: appColors.calendarPartial,
                    value: progressDays.toString(),
                    label: l10n.dailyRewardsProgressDays(progressDays),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CalendarLegend extends StatelessWidget {
  const _CalendarLegend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
      ],
    );
  }
}

class _MonthlyStat extends StatelessWidget {
  const _MonthlyStat({
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
                Text(label, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SelectedDayProgress extends StatelessWidget {
  const _SelectedDayProgress({
    required this.date,
    required this.reward,
    required this.l10n,
  });

  final DateTime date;
  final DailyReward? reward;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = theme.extension<AppThemeExtension>()!;

    final hasPlan = reward != null && reward!.plannedCount > 0;

    final completedCount = reward?.completedCount ?? 0;
    final plannedCount = reward?.plannedCount ?? 0;

    final progress = hasPlan
        ? (reward!.completionRate.clamp(0.0, 1.0)).toDouble()
        : 0.0;

    final isCompleted = hasPlan && reward!.isCompleted;

    final status = !hasPlan
        ? l10n.dailyRewardsNoPlan
        : isCompleted
        ? l10n.dailyProgressComplete
        : completedCount == 0
        ? l10n.dailyProgressNotStarted
        : l10n.dailyProgressInProgress;

    final color = isCompleted
        ? appColors.calendarCompleted
        : appColors.calendarPartial;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  DateFormat.yMMMMd(l10n.localeName).format(date),
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (hasPlan)
                Icon(
                  isCompleted ? Icons.check_circle : Icons.trending_up,
                  color: color,
                  size: 20,
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (!hasPlan)
            Text(
              l10n.dailyRewardsNoPlanDescription,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            )
          else ...[
            Row(
              children: [
                Expanded(
                  child: Text(
                    status,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: color,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Text(
                  '$completedCount / $plannedCount',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 8,
                color: color,
                backgroundColor: color.withValues(alpha: 0.15),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
