import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tempo/functions/date_key.dart';
import 'package:tempo/l10n/app_localizations.dart';
import 'package:tempo/models/habit.dart';
import 'package:tempo/providers/habit_providers.dart';
import 'package:tempo/providers/main_tab.providers.dart';
import 'package:tempo/screens/daily_reward_screen.dart';
import 'package:tempo/widgets/add_habit_sheet.dart';
import 'package:tempo/widgets/habit_list_item.dart';
import 'package:tempo/widgets/habit_path.dart';
import 'package:tempo/widgets/habit_template_title.dart';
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

  List<double> _calculateItemHeights(
    BuildContext context,
    List<Habit> habits,
    double availableWidth,
  ) {
    final theme = Theme.of(context);
    final textScaler = MediaQuery.textScalerOf(context);

    final titleStyle = theme.textTheme.titleMedium?.copyWith(
      fontSize: 16,
      height: 1.3,
      fontWeight: FontWeight.w600,
    );

    // HabitTile ile aynı geometrik ölçüler.
    const nodeSize = 48.0;
    const textGap = 20.0;
    const menuWidth = 28.0;

    // Düğüm konumuna göre kalan metin alanı.
    final textAreaWidth = availableWidth * 0.66 - nodeSize / 2 - textGap - 8;

    final titleWidth = (textAreaWidth - menuWidth).clamp(40.0, double.infinity);

    return habits.map((habit) {
      final painter = TextPainter(
        text: TextSpan(
          text: AppLocalizations.of(context).habitTitle(habit),
          style: titleStyle,
        ),
        textDirection: Directionality.of(context),
        textScaler: textScaler,
      )..layout(maxWidth: titleWidth);

      // Başlık + saat satırı + dikey boşluklar.
      final requiredHeight = painter.height + 53;

      return requiredHeight < 144 ? 144.0 : requiredHeight;
    }).toList();
  }

  Widget _buildDailyProgress(
    BuildContext context, {
    required int completedCount,
    required int totalCount,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final localizations = AppLocalizations.of(context);

    final progress = completedCount / totalCount;
    final percentage = (progress * 100).round();

    final status = completedCount == totalCount
        ? localizations.dailyProgressComplete
        : completedCount == 0
        ? localizations.dailyProgressNotStarted
        : localizations.dailyProgressInProgress;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.outlineVariant.withValues(alpha: .35)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.spa_outlined,
                  color: colors.onPrimaryContainer,
                  size: 21,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  status,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                '$percentage%',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              color: colors.primary,
              backgroundColor: colors.surfaceContainerHighest,
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              '$completedCount/$totalCount',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localizations = AppLocalizations.of(context);
    final theme = Theme.of(context);

    final habitsAsync = ref.watch(allHabitsProvider);
    final pastDate = ref.watch(selectedPastHabitDateProvider);
    final dateNotifier = ref.read(selectedPastHabitDateProvider.notifier);

    final isToday = pastDate == null;
    final now = DateTime.now();
    final selectedDate = pastDate ?? DateTime(now.year, now.month, now.day);
    final selectedKey = dateKeyof(selectedDate);

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: null,
        toolbarHeight: 40,
        actions: [
          IconButton(
            tooltip: AppLocalizations.of(context).dailyRewardsTitle,
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const DailyRewardsScreen(),
                ),
              );
            },
            icon: const Icon(Icons.workspace_premium),
          ),
          const NotificationBellButton(),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: SizedBox(
              height: 52,
              child: Row(
                children: [
                  IconButton(
                    tooltip: localizations.previousDayTooltip,
                    onPressed: () => dateNotifier.shiftDays(-1),
                    icon: const Icon(Icons.chevron_left),
                  ),
                  Expanded(
                    child: Center(
                      child: Text(
                        MaterialLocalizations.of(context)
                            .formatFullDate(selectedDate),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: localizations.nextDayTooltip,
                    onPressed: isToday ? null : () => dateNotifier.shiftDays(1),
                    icon: const Icon(Icons.chevron_right),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: habitsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) =>
                  Center(child: Text(localizations.errorGeneric)),
              data: (habits) {
                final visibleHabits = habits.where((habit) {
                  final selectedDay = DateUtils.dateOnly(selectedDate);
                  final createdDay = DateUtils.dateOnly(habit.createdAt);

                  final archivedDay = habit.archivedAt == null
                      ? null
                      : DateUtils.dateOnly(habit.archivedAt!);

                  final wasCreated = !createdDay.isAfter(selectedDay);

                  final wasNotArchived =
                      archivedDay == null || archivedDay.isAfter(selectedDay);

                  return habit.isActiveOn(selectedDate) &&
                      wasCreated &&
                      wasNotArchived;
                }).toList();

                if (visibleHabits.isEmpty) {
                  return Center(
                    child: Text(
                      isToday
                          ? localizations.homeEmptyMessage
                          : localizations.pastDayEmptyMessage,
                    ),
                  );
                }

                return LayoutBuilder(
                  builder: (context, constraints) {
                    var completedCount = 0;

                    for (final habit in visibleHabits) {
                      final logs =
                          ref
                              .watch(habitLogsForHabitProvider(habit.id))
                              .value ??
                          const [];

                      if (logs.any((log) => log.dateKey == selectedKey)) {
                        completedCount++;
                      }
                    }

                    final itemHeights = _calculateItemHeights(
                      context,
                      visibleHabits,
                      constraints.maxWidth - 24,
                    );

                    return SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(12, 16, 12, 112),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildDailyProgress(
                            context,
                            completedCount: completedCount,
                            totalCount: visibleHabits.length,
                          ),
                          const SizedBox(height: 24),
                          HabitPath(
                            itemCount: visibleHabits.length,
                            itemHeights: itemHeights,
                            itemBuilder: (context, index) {
                              final habit = visibleHabits[index];

                              return HabitListItem(
                                key: ValueKey(habit.id),
                                habit: habit,
                                date: selectedDate,
                                isReadOnly: !isToday,
                                index: index,
                              );
                            },
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: isToday
          ? FloatingActionButton(
              heroTag: 'addHabitButton',
              tooltip: localizations.addHabitTitle,
              onPressed: () => _openAddSheet(context),
              child: const Icon(Icons.add),
            )
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
}
