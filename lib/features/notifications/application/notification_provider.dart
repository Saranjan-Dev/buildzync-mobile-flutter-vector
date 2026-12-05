import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/state/session_provider.dart';
import '../../../data/models/communication.dart';
import '../../../data/models/enums.dart';
import '../../../data/repositories/repository_providers.dart';

final notificationsProvider =
    FutureProvider.family<List<AppNotification>, NotificationCategory?>((
      ref,
      category,
    ) {
      final session = ref.watch(sessionProvider);
      if (!session.isAuthenticated) {
        return Future<List<AppNotification>>.value(const []);
      }
      return ref
          .watch(notificationRepositoryProvider)
          .getNotifications(category: category);
    });

final unreadNotificationsCountProvider = Provider<int>((ref) {
  final session = ref.watch(sessionProvider);
  if (!session.isAuthenticated) return 0;
  final items = ref.watch(notificationsProvider(null)).valueOrNull ?? const [];
  return items.where((n) => !n.isRead).length;
});

final class NotificationActionsNotifier extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<void> markAsRead(String notificationId) async {
    await ref.read(notificationRepositoryProvider).markAsRead(notificationId);
    _invalidateAll();
  }

  Future<void> markAllAsRead() async {
    state = const AsyncLoading();
    try {
      await ref.read(notificationRepositoryProvider).markAllAsRead();
      _invalidateAll();
      state = const AsyncData(null);
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    }
  }

  void _invalidateAll() {
    ref.invalidate(notificationsProvider(null));
    for (final cat in NotificationCategory.values) {
      ref.invalidate(notificationsProvider(cat));
    }
  }
}

final notificationActionsProvider =
    NotifierProvider<NotificationActionsNotifier, AsyncValue<void>>(
      NotificationActionsNotifier.new,
    );
