import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tempo/functions/date_key.dart';
import 'package:tempo/l10n/app_localizations.dart';
import 'package:tempo/providers/habit_providers.dart';
import 'package:tempo/providers/settings_providers.dart';
import 'package:tempo/services/habit_reminder_planner.dart';

final habitReminderSyncProvider = FutureProvider<void>((ref) async {
  final settings = ref.watch(settingsProvider);
  final now = DateTime.now();
  final habits = ref.watch(activeHabitsProvider).value;
  final todayLogs = ref.watch(habitLogsForDateProvider(dateKeyof(now))).value;

  if (habits == null || todayLogs == null) return;

  final languageCode =
      settings.localeCode ?? PlatformDispatcher.instance.locale.languageCode;
  final localizations = lookupAppLocalizations(
    Locale(languageCode == 'tr' ? 'tr' : 'en'),
  );

  final reminders = settings.notificationsEnabled
      ? const HabitReminderPlanner().plan(
          habits: habits,
          completedTodayHabitIds: {for (final log in todayLogs) log.habitId},
          datetime: now,
        )
      : const HabitReminderPlanner(daysAhead: 0)
            .plan(habits: [], completedTodayHabitIds: const {}, datetime: now);

  await ref
      .read(notificationServiceProvider)
      .scheduleHabitReminders(
        reminders: reminders,
        channelName: localizations.habitReminderChannelName,
        textFor: (reminder) => (
          body: localizations.habitReminderBody(reminder.habits.length),
          title: localizations.habitReminderTitle,
        ),
      );
});
