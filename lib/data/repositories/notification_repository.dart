import '../models/communication.dart';
import '../models/enums.dart';

/// Contract for Owner notification inbox and read tracking (`OWN-SCR-032`).
abstract interface class NotificationRepository {
  Future<List<AppNotification>> getNotifications({
    NotificationCategory? category,
  });

  Future<AppNotification> markAsRead(String notificationId);

  Future<void> markAllAsRead();
}
