import 'package:tempo/enums/notification_type.dart';

class NotificationCandidate {
  const NotificationCandidate({
    required this.type,
    required this.sourceId,
    required this.dateKey,
  });

  final NotificationType type;
  final String sourceId;
  final String dateKey;
}
