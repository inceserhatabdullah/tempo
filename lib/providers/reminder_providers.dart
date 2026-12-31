import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tempo/functions/date_key.dart';
import 'package:tempo/l10n/app_localizations.dart';
import 'package:tempo/models/app_settings.dart';
import 'package:tempo/models/habit_reminder.dart';
import 'package:tempo/models/plan_reminder.dart';
import 'package:tempo/providers/habit_providers.dart';
import 'package:tempo/providers/notification_providers.dart';
import 'package:tempo/providers/plan_providers.dart';
import 'package:tempo/providers/settings_providers.dart';
import 'package:tempo/services/habit_reminder_planner.dart';
import 'package:tempo/services/plan_reminder_planner.dart';

final habitReminderSyncProvider = FutureProvider<void>((ref) async {
  final lifecycleListener = AppLifecycleListener(onResume: ref.invalidateSelf);
  ref.onDispose(lifecycleListener.dispose);

  final settings = ref.watch(settingsProvider);
  final now = DateTime.now();
  final habits = ref.watch(activeHabitsProvider).value;
  final todayLogs = ref.watch(habitLogsForDateProvider(dateKeyof(now))).value;

  if (habits == null || todayLogs == null) return;

  final localizations = _lookupLocalizations(settings);

  final reminders = settings.notificationsEnabled
      ? const HabitReminderPlanner().plan(
          habits: habits,
          completedTodayHabitIds: {for (final log in todayLogs) log.habitId},
          datetime: now,
        )
      : const <HabitReminder>[];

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

AppLocalizations _lookupLocalizations(AppSettings settings) {
  final languageCode =
      settings.localeCode ?? PlatformDispatcher.instance.locale.languageCode;

  return lookupAppLocalizations(Locale(languageCode == 'tr' ? 'tr' : 'en'));
}

final planReminderSyncProvider = FutureProvider<void>((ref) async {
  final lifecyleListener = AppLifecycleListener(
    onResume: () => ref.invalidate(upcomingPlansProvider),
  );
  ref.onDispose(lifecyleListener.dispose);

  final settings = ref.watch(settingsProvider);
  final plans = ref.watch(upcomingPlansProvider).value;

  if (plans == null) return;

  final localizations = _lookupLocalizations(settings);
  final reminders = settings.notificationsEnabled
      ? const PlanReminderPlanner().plan(plans: plans, now: DateTime.now())
      : const <PlanReminder>[];

  await ref
      .read(notificationServiceProvider)
      .schedulePlanReminders(
        reminders: reminders,
        channelName: localizations.planReminderChannelName,
        body: localizations.planReminderBody,
      );
});
