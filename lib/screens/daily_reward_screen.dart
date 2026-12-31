import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:tempo/enums/calendar_day_status.dart';
import 'package:tempo/functions/daily_reward_calculator.dart';
import 'package:tempo/functions/date_key.dart';
import 'package:tempo/l10n/app_localizations.dart';
import 'package:tempo/models/daily_reward.dart';
import 'package:tempo/notifiers/daily_reward_notifiers.dart';
import 'package:tempo/providers/daily_reward_providers.dart';
import 'package:tempo/theme/app_radius.dart';
import 'package:tempo/theme/app_spacing.dart';
import 'package:tempo/theme/app_theme_extension.dart';
import 'package:tempo/widgets/monthly_calendar.dart';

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

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.xl,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        width: 520,
        height: MediaQuery.sizeOf(context).height * 0.88,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(
                left: AppSpacing.sm,
                top: AppSpacing.xs,
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                  icon: const Icon(Icons.close_rounded),
                ),
              ),
            ),
            Expanded(
              child: rewardsAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stackTrace) =>
                    Center(child: Text(l10n.dailyRewardsLoadError)),
                data: (rewards) {
                  final sortedRewards = [...rewards]
                    ..sort((a, b) => b.dateKey.compareTo(a.dateKey));

                  final totalPlanned = sortedRewards.fold<int>(
                    0,
                    (sum, reward) => sum + reward.plannedCount,
                  );

                  final totalCompleted = sortedRewards.fold<int>(
                    0,
                    (sum, reward) => sum + reward.completedCount,
                  );

                  final completedDays = sortedRewards
                      .where(
                        (reward) =>
                            reward.plannedCount > 0 && reward.isCompleted,
                      )
                      .length;

                  final successRate = totalPlanned == 0
                      ? 0.0
                      : totalCompleted / totalPlanned;

                  final currentStreak =
                      DailyRewardCalculator.calculateCurrentStreak(
                        rewards: sortedRewards,
                        today: today,
                      );

                  final monthlyRewards = sortedRewards.where((reward) {
                    final date = DateTime.parse(reward.dateKey);

                    return date.year == _visibleMonth.year &&
                        date.month == _visibleMonth.month;
                  }).toList();

                  return ListView(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      AppSpacing.md,
                      AppSpacing.lg,
                      AppSpacing.xl,
                    ),
                    children: [
                      _AchievementCard(
                        completedDays: completedDays,
                        l10n: l10n,
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      _OverallStatistics(
                        totalCompleted: totalCompleted,
                        successRate: successRate,
                        currentStreak: currentStreak,
                        completedDays: completedDays,
                        l10n: l10n,
                      ),
                      const SizedBox(height: AppSpacing.xl),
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
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AchievementCard extends StatelessWidget {
  const _AchievementCard({required this.completedDays, required this.l10n});

  final int completedDays;
  final AppLocalizations l10n;

  static const _milestones = [1, 7, 30, 100, 500];

  static const _icons = [
    Icons.star_rounded,
    Icons.local_fire_department_rounded,
    Icons.military_tech_rounded,
    Icons.workspace_premium_rounded,
    Icons.emoji_events_rounded,
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final appColors = theme.extension<AppThemeExtension>()!;

    final rewardColors = [
      appColors.rewardNewBeginning,
      appColors.rewardBronze,
      appColors.rewardSilver,
      appColors.rewardGold,
      appColors.rewardPlatinum,
    ];

    var achievedIndex = -1;

    for (var i = 0; i < _milestones.length; i++) {
      if (completedDays >= _milestones[i]) {
        achievedIndex = i;
      }
    }

    final nextIndex = achievedIndex + 1;
    final hasNext = nextIndex < _milestones.length;

    final currentMilestone = achievedIndex >= 0
        ? _milestones[achievedIndex]
        : 0;

    final nextMilestone = hasNext ? _milestones[nextIndex] : _milestones.last;

    final progress = hasNext
        ? ((completedDays - currentMilestone) /
                  (nextMilestone - currentMilestone))
              .clamp(0.0, 1.0)
        : 1.0;

    final badgeColor = achievedIndex >= 0
        ? rewardColors[achievedIndex]
        : colors.onSurfaceVariant;

    final title = achievedIndex >= 0
        ? _achievementTitle(l10n, achievedIndex)
        : l10n.dailyRewardsAchievementStarting;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        children: [
          Container(
            width: 104,
            height: 104,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: badgeColor.withValues(alpha: 0.12),
              border: Border.all(
                color: badgeColor.withValues(alpha: 0.4),
                width: 2,
              ),
            ),
            child: Icon(
              achievedIndex >= 0
                  ? _icons[achievedIndex]
                  : Icons.emoji_events_outlined,
              size: 58,
              color: badgeColor,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            title,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            achievedIndex >= 0
                ? l10n.dailyRewardsAchievementUnlocked(
                    _milestones[achievedIndex],
                  )
                : l10n.dailyRewardsAchievementStartingDescription,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          if (hasNext) ...[
            const SizedBox(height: AppSpacing.xl),
            Row(
              children: [
                Icon(
                  _icons[nextIndex],
                  color: rewardColors[nextIndex],
                  size: 26,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    _achievementTitle(l10n, nextIndex),
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  '$completedDays / $nextMilestone',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.full),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 7,
                color: rewardColors[nextIndex],
                backgroundColor: rewardColors[nextIndex].withValues(
                  alpha: 0.15,
                ),
              ),
            ),
          ] else ...[
            const SizedBox(height: AppSpacing.lg),
            Text(
              l10n.dailyRewardsAllAchievementsUnlocked,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.lightbulb_outline_rounded,
                size: 17,
                color: colors.onSurfaceVariant,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  l10n.dailyRewardsAchievementHint,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _achievementTitle(AppLocalizations l10n, int index) {
    switch (index) {
      case 0:
        return l10n.dailyRewardsAchievementFirstStep;
      case 1:
        return l10n.dailyRewardsAchievementConsistency;
      case 2:
        return l10n.dailyRewardsAchievementDedicated;
      case 3:
        return l10n.dailyRewardsAchievementUnstoppable;
      default:
        return l10n.dailyRewardsAchievementCentury;
    }
  }
}

class _OverallStatistics extends StatelessWidget {
  const _OverallStatistics({
    required this.totalCompleted,
    required this.successRate,
    required this.currentStreak,
    required this.completedDays,
    required this.l10n,
  });

  final int totalCompleted;
  final double successRate;
  final int currentStreak;
  final int completedDays;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final appColors = theme.extension<AppThemeExtension>()!;

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: AppSpacing.sm,
      mainAxisSpacing: AppSpacing.sm,
      childAspectRatio: 1.45,
      children: [
        _RewardStatTile(
          icon: Icons.check_circle_outline_rounded,
          color: appColors.calendarCompleted,
          value: totalCompleted.toString(),
          label: l10n.dailyRewardsCompletedHabits,
        ),
        _RewardStatTile(
          icon: Icons.track_changes_rounded,
          color: colors.primary,
          value: '${(successRate * 100).round()}%',
          label: l10n.dailyRewardsSuccessRate,
        ),
        _RewardStatTile(
          icon: Icons.local_fire_department_rounded,
          color: appColors.rewardBronze,
          value: currentStreak.toString(),
          label: l10n.dailyRewardsCurrentStreak,
        ),
        _RewardStatTile(
          icon: Icons.calendar_month_rounded,
          color: colors.tertiary,
          value: completedDays.toString(),
          label: l10n.dailyRewardsFullyCompletedDays,
        ),
      ],
    );
  }
}

class _RewardStatTile extends StatelessWidget {
  const _RewardStatTile({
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
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: AppSpacing.sm),
          Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: AppSpacing.xs / 2),
          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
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
    final appColors = Theme.of(context).extension<AppThemeExtension>()!;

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
            ),
            if (selectedDate != null) ...[
              const SizedBox(height: AppSpacing.lg),
              _SelectedDayProgress(
                date: selectedDate!,
                reward: rewardMap[dateKeyof(selectedDate!)],
                l10n: l10n,
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            Wrap(
              spacing: AppSpacing.lg,
              runSpacing: AppSpacing.sm,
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
    final theme = Theme.of(context);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: AppSpacing.sm / 2),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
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
        ? reward!.completionRate.clamp(0.0, 1.0).toDouble()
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
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadius.md),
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
          const SizedBox(height: AppSpacing.md),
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
            const SizedBox(height: AppSpacing.sm),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.full),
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
