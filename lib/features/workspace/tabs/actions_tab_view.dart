import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/state_views.dart';
import '../../../shared/widgets/status_pill.dart';
import '../application/workspace_provider.dart';

/// `OWN-SCR-025` — Workspace Tab 4: Actions Hub (`/project/:id/workspace?tab=4`).
///
/// Hosts the 4 approved Owner action workflows (Decisions, Variations, Messages,
/// Handover). Standalone Site Concerns / Snag List is intentionally excluded
/// per Owner URS v2.2 & `OWN-SCR-025` (task-linked defect flagging lives in
/// `MilestoneDetailScreen`).
class ActionsTabView extends ConsumerWidget {
  const ActionsTabView({super.key, required this.projectId});

  final String projectId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryAsync = ref.watch(workspaceSummaryProvider(projectId));

    return summaryAsync.when(
      loading: () => const LoadingStateView(message: 'Loading action items...'),
      error: (err, _) => ErrorStateView(
        message: err.toString(),
        onRetry: () => ref.invalidate(workspaceSummaryProvider(projectId)),
      ),
      data: (summary) {
        return ListView(
          padding: const EdgeInsets.all(AppTokens.space16),
          children: [
            Text('Owner Action Hub', style: AppTypography.sectionHeading),
            const SizedBox(height: AppTokens.space4),
            Text(
              'Review finishes, scope variations, direct messages, and digital handover.',
              style: AppTypography.secondaryBody,
            ),
            const SizedBox(height: AppTokens.space16),
            _ActionHubCard(
              cardKey: const Key('actions_decisions_card'),
              icon: Icons.palette_outlined,
              iconColor: AppColors.primary,
              iconBg: AppColors.primaryLight,
              title: 'Owner Material & Finish Decisions',
              subtitle:
                  'Compare contractor-curated finish options and approve material specs.',
              badgeText: summary.pendingDecisionsCount > 0
                  ? '${summary.pendingDecisionsCount} Pending'
                  : 'Up to Date',
              isUrgent: summary.pendingDecisionsCount > 0,
              onTap: () =>
                  context.push(AppRoutes.ownerDecisionsPath(projectId)),
            ),
            _ActionHubCard(
              cardKey: const Key('actions_variations_card'),
              icon: Icons.compare_arrows_rounded,
              iconColor: AppColors.info,
              iconBg: AppColors.infoLight,
              title: 'Variation Requests',
              subtitle:
                  'Inspect cost (LKR) and schedule (+days) impact before contract baseline updates.',
              badgeText: summary.pendingVariationsCount > 0
                  ? '${summary.pendingVariationsCount} Pending'
                  : 'No Pending',
              isUrgent: summary.pendingVariationsCount > 0,
              onTap: () => context.push(AppRoutes.variationsPath(projectId)),
            ),
            _ActionHubCard(
              cardKey: const Key('actions_messages_card'),
              icon: Icons.forum_outlined,
              iconColor: AppColors.navy,
              iconBg: AppColors.neutralLight,
              title: 'Project Messages',
              subtitle:
                  'Confirmation-gated communication thread with your contractor project manager.',
              badgeText: summary.unreadMessagesCount > 0
                  ? '${summary.unreadMessagesCount} Unread'
                  : 'Open Chat',
              isUrgent: summary.unreadMessagesCount > 0,
              onTap: () =>
                  context.push(AppRoutes.projectMessagesPath(projectId)),
            ),
            _ActionHubCard(
              cardKey: const Key('actions_handover_card'),
              icon: Icons.assignment_turned_in_outlined,
              iconColor: AppColors.success,
              iconBg: AppColors.successLight,
              title: 'Digital Handover Review',
              subtitle:
                  'Acknowledge final handover package, warranty docs, and submit contractor review.',
              badgeText: summary.isHandoverReady
                  ? 'Ready for Review'
                  : 'In Progress',
              isUrgent: summary.isHandoverReady,
              onTap: () =>
                  context.push(AppRoutes.digitalHandoverPath(projectId)),
            ),
          ],
        );
      },
    );
  }
}

class _ActionHubCard extends StatelessWidget {
  const _ActionHubCard({
    required this.cardKey,
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.title,
    required this.subtitle,
    required this.badgeText,
    required this.isUrgent,
    required this.onTap,
  });

  final Key cardKey;
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String title;
  final String subtitle;
  final String badgeText;
  final bool isUrgent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      key: cardKey,
      margin: const EdgeInsets.only(bottom: AppTokens.space12),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTokens.radiusCard),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppTokens.space16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: iconBg,
                child: Icon(icon, color: iconColor),
              ),
              const SizedBox(width: AppTokens.space12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(title, style: AppTypography.cardTitle),
                        ),
                        const SizedBox(width: AppTokens.space8),
                        StatusPill(
                          label: badgeText,
                          foregroundColor: isUrgent
                              ? AppColors.primaryDark
                              : AppColors.textSecondary,
                          backgroundColor: isUrgent
                              ? AppColors.primaryLight
                              : AppColors.neutralLight,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppTokens.space4),
                    Text(subtitle, style: AppTypography.secondaryBody),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
