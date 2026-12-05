import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_routes.dart';
import '../../../core/formatting/formatters.dart';
import '../../../core/state/session_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/communication.dart';
import '../../../data/models/enums.dart';
import '../../../shared/widgets/state_views.dart';
import '../application/notification_provider.dart';

/// `OWN-SCR-032` — Notification Centre (`/notifications`).
class NotificationCentreScreen extends ConsumerStatefulWidget {
  const NotificationCentreScreen({super.key});

  @override
  ConsumerState<NotificationCentreScreen> createState() =>
      _NotificationCentreScreenState();
}

class _NotificationCentreScreenState
    extends ConsumerState<NotificationCentreScreen> {
  NotificationCategory? _selectedCategory;

  Future<void> _handleTap(AppNotification item) async {
    if (!item.isRead) {
      await ref.read(notificationActionsProvider.notifier).markAsRead(item.id);
    }
    if (!mounted) return;
    if (SessionNotifier.isSafeInternalRoute(item.targetRoute)) {
      context.push(item.targetRoute);
    }
  }

  IconData _iconForCategory(NotificationCategory category) {
    return switch (category) {
      NotificationCategory.finance => Icons.payments_outlined,
      NotificationCategory.approvals => Icons.fact_check_outlined,
      NotificationCategory.tender => Icons.gavel_outlined,
      NotificationCategory.progress => Icons.construction_outlined,
      NotificationCategory.handover => Icons.assignment_turned_in_outlined,
      NotificationCategory.announcement => Icons.campaign_outlined,
      NotificationCategory.tasks => Icons.checklist_outlined,
    };
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionProvider);

    if (!session.isAuthenticated) {
      return Scaffold(
        appBar: AppBar(title: const Text('Notification Centre')),
        body: EmptyStateView(
          icon: Icons.notifications_none_rounded,
          title: 'Sign in to view notifications',
          message:
              'Real-time tender, progress, payment, and handover alerts are available to signed-in Project Owners.',
          actionLabel: 'Sign In',
          onAction: () {
            ref
                .read(sessionProvider.notifier)
                .setIntendedRoute(AppRoutes.notifications);
            context.push(AppRoutes.authPath(mode: 'login'));
          },
        ),
      );
    }

    final notificationsAsync = ref.watch(
      notificationsProvider(_selectedCategory),
    );
    final unreadCount = ref.watch(unreadNotificationsCountProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Notification Centre'),
        actions: [
          if (unreadCount > 0)
            TextButton(
              key: const Key('notifications_mark_all_read'),
              onPressed: () => ref
                  .read(notificationActionsProvider.notifier)
                  .markAllAsRead(),
              child: const Text(
                'Mark All Read',
                style: TextStyle(color: AppColors.textOnDark),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: AppTokens.space16,
              vertical: AppTokens.space12,
            ),
            color: AppColors.surface,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  ChoiceChip(
                    key: const Key('notif_filter_all'),
                    label: const Text('All'),
                    selected: _selectedCategory == null,
                    selectedColor: AppColors.primaryLight,
                    onSelected: (_) => setState(() => _selectedCategory = null),
                  ),
                  const SizedBox(width: AppTokens.space8),
                  for (final entry in const [
                    (NotificationCategory.approvals, 'Approvals'),
                    (NotificationCategory.finance, 'Finance'),
                    (NotificationCategory.progress, 'Progress'),
                    (NotificationCategory.tender, 'Tender'),
                    (NotificationCategory.handover, 'Handover'),
                  ]) ...[
                    ChoiceChip(
                      key: Key('notif_filter_${entry.$1.name}'),
                      label: Text(entry.$2),
                      selected: _selectedCategory == entry.$1,
                      selectedColor: AppColors.primaryLight,
                      onSelected: (_) =>
                          setState(() => _selectedCategory = entry.$1),
                    ),
                    const SizedBox(width: AppTokens.space8),
                  ],
                ],
              ),
            ),
          ),
          Expanded(
            child: notificationsAsync.when(
              loading: () =>
                  const LoadingStateView(message: 'Loading notifications...'),
              error: (err, _) => ErrorStateView(
                message: err.toString(),
                onRetry: () =>
                    ref.invalidate(notificationsProvider(_selectedCategory)),
              ),
              data: (items) {
                if (items.isEmpty) {
                  return const EmptyStateView(
                    icon: Icons.notifications_off_outlined,
                    title: 'No notifications',
                    message: 'You are caught up in this category.',
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(AppTokens.space16),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return Card(
                      key: Key('notif_card_${item.id}'),
                      color: item.isRead
                          ? AppColors.surface
                          : AppColors.primaryLight,
                      margin: const EdgeInsets.only(bottom: AppTokens.space12),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: item.isRead
                              ? AppColors.neutralLight
                              : AppColors.surface,
                          child: Icon(
                            _iconForCategory(item.category),
                            color: item.isRead
                                ? AppColors.textSecondary
                                : AppColors.primary,
                          ),
                        ),
                        title: Row(
                          children: [
                            Expanded(
                              child: Text(
                                item.title,
                                style: AppTypography.cardTitle,
                              ),
                            ),
                            if (!item.isRead)
                              Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  color: AppColors.primary,
                                  shape: BoxShape.circle,
                                ),
                              ),
                          ],
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 4),
                            Text(
                              item.message,
                              style: AppTypography.secondaryBody,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${item.category.name.toUpperCase()} · ${DateFormatter.formatShortDate(item.timestamp)}',
                              style: AppTypography.micro,
                            ),
                          ],
                        ),
                        onTap: () => _handleTap(item),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
