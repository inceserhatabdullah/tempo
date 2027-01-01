import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('tr'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Tempo'**
  String get appTitle;

  /// No description provided for @homeEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'No habits for today'**
  String get homeEmptyMessage;

  /// No description provided for @moreHabits.
  ///
  /// In en, this message translates to:
  /// **'More habits'**
  String get moreHabits;

  /// No description provided for @addHabitTitle.
  ///
  /// In en, this message translates to:
  /// **'New habit'**
  String get addHabitTitle;

  /// No description provided for @addPlanTitle.
  ///
  /// In en, this message translates to:
  /// **'New plan'**
  String get addPlanTitle;

  /// No description provided for @habitNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Habit name'**
  String get habitNameLabel;

  /// No description provided for @saveButton.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveButton;

  /// No description provided for @templateReadBook.
  ///
  /// In en, this message translates to:
  /// **'Read a book'**
  String get templateReadBook;

  /// No description provided for @templateDrinkWater.
  ///
  /// In en, this message translates to:
  /// **'Drink water'**
  String get templateDrinkWater;

  /// No description provided for @templateExercise.
  ///
  /// In en, this message translates to:
  /// **'Exercise'**
  String get templateExercise;

  /// No description provided for @templateWalk.
  ///
  /// In en, this message translates to:
  /// **'Take a walk'**
  String get templateWalk;

  /// No description provided for @templateMeditate.
  ///
  /// In en, this message translates to:
  /// **'Meditate'**
  String get templateMeditate;

  /// No description provided for @templateSleepEarly.
  ///
  /// In en, this message translates to:
  /// **'Sleep early'**
  String get templateSleepEarly;

  /// No description provided for @templateforeignLanguage.
  ///
  /// In en, this message translates to:
  /// **'foreign a language'**
  String get templateforeignLanguage;

  /// No description provided for @templateJournal.
  ///
  /// In en, this message translates to:
  /// **'Write a journal'**
  String get templateJournal;

  /// No description provided for @templateWakeUpEarly.
  ///
  /// In en, this message translates to:
  /// **'Wake up early'**
  String get templateWakeUpEarly;

  /// No description provided for @templateLimitScreenTime.
  ///
  /// In en, this message translates to:
  /// **'Limit screen time'**
  String get templateLimitScreenTime;

  /// No description provided for @templateBalancedNutrition.
  ///
  /// In en, this message translates to:
  /// **'Eat a balanced diet'**
  String get templateBalancedNutrition;

  /// No description provided for @reminderTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'Complete by'**
  String get reminderTimeLabel;

  /// No description provided for @planDurationCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get planDurationCustom;

  /// No description provided for @planReminderCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get planReminderCustom;

  /// No description provided for @planWeeklyView.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get planWeeklyView;

  /// No description provided for @planMonthlyView.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get planMonthlyView;

  /// No description provided for @durationHoursMinutes.
  ///
  /// In en, this message translates to:
  /// **'{hours} hr {minutes} min'**
  String durationHoursMinutes(int hours, int minutes);

  /// No description provided for @durationHoursOnly.
  ///
  /// In en, this message translates to:
  /// **'{hours} hr'**
  String durationHoursOnly(int hours);

  /// No description provided for @durationMinutesOnly.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String durationMinutesOnly(int minutes);

  /// No description provided for @durationApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get durationApply;

  /// No description provided for @durationBefore.
  ///
  /// In en, this message translates to:
  /// **'{duration} before'**
  String durationBefore(String duration);

  /// No description provided for @planAllDay.
  ///
  /// In en, this message translates to:
  /// **'All day'**
  String get planAllDay;

  /// No description provided for @planAdd.
  ///
  /// In en, this message translates to:
  /// **'Add plan'**
  String get planAdd;

  /// No description provided for @planTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get planTitleLabel;

  /// No description provided for @planNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get planNoteLabel;

  /// No description provided for @planPickTime.
  ///
  /// In en, this message translates to:
  /// **'Pick a time'**
  String get planPickTime;

  /// No description provided for @planDurationLabel.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get planDurationLabel;

  /// No description provided for @planReminderLabel.
  ///
  /// In en, this message translates to:
  /// **'Reminder'**
  String get planReminderLabel;

  /// No description provided for @planReminderOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get planReminderOff;

  /// No description provided for @planReminderAtStart.
  ///
  /// In en, this message translates to:
  /// **'At start'**
  String get planReminderAtStart;

  /// No description provided for @planMinutesBefore.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min before'**
  String planMinutesBefore(int minutes);

  /// No description provided for @planMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String planMinutes(int minutes);

  /// No description provided for @planSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get planSave;

  /// No description provided for @navHabits.
  ///
  /// In en, this message translates to:
  /// **'Habits'**
  String get navHabits;

  /// No description provided for @navPlan.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get navPlan;

  /// No description provided for @planEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit plan'**
  String get planEdit;

  /// No description provided for @planDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get planDelete;

  /// No description provided for @planDeleted.
  ///
  /// In en, this message translates to:
  /// **'Plan deleted'**
  String get planDeleted;

  /// No description provided for @habitDeleted.
  ///
  /// In en, this message translates to:
  /// **'Habit deleted'**
  String get habitDeleted;

  /// No description provided for @habitUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get habitUndo;

  /// No description provided for @planUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get planUndo;

  /// No description provided for @planClearTime.
  ///
  /// In en, this message translates to:
  /// **'Remove time'**
  String get planClearTime;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get errorGeneric;

  /// No description provided for @planMarkDone.
  ///
  /// In en, this message translates to:
  /// **'Mark as done'**
  String get planMarkDone;

  /// No description provided for @planMarkUndone.
  ///
  /// In en, this message translates to:
  /// **'Mark as not done'**
  String get planMarkUndone;

  /// No description provided for @habitDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get habitDelete;

  /// No description provided for @habitCompleted.
  ///
  /// In en, this message translates to:
  /// **'Habit is completed'**
  String get habitCompleted;

  /// No description provided for @habitNotCompleted.
  ///
  /// In en, this message translates to:
  /// **'Habit is not completed'**
  String get habitNotCompleted;

  /// No description provided for @habitDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this habit?'**
  String get habitDeleteConfirmTitle;

  /// No description provided for @habitDeleteConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'It will be removed from your list. Your past progress is kept.'**
  String get habitDeleteConfirmMessage;

  /// No description provided for @planDeleteConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this plan? You can undo this action.'**
  String get planDeleteConfirmMessage;

  /// No description provided for @cancelButton.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelButton;

  /// No description provided for @editHabitTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit habit'**
  String get editHabitTitle;

  /// No description provided for @previousDayTooltip.
  ///
  /// In en, this message translates to:
  /// **'Previous day'**
  String get previousDayTooltip;

  /// No description provided for @nextDayTooltip.
  ///
  /// In en, this message translates to:
  /// **'Next day'**
  String get nextDayTooltip;

  /// No description provided for @pastDayEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'No habits on this day'**
  String get pastDayEmptyMessage;

  /// No description provided for @planEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'No plans for today'**
  String get planEmptyMessage;

  /// No description provided for @dailyRewardsAchievementStarting.
  ///
  /// In en, this message translates to:
  /// **'Your journey begins'**
  String get dailyRewardsAchievementStarting;

  /// No description provided for @dailyRewardsAchievementStartingDescription.
  ///
  /// In en, this message translates to:
  /// **'Complete your habits to earn your first achievement.'**
  String get dailyRewardsAchievementStartingDescription;

  /// No description provided for @dailyRewardsAchievementUnlocked.
  ///
  /// In en, this message translates to:
  /// **'Unlocked after {days} fully completed days'**
  String dailyRewardsAchievementUnlocked(int days);

  /// No description provided for @dailyRewardsAchievementHint.
  ///
  /// In en, this message translates to:
  /// **'Complete all your planned habits in a day to unlock achievements. The more fully completed days you collect, the more achievements you unlock.'**
  String get dailyRewardsAchievementHint;

  /// No description provided for @dailyRewardsAchievementFirstStep.
  ///
  /// In en, this message translates to:
  /// **'First Step'**
  String get dailyRewardsAchievementFirstStep;

  /// No description provided for @dailyRewardsAchievementConsistency.
  ///
  /// In en, this message translates to:
  /// **'Consistency'**
  String get dailyRewardsAchievementConsistency;

  /// No description provided for @dailyRewardsAchievementDedicated.
  ///
  /// In en, this message translates to:
  /// **'Dedicated'**
  String get dailyRewardsAchievementDedicated;

  /// No description provided for @dailyRewardsAchievementUnstoppable.
  ///
  /// In en, this message translates to:
  /// **'Unstoppable'**
  String get dailyRewardsAchievementUnstoppable;

  /// No description provided for @dailyRewardsAchievementCentury.
  ///
  /// In en, this message translates to:
  /// **'Century Club'**
  String get dailyRewardsAchievementCentury;

  /// No description provided for @dailyRewardsAllAchievementsUnlocked.
  ///
  /// In en, this message translates to:
  /// **'All achievements unlocked!'**
  String get dailyRewardsAllAchievementsUnlocked;

  /// No description provided for @dailyRewardsOverallPerformance.
  ///
  /// In en, this message translates to:
  /// **'Overall performance'**
  String get dailyRewardsOverallPerformance;

  /// No description provided for @dailyRewardsCompletedHabits.
  ///
  /// In en, this message translates to:
  /// **'Completed habits'**
  String get dailyRewardsCompletedHabits;

  /// No description provided for @dailyRewardsSuccessRate.
  ///
  /// In en, this message translates to:
  /// **'Success rate'**
  String get dailyRewardsSuccessRate;

  /// No description provided for @dailyRewardsCurrentStreak.
  ///
  /// In en, this message translates to:
  /// **'Current streak'**
  String get dailyRewardsCurrentStreak;

  /// No description provided for @dailyRewardsFullyCompletedDays.
  ///
  /// In en, this message translates to:
  /// **'Fully completed days'**
  String get dailyRewardsFullyCompletedDays;

  /// No description provided for @dailyRewardsMonthlyHistory.
  ///
  /// In en, this message translates to:
  /// **'Monthly history'**
  String get dailyRewardsMonthlyHistory;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @languageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageLabel;

  /// No description provided for @themeLabel.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get themeLabel;

  /// No description provided for @systemOption.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get systemOption;

  /// No description provided for @lightThemeOption.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get lightThemeOption;

  /// No description provided for @darkThemeOption.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get darkThemeOption;

  /// No description provided for @turkishLanguageName.
  ///
  /// In en, this message translates to:
  /// **'Turkish'**
  String get turkishLanguageName;

  /// No description provided for @englishLanguageName.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get englishLanguageName;

  /// No description provided for @notificationsLabel.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsLabel;

  /// No description provided for @notificationsDescription.
  ///
  /// In en, this message translates to:
  /// **'Reminders for habits and plans'**
  String get notificationsDescription;

  /// No description provided for @notificationsPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Notification permission was denied. You can allow it in your device settings.'**
  String get notificationsPermissionDenied;

  /// No description provided for @habitReminderChannelName.
  ///
  /// In en, this message translates to:
  /// **'Habit reminders'**
  String get habitReminderChannelName;

  /// No description provided for @habitReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Habit reminder'**
  String get habitReminderTitle;

  /// No description provided for @habitReminderBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 habit is waiting for you} other{{count} habits are waiting for you}}'**
  String habitReminderBody(int count);

  /// No description provided for @planReminderChannelName.
  ///
  /// In en, this message translates to:
  /// **'Plan reminders'**
  String get planReminderChannelName;

  /// No description provided for @planReminderBody.
  ///
  /// In en, this message translates to:
  /// **'Your plan is coming up'**
  String get planReminderBody;

  /// No description provided for @notificationsScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsScreenTitle;

  /// No description provided for @notificationsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet'**
  String get notificationsEmpty;

  /// No description provided for @markAllAsRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all as read'**
  String get markAllAsRead;

  /// No description provided for @notificationsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTooltip;

  /// No description provided for @notificationHabitText.
  ///
  /// In en, this message translates to:
  /// **'Don\'t forget: {title}'**
  String notificationHabitText(String title);

  /// No description provided for @notificationPlanText.
  ///
  /// In en, this message translates to:
  /// **'Coming up: {title}'**
  String notificationPlanText(String title);

  /// No description provided for @notificationSourceMissing.
  ///
  /// In en, this message translates to:
  /// **'This item no longer exists'**
  String get notificationSourceMissing;

  /// No description provided for @notificationFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get notificationFilterAll;

  /// No description provided for @notificationFilterUnread.
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get notificationFilterUnread;

  /// No description provided for @notificationToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get notificationToday;

  /// No description provided for @notificationYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get notificationYesterday;

  /// No description provided for @notificationEarlier.
  ///
  /// In en, this message translates to:
  /// **'Earlier'**
  String get notificationEarlier;

  /// No description provided for @notificationDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get notificationDelete;

  /// No description provided for @notificationUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get notificationUndo;

  /// No description provided for @notificationDeleted.
  ///
  /// In en, this message translates to:
  /// **'Notification deleted'**
  String get notificationDeleted;

  /// No description provided for @notificationAllDeleted.
  ///
  /// In en, this message translates to:
  /// **'All notifications deleted'**
  String get notificationAllDeleted;

  /// No description provided for @notificationMarkedAllAsRead.
  ///
  /// In en, this message translates to:
  /// **'All notifications marked as read'**
  String get notificationMarkedAllAsRead;

  /// No description provided for @notificationAllDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete all notifications'**
  String get notificationAllDeleteTitle;

  /// No description provided for @notificationAllDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete all notifications?'**
  String get notificationAllDeleteMessage;

  /// No description provided for @notificationDeleteAll.
  ///
  /// In en, this message translates to:
  /// **'Delete all'**
  String get notificationDeleteAll;

  /// No description provided for @notificationAllCount.
  ///
  /// In en, this message translates to:
  /// **'{count} notifications'**
  String notificationAllCount(int count);

  /// No description provided for @notificationRetentionInfo.
  ///
  /// In en, this message translates to:
  /// **'Notifications are kept for 3 days'**
  String get notificationRetentionInfo;

  /// No description provided for @dashboardCurrentStreak.
  ///
  /// In en, this message translates to:
  /// **'Current streak'**
  String get dashboardCurrentStreak;

  /// No description provided for @dashboardLongestStreak.
  ///
  /// In en, this message translates to:
  /// **'Longest streak'**
  String get dashboardLongestStreak;

  /// No description provided for @dashboardDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String dashboardDays(int count);

  /// No description provided for @dashboardCompletedDays.
  ///
  /// In en, this message translates to:
  /// **'Completed days'**
  String get dashboardCompletedDays;

  /// No description provided for @dashboardCompletionRate.
  ///
  /// In en, this message translates to:
  /// **'Completion rate'**
  String get dashboardCompletionRate;

  /// No description provided for @dashboardProgress.
  ///
  /// In en, this message translates to:
  /// **'Your progress'**
  String get dashboardProgress;

  /// No description provided for @dashboardNextMilestone.
  ///
  /// In en, this message translates to:
  /// **'{count}-day milestone'**
  String dashboardNextMilestone(int count);

  /// No description provided for @dashboardWeeklyFrequency.
  ///
  /// In en, this message translates to:
  /// **'Weekly frequency'**
  String get dashboardWeeklyFrequency;

  /// No description provided for @dashboardThisWeek.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get dashboardThisWeek;

  /// No description provided for @dashboardThisYear.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get dashboardThisYear;

  /// No description provided for @dashboardThisMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get dashboardThisMonthly;

  /// No description provided for @dashboardStreakHistory.
  ///
  /// In en, this message translates to:
  /// **'Streak history'**
  String get dashboardStreakHistory;

  /// No description provided for @dashboardNoData.
  ///
  /// In en, this message translates to:
  /// **'No progress data yet'**
  String get dashboardNoData;

  /// No description provided for @dailyRewardsTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily Progress'**
  String get dailyRewardsTitle;

  /// No description provided for @dailyRewardsToday.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Progress'**
  String get dailyRewardsToday;

  /// No description provided for @dailyRewardsHistory.
  ///
  /// In en, this message translates to:
  /// **'Progress History'**
  String get dailyRewardsHistory;

  /// No description provided for @dailyRewardsNoPlan.
  ///
  /// In en, this message translates to:
  /// **'No habits planned today'**
  String get dailyRewardsNoPlan;

  /// No description provided for @dailyRewardsNoPlanDescription.
  ///
  /// In en, this message translates to:
  /// **'You have no habits scheduled to complete today.'**
  String get dailyRewardsNoPlanDescription;

  /// No description provided for @dailyRewardsCompletion.
  ///
  /// In en, this message translates to:
  /// **'{completed} / {planned} habits completed'**
  String dailyRewardsCompletion(int completed, int planned);

  /// No description provided for @dailyRewardsEmptyHistory.
  ///
  /// In en, this message translates to:
  /// **'You have no progress history yet.'**
  String get dailyRewardsEmptyHistory;

  /// No description provided for @dailyRewardsLoadError.
  ///
  /// In en, this message translates to:
  /// **'An error occurred while loading progress.'**
  String get dailyRewardsLoadError;

  /// No description provided for @dailyRewardsWeeklyOverview.
  ///
  /// In en, this message translates to:
  /// **'Last 7 Days Progress'**
  String get dailyRewardsWeeklyOverview;

  /// No description provided for @dailyRewardsMonthlySummary.
  ///
  /// In en, this message translates to:
  /// **'Your progress this month'**
  String get dailyRewardsMonthlySummary;

  /// No description provided for @dailyRewardsCompletedDays.
  ///
  /// In en, this message translates to:
  /// **'{count} successful days'**
  String dailyRewardsCompletedDays(int count);

  /// No description provided for @dailyRewardsProgressDays.
  ///
  /// In en, this message translates to:
  /// **'{count} days with progress'**
  String dailyRewardsProgressDays(int count);

  /// No description provided for @dailyProgressComplete.
  ///
  /// In en, this message translates to:
  /// **'Daily goal completed!'**
  String get dailyProgressComplete;

  /// No description provided for @dailyProgressNotStarted.
  ///
  /// In en, this message translates to:
  /// **'Not started yet'**
  String get dailyProgressNotStarted;

  /// No description provided for @dailyProgressInProgress.
  ///
  /// In en, this message translates to:
  /// **'Good progress'**
  String get dailyProgressInProgress;

  /// No description provided for @dailyRewardCelebrationButton.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get dailyRewardCelebrationButton;

  /// No description provided for @dailyRewardCelebrationTitle.
  ///
  /// In en, this message translates to:
  /// **'All habits completed!'**
  String get dailyRewardCelebrationTitle;

  /// No description provided for @dailyRewardCelebrationMessage.
  ///
  /// In en, this message translates to:
  /// **'You completed all your habits today. Great job!'**
  String get dailyRewardCelebrationMessage;

  /// No description provided for @homeGreetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning,'**
  String get homeGreetingMorning;

  /// No description provided for @homeGreetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon,'**
  String get homeGreetingAfternoon;

  /// No description provided for @homeGreetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening,'**
  String get homeGreetingEvening;

  /// No description provided for @homeHeadline.
  ///
  /// In en, this message translates to:
  /// **'Keep the tempo!'**
  String get homeHeadline;

  /// No description provided for @homeDailyGoalLabel.
  ///
  /// In en, this message translates to:
  /// **'DAILY GOAL'**
  String get homeDailyGoalLabel;

  /// No description provided for @homeDayStreak.
  ///
  /// In en, this message translates to:
  /// **'Day streak'**
  String get homeDayStreak;

  /// No description provided for @homeThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get homeThisWeek;

  /// No description provided for @homeTotalBadges.
  ///
  /// In en, this message translates to:
  /// **'Total badges'**
  String get homeTotalBadges;

  /// No description provided for @homeEditOrder.
  ///
  /// In en, this message translates to:
  /// **'Edit order'**
  String get homeEditOrder;

  /// No description provided for @homeMotivationTitle.
  ///
  /// In en, this message translates to:
  /// **'Small steps every day'**
  String get homeMotivationTitle;

  /// No description provided for @homeMotivationDescription.
  ///
  /// In en, this message translates to:
  /// **'Lead to big changes.'**
  String get homeMotivationDescription;

  /// No description provided for @dailyProgressNotStartedMessage.
  ///
  /// In en, this message translates to:
  /// **'Every small step counts. Pick a habit and get started!'**
  String get dailyProgressNotStartedMessage;

  /// No description provided for @dailyProgressInProgressMessage.
  ///
  /// In en, this message translates to:
  /// **'You\'re making progress. Keep going and complete your goals!'**
  String get dailyProgressInProgressMessage;

  /// No description provided for @notificationMarkAsRead.
  ///
  /// In en, this message translates to:
  /// **'Mark as read'**
  String get notificationMarkAsRead;

  /// No description provided for @notificationMarkAsUnread.
  ///
  /// In en, this message translates to:
  /// **'Mark as unread'**
  String get notificationMarkAsUnread;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
