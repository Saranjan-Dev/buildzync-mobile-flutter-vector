import '../../core/network/api_client.dart';
import '../models/communication.dart';
import '../models/enums.dart';
import 'notification_repository.dart';

/// Live `.NET` ASP.NET Core Web API implementation of [NotificationRepository].
final class ApiNotificationRepository implements NotificationRepository {
  ApiNotificationRepository(this._client);

  final ApiClient _client;

  @override
  Future<List<AppNotification>> getNotifications({
    NotificationCategory? category,
  }) {
    return _client.get<List<AppNotification>>(
      '/notifications',
      queryParameters: {
        if (category != null) 'category': category.toBackendQueryValue(),
      },
      parser: (data) {
        final rawList = data is List
            ? data
            : (data is Map<String, dynamic>
                  ? data['items'] as List<dynamic>? ?? const []
                  : const []);
        return rawList
            .whereType<Map<String, dynamic>>()
            .map(AppNotification.fromJson)
            .toList(growable: false);
      },
    );
  }

  @override
  Future<AppNotification> markAsRead(String notificationId) {
    return _client.post<AppNotification>(
      '/notifications/$notificationId/read',
      parser: (data) {
        if (data is Map<String, dynamic> && data.containsKey('title')) {
          return AppNotification.fromJson(data);
        }
        return AppNotification(
          id: notificationId,
          title: '',
          message: '',
          category: NotificationCategory.progress,
          targetRoute: '',
          timestamp: DateTime.now().toUtc(),
          isRead: true,
        );
      },
    );
  }

  @override
  Future<void> markAllAsRead() {
    return _client.post<void>(
      '/notifications/read-all',
      parser: (_) {},
    );
  }
}
