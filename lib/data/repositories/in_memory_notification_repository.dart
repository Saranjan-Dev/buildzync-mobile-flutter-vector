import '../models/communication.dart';
import '../models/enums.dart';
import 'in_memory_owner_store.dart';
import 'notification_repository.dart';

/// Swappable in-memory [NotificationRepository] backed by [InMemoryOwnerStore].
final class InMemoryNotificationRepository implements NotificationRepository {
  InMemoryNotificationRepository(this._store);

  final InMemoryOwnerStore _store;

  @override
  Future<List<AppNotification>> getNotifications({
    NotificationCategory? category,
  }) async {
    await _store.delay();
    final items = category == null
        ? _store.notifications
        : _store.notifications.where((n) => n.category == category);
    final sorted = items.toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return sorted;
  }

  @override
  Future<AppNotification> markAsRead(String notificationId) async {
    await _store.delay();
    final idx = _store.notifications.indexWhere((n) => n.id == notificationId);
    if (idx < 0) {
      throw StateError('Notification $notificationId not found.');
    }
    final updated = _store.notifications[idx].copyWith(isRead: true);
    _store.notifications[idx] = updated;
    return updated;
  }

  @override
  Future<void> markAllAsRead() async {
    await _store.delay();
    for (var i = 0; i < _store.notifications.length; i++) {
      _store.notifications[i] = _store.notifications[i].copyWith(isRead: true);
    }
  }
}
