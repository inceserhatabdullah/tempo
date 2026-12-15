import 'package:drift/drift.dart';
import 'package:tempo/database/app_database.dart';
import 'package:tempo/enums/notification_type.dart';
import 'package:tempo/models/app_notification.dart';

extension AppNotificationRowMapper on AppNotificationRow {
  AppNotification toModel() {
    return AppNotification(
      id: id,
      // The type is stored as text; convert it back to the enum by name.
      type: NotificationType.values.byName(type),
      sourceId: sourceId,
      dateKey: dateKey,
      createdAt: createdAt,
      readAt: readAt,
    );
  }
}

extension AppNotificationModelMapper on AppNotification {
  AppNotificationsTableCompanion toCompanion() {
    return AppNotificationsTableCompanion(
      id: Value(id),
      type: Value(type.name),
      sourceId: Value(sourceId),
      dateKey: Value(dateKey),
      createdAt: Value(createdAt),
      readAt: Value(readAt),
    );
  }
}
