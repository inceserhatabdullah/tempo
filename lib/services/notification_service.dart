import 'dart:async';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:tempo/models/habit_reminder.dart';
import 'package:tempo/models/plan_reminder.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// Wraps the local notification plugin.
class NotificationService {
  static const _habitReminderIdLimit = 100;
  static const _planReminderIdStart = 1000;
  static const _maxPlanReminders = 40;
  static const _openNotificationsPayload = 'open_notifications';

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  Future<void> _queue = Future.value();

  Future<void> Function()? onNotificationTap;

  bool _pendingNotificationTap = false;

  bool consumePendingNotificationTap() {
    final pending = _pendingNotificationTap;
    _pendingNotificationTap = false;
    return pending;
  }

  Future<void> _handleNotificationResponse(
    NotificationResponse response,
  ) async {
    if (response.payload != _openNotificationsPayload) return;

    final callback = onNotificationTap;

    if (callback == null) {
      _pendingNotificationTap = true;
      return;
    }

    await callback();
  }

  Future<void> initialize() async {
    tz_data.initializeTimeZones();

    final timeZone = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(timeZone.identifier));

    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    );

    await _plugin.initialize(
      settings: settings,
      onDidReceiveNotificationResponse: (response) {
        unawaited(_handleNotificationResponse(response));
      },
    );

    // Handles a notification tap that launched the terminated app.
    final launchDetails = await _plugin.getNotificationAppLaunchDetails();

    if (launchDetails?.didNotificationLaunchApp == true &&
        launchDetails?.notificationResponse?.payload ==
            _openNotificationsPayload) {
      _pendingNotificationTap = true;
    }
  }

  /// Returns true if the user allows notifications.
  Future<bool> requestPermission() async {
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    if (android != null) {
      return await android.requestNotificationsPermission() ?? false;
    }

    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();

    return await ios?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        ) ??
        false;
  }

  Future<void> _replaceHabitReminders({
    required List<HabitReminder> reminders,
    required String channelName,
    required ({String title, String body}) Function(HabitReminder) textFor,
  }) async {
    await _cancelHabitReminders();

    final details = NotificationDetails(
      android: AndroidNotificationDetails('habit_reminders', channelName),
      iOS: const DarwinNotificationDetails(),
    );

    for (final (index, reminder)
        in reminders.take(_habitReminderIdLimit).indexed) {
      final (:title, :body) = textFor(reminder);

      await _plugin.zonedSchedule(
        id: index,
        title: title,
        body: body,
        scheduledDate: tz.TZDateTime.from(reminder.scheduledAt, tz.local),
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: _openNotificationsPayload,
      );
    }
  }

  Future<void> _cancelHabitReminders() async {
    final pending = await _plugin.pendingNotificationRequests();

    for (final request in pending) {
      if (request.id >= 0 && request.id < _habitReminderIdLimit) {
        await _plugin.cancel(id: request.id);
      }
    }
  }

  Future<void> scheduleHabitReminders({
    required List<HabitReminder> reminders,
    required String channelName,
    required ({String title, String body}) Function(HabitReminder) textFor,
  }) {
    return _queue = _queue
        .catchError((_) {})
        .then(
          (_) => _replaceHabitReminders(
            reminders: reminders,
            channelName: channelName,
            textFor: textFor,
          ),
        );
  }

  Future<void> schedulePlanReminders({
    required List<PlanReminder> reminders,
    required String channelName,
    required String body,
  }) {
    return _queue = _queue
        .catchError((_) {})
        .then(
          (_) => _replacePlanReminders(
            reminders: reminders,
            channelName: channelName,
            body: body,
          ),
        );
  }

  Future<void> _replacePlanReminders({
    required List<PlanReminder> reminders,
    required String channelName,
    required String body,
  }) async {
    final pending = await _plugin.pendingNotificationRequests();

    for (final request in pending) {
      final id = request.id;
      if (id >= _planReminderIdStart &&
          id < _planReminderIdStart + _maxPlanReminders) {
        await _plugin.cancel(id: id);
      }
    }

    final details = NotificationDetails(
      android: AndroidNotificationDetails('plan_reminders', channelName),
      iOS: const DarwinNotificationDetails(),
    );

    for (final (index, reminder) in reminders.take(_maxPlanReminders).indexed) {
      await _plugin.zonedSchedule(
        id: _planReminderIdStart + index,
        title: reminder.title,
        body: body,
        scheduledDate: tz.TZDateTime.from(reminder.scheduledAt, tz.local),
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: _openNotificationsPayload,
      );
    }
  }
}
