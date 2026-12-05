import '../../core/network/api_client.dart';
import '../models/communication.dart';
import '../models/enums.dart';
import 'notification_repository.dart';

/// `.NET` ASP.NET Core API v2.4 implementation of [NotificationRepository].
final class ApiNotificationRepository implements NotificationRepository {
  ApiNotificationRepository(this._client);

  final ApiClient _client;

  @override
  Future<List<AppNotification>> getNotifications({
    NotificationCategory? category,
  }) {
    return _client.get<List<AppNotification>>(
      '/owner/notifications',
      queryParameters: {
        if (category != null) 'category': category.name,
      },
      parser: (data) {
        final rawList = data is List
            ? data
            : (data as Map<String, dynamic>)['items'] as List<dynamic>? ??
                  const [];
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
      '/owner/notifications/$notificationId/read',
      parser: (data) => AppNotification.fromJson(data as Map<String, dynamic>),
    );
  }

  @override
  Future<void> markAllAsRead() {
    return _client.post<void>(
      '/owner/notifications/read-all',
      parser: (_) {},
    );
  }
}
