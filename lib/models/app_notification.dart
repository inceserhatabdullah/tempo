import 'package:tempo/enums/notification_type.dart';

class AppNotification {
  const AppNotification({
    required this.id,
    required this.type,
    required this.sourceId,
    required this.dateKey,
    required this.createdAt,
    this.readAt,
    this.dismissedAt,
  });

  final String id;
  final NotificationType type;
  final String sourceId; // habit.id or planitem.id
  final String dateKey;
  final DateTime createdAt;
  final DateTime? readAt;
  final DateTime? dismissedAt;
}
