// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Tempo';

  @override
  String get homeEmptyMessage => 'No habits for today';

  @override
  String get moreHabits => 'More habits';

  @override
  String get addHabitTitle => 'New habit';

  @override
  String get addPlanTitle => 'New plan';

  @override
  String get habitNameLabel => 'Habit name';

  @override
  String get saveButton => 'Save';

  @override
  String get templateReadBook => 'Read a book';

  @override
  String get templateDrinkWater => 'Drink water';

  @override
  String get templateExercise => 'Exercise';

  @override
  String get templateWalk => 'Take a walk';

  @override
  String get templateMeditate => 'Meditate';

  @override
  String get templateSleepEarly => 'Sleep early';

  @override
  String get templateforeignLanguage => 'foreign a language';

  @override
  String get templateJournal => 'Write a journal';

  @override
  String get templateWakeUpEarly => 'Wake up early';

  @override
  String get templateLimitScreenTime => 'Limit screen time';

  @override
  String get templateBalancedNutrition => 'Eat a balanced diet';

  @override
  String get reminderTimeLabel => 'Complete by';

  @override
  String get planDurationCustom => 'Custom';

  @override
  String get planReminderCustom => 'Custom';

  @override
  String get planWeeklyView => 'Weekly';

  @override
  String get planMonthlyView => 'Monthly';

  @override
  String durationHoursMinutes(int hours, int minutes) {
    return '$hours hr $minutes min';
  }

  @override
  String durationHoursOnly(int hours) {
    return '$hours hr';
  }

  @override
  String durationMinutesOnly(int minutes) {
    return '$minutes min';
  }

  @override
  String get durationApply => 'Apply';

  @override
  String durationBefore(String duration) {
    return '$duration before';
  }

  @override
  String get planAllDay => 'All day';

  @override
  String get planAdd => 'Add plan';

  @override
  String get planTitleLabel => 'Title';

  @override
  String get planNoteLabel => 'Note (optional)';

  @override
  String get planPickTime => 'Pick a time';

  @override
  String get planDurationLabel => 'Duration';

  @override
  String get planReminderLabel => 'Reminder';

  @override
  String get planReminderOff => 'Off';

  @override
  String get planReminderAtStart => 'At start';

  @override
  String planMinutesBefore(int minutes) {
    return '$minutes min before';
  }

  @override
  String planMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get planSave => 'Save';

  @override
  String get navHabits => 'Habits';

  @override
  String get navPlan => 'Plan';

  @override
  String get planEdit => 'Edit plan';

  @override
  String get planDelete => 'Delete';

  @override
  String get planDeleted => 'Plan deleted';

  @override
  String get habitDeleted => 'Habit deleted';

  @override
  String get habitUndo => 'Undo';

  @override
  String get planUndo => 'Undo';

  @override
  String get planClearTime => 'Remove time';

  @override
  String get errorGeneric => 'Something went wrong';

  @override
  String get planMarkDone => 'Mark as done';

  @override
  String get planMarkUndone => 'Mark as not done';

  @override
  String get habitDelete => 'Delete';

  @override
  String get habitCompleted => 'Habit is completed';

  @override
  String get habitNotCompleted => 'Habit is not completed';

  @override
  String get habitDeleteConfirmTitle => 'Delete this habit?';

  @override
  String get habitDeleteConfirmMessage =>
      'It will be removed from your list. Your past progress is kept.';

  @override
  String get planDeleteConfirmMessage =>
      'Are you sure you want to delete this plan? You can undo this action.';

  @override
  String get cancelButton => 'Cancel';

  @override
  String get editHabitTitle => 'Edit habit';

  @override
  String get previousDayTooltip => 'Previous day';

  @override
  String get nextDayTooltip => 'Next day';

  @override
  String get pastDayEmptyMessage => 'No habits on this day';

  @override
  String get planEmptyMessage => 'No plans for today';

  @override
  String get dailyRewardsAchievementStarting => 'Your journey begins';

  @override
  String get dailyRewardsAchievementStartingDescription =>
      'Complete your habits to earn your first achievement.';

  @override
  String dailyRewardsAchievementUnlocked(int days) {
    return 'Unlocked after $days fully completed days';
  }

  @override
  String get dailyRewardsAchievementHint =>
      'Complete all your planned habits in a day to unlock achievements. The more fully completed days you collect, the more achievements you unlock.';

  @override
  String get dailyRewardsAchievementFirstStep => 'First Step';

  @override
  String get dailyRewardsAchievementConsistency => 'Consistency';

  @override
  String get dailyRewardsAchievementDedicated => 'Dedicated';

  @override
  String get dailyRewardsAchievementUnstoppable => 'Unstoppable';

  @override
  String get dailyRewardsAchievementCentury => 'Century Club';

  @override
  String get dailyRewardsAllAchievementsUnlocked =>
      'All achievements unlocked!';

  @override
  String get dailyRewardsOverallPerformance => 'Overall performance';

  @override
  String get dailyRewardsCompletedHabits => 'Completed habits';

  @override
  String get dailyRewardsSuccessRate => 'Success rate';

  @override
  String get dailyRewardsCurrentStreak => 'Current streak';

  @override
  String get dailyRewardsFullyCompletedDays => 'Fully completed days';

  @override
  String get dailyRewardsMonthlyHistory => 'Monthly history';

  @override
  String get navSettings => 'Settings';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get languageLabel => 'Language';

  @override
  String get themeLabel => 'Theme';

  @override
  String get systemOption => 'System';

  @override
  String get lightThemeOption => 'Light';

  @override
  String get darkThemeOption => 'Dark';

  @override
  String get turkishLanguageName => 'Turkish';

  @override
  String get englishLanguageName => 'English';

  @override
  String get notificationsLabel => 'Notifications';

  @override
  String get notificationsDescription => 'Reminders for habits and plans';

  @override
  String get notificationsPermissionDenied =>
      'Notification permission was denied. You can allow it in your device settings.';

  @override
  String get habitReminderChannelName => 'Habit reminders';

  @override
  String get habitReminderTitle => 'Habit reminder';

  @override
  String habitReminderBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count habits are waiting for you',
      one: '1 habit is waiting for you',
    );
    return '$_temp0';
  }

  @override
  String get planReminderChannelName => 'Plan reminders';

  @override
  String get planReminderBody => 'Your plan is coming up';

  @override
  String get notificationsScreenTitle => 'Notifications';

  @override
  String get notificationsEmpty => 'No notifications yet';

  @override
  String get markAllAsRead => 'Mark all as read';

  @override
  String get notificationsTooltip => 'Notifications';

  @override
  String notificationHabitText(String title) {
    return 'Don\'t forget: $title';
  }

  @override
  String notificationPlanText(String title) {
    return 'Coming up: $title';
  }

  @override
  String get notificationSourceMissing => 'This item no longer exists';

  @override
  String get notificationFilterAll => 'All';

  @override
  String get notificationFilterUnread => 'Unread';

  @override
  String get notificationToday => 'Today';

  @override
  String get notificationYesterday => 'Yesterday';

  @override
  String get notificationEarlier => 'Earlier';

  @override
  String get notificationDelete => 'Delete';

  @override
  String get notificationUndo => 'Undo';

  @override
  String get notificationDeleted => 'Notification deleted';

  @override
  String get notificationAllDeleted => 'All notifications deleted';

  @override
  String get notificationMarkedAllAsRead => 'All notifications marked as read';

  @override
  String get notificationAllDeleteTitle => 'Delete all notifications';

  @override
  String get notificationAllDeleteMessage =>
      'Are you sure you want to delete all notifications?';

  @override
  String get notificationDeleteAll => 'Delete all';

  @override
  String notificationAllCount(int count) {
    return '$count notifications';
  }

  @override
  String get notificationRetentionInfo => 'Notifications are kept for 3 days';

  @override
  String get dashboardCurrentStreak => 'Current streak';

  @override
  String get dashboardLongestStreak => 'Longest streak';

  @override
  String dashboardDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get dashboardCompletedDays => 'Completed days';

  @override
  String get dashboardCompletionRate => 'Completion rate';

  @override
  String get dashboardProgress => 'Your progress';

  @override
  String dashboardNextMilestone(int count) {
    return '$count-day milestone';
  }

  @override
  String get dashboardWeeklyFrequency => 'Weekly frequency';

  @override
  String get dashboardThisWeek => 'Weekly';

  @override
  String get dashboardThisYear => 'Yearly';

  @override
  String get dashboardThisMonthly => 'Monthly';

  @override
  String get dashboardStreakHistory => 'Streak history';

  @override
  String get dashboardNoData => 'No progress data yet';

  @override
  String get dailyRewardsTitle => 'Daily Progress';

  @override
  String get dailyRewardsToday => 'Today\'s Progress';

  @override
  String get dailyRewardsHistory => 'Progress History';

  @override
  String get dailyRewardsNoPlan => 'No habits planned today';

  @override
  String get dailyRewardsNoPlanDescription =>
      'You have no habits scheduled to complete today.';

  @override
  String dailyRewardsCompletion(int completed, int planned) {
    return '$completed / $planned habits completed';
  }

  @override
  String get dailyRewardsEmptyHistory => 'You have no progress history yet.';

  @override
  String get dailyRewardsLoadError =>
      'An error occurred while loading progress.';

  @override
  String get dailyRewardsWeeklyOverview => 'Last 7 Days Progress';

  @override
  String get dailyRewardsMonthlySummary => 'Your progress this month';

  @override
  String dailyRewardsCompletedDays(int count) {
    return '$count successful days';
  }

  @override
  String dailyRewardsProgressDays(int count) {
    return '$count days with progress';
  }

  @override
  String get dailyProgressComplete => 'Daily goal completed!';

  @override
  String get dailyProgressNotStarted => 'Not started yet';

  @override
  String get dailyProgressInProgress => 'Good progress';

  @override
  String get dailyRewardCelebrationButton => 'Done';

  @override
  String get dailyRewardCelebrationTitle => 'All habits completed!';

  @override
  String get dailyRewardCelebrationMessage =>
      'You completed all your habits today. Great job!';

  @override
  String get homeGreetingMorning => 'Good morning,';

  @override
  String get homeGreetingAfternoon => 'Good afternoon,';

  @override
  String get homeGreetingEvening => 'Good evening,';

  @override
  String get homeHeadline => 'Keep the tempo!';

  @override
  String get homeDailyGoalLabel => 'DAILY GOAL';

  @override
  String get homeDayStreak => 'Day streak';

  @override
  String get homeThisWeek => 'This week';

  @override
  String get homeTotalBadges => 'Total badges';

  @override
  String get homeEditOrder => 'Edit order';

  @override
  String get homeMotivationTitle => 'Small steps every day';

  @override
  String get homeMotivationDescription => 'Lead to big changes.';

  @override
  String get dailyProgressNotStartedMessage =>
      'Every small step counts. Pick a habit and get started!';

  @override
  String get dailyProgressInProgressMessage =>
      'You\'re making progress. Keep going and complete your goals!';

  @override
  String get notificationMarkAsRead => 'Mark as read';

  @override
  String get notificationMarkAsUnread => 'Mark as unread';
}
