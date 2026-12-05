import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_routes.dart';
import '../../../core/formatting/formatters.dart';
import '../../../core/state/session_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/enums.dart';
import '../../../data/models/project.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/state_views.dart';
import '../../../shared/widgets/status_pill.dart';
import '../../projects/application/projects_provider.dart';
import '../application/dashboard_provider.dart';

/// `OWN-SCR-005` — Owner Home Dashboard (`/home`).
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    final summaryAsync = ref.watch(dashboardProvider);
    final ownerName = session.user?.name.trim().isNotEmpty == true
        ? session.user!.name
        : 'Project Owner';

    return summaryAsync.when(
      loading: () =>
          const LoadingStateView(message: 'Loading your portfolio...'),
      error: (error, _) => ErrorStateView(
        message: error.toString(),
        onRetry: () => ref.read(dashboardProvider.notifier).refresh(),
      ),
      data: (summary) {
        return RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () => ref.read(dashboardProvider.notifier).refresh(),
          child: ListView(
            key: const Key('home_dashboard_scroll'),
            padding: const EdgeInsets.fromLTRB(
              AppTokens.space16,
              AppTokens.space16,
              AppTokens.space16,
              AppTokens.space32,
            ),
            children: [
              _WelcomeBanner(ownerName: ownerName),
              const SizedBox(height: AppTokens.space16),
              _KpiGrid(summary: summary),
              const SizedBox(height: AppTokens.space20),
              const SectionHeader(
                title: 'Quick Actions',
                subtitle: 'Start a brief, compare contractors, or check bids',
              ),
              const SizedBox(height: AppTokens.space12),
              const _QuickActionsStrip(),
              const SizedBox(height: AppTokens.space24),
              SectionHeader(
                title: 'Pending Owner Actions',
                subtitle: summary.pendingItems.isEmpty
                    ? 'You are all caught up'
                    : '${summary.pendingItems.length} item(s) need your attention',
              ),
              const SizedBox(height: AppTokens.space8),
              if (summary.pendingItems.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(AppTokens.space16),
                    child: Row(
                      children: [
                        Icon(
                          Icons.check_circle_outline_rounded,
                          color: AppColors.success,
                        ),
                        SizedBox(width: AppTokens.space12),
                        Expanded(
                          child: Text(
                            'No pending quotations or drafts right now.',
                            style: AppTypography.secondaryBody,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                ...summary.pendingItems.map(
                  (item) => _PendingActionCard(item: item),
                ),
              const SizedBox(height: AppTokens.space24),
              SectionHeader(
                title: 'Project Portfolio Summary',
                subtitle: 'Tap any build to resume or inspect status',
                actionLabel: 'View All',
                onAction: () => context.go(AppRoutes.myProjects),
              ),
              const SizedBox(height: AppTokens.space8),
              if (summary.projects.isEmpty)
                EmptyStateView(
                  icon: Icons.apartment_outlined,
                  title: 'No projects yet',
                  message:
                      'Create your first project brief to invite CIDA-verified contractors.',
                  actionLabel: 'Create Project',
                  onAction: () =>
                      context.push(AppRoutes.projectCreateBasicPath()),
                )
              else
                ...summary.projects
                    .take(4)
                    .map((project) => _DashboardProjectCard(project: project)),
            ],
          ),
        );
      },
    );
  }
}

class _WelcomeBanner extends StatelessWidget {
  const _WelcomeBanner({required this.ownerName});

  final String ownerName;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppTokens.space16),
      decoration: BoxDecoration(
        color: AppColors.navy,
        borderRadius: BorderRadius.circular(AppTokens.radiusCard),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Welcome back, $ownerName',
            style: AppTypography.sectionHeading.copyWith(
              color: AppColors.textOnDark,
            ),
          ),
          const SizedBox(height: AppTokens.space4),
          Text(
            'Plan, tender privately, and track every LKR milestone with clarity.',
            style: AppTypography.secondaryBody.copyWith(
              color: AppColors.textMutedOnDark,
            ),
          ),
          const SizedBox(height: AppTokens.space16),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  key: const Key('home_create_project_button'),
                  onPressed: () =>
                      context.push(AppRoutes.projectCreateBasicPath()),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Create Project'),
                ),
              ),
              const SizedBox(width: AppTokens.space12),
              OutlinedButton.icon(
                key: const Key('home_explore_contractors_button'),
                onPressed: () => context.go(AppRoutes.explore),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.textOnDark,
                  side: BorderSide(
                    color: AppColors.textMutedOnDark.withValues(alpha: 0.45),
                  ),
                ),
                icon: const Icon(Icons.explore_outlined, size: 18),
                label: const Text('Directory'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _KpiGrid extends StatelessWidget {
  const _KpiGrid({required this.summary});

  final DashboardSummary summary;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _KpiTile(
                key: const Key('kpi_active_builds'),
                label: 'Active Builds',
                value: summary.activeCount.toString(),
                icon: Icons.engineering_outlined,
                accentColor: AppColors.success,
                tintColor: AppColors.successLight,
              ),
            ),
            const SizedBox(width: AppTokens.space12),
            Expanded(
              child: _KpiTile(
                key: const Key('kpi_open_tenders'),
                label: 'Open Tenders',
                value: summary.tenderingCount.toString(),
                icon: Icons.gavel_outlined,
                accentColor: AppColors.primary,
                tintColor: AppColors.primaryLight,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppTokens.space12),
        Row(
          children: [
            Expanded(
              child: _KpiTile(
                key: const Key('kpi_pending_actions'),
                label: 'Pending Actions',
                value: summary.unreadPendingCount.toString(),
                icon: Icons.pending_actions_outlined,
                accentColor: AppColors.warning,
                tintColor: AppColors.warningLight,
              ),
            ),
            const SizedBox(width: AppTokens.space12),
            Expanded(
              child: _KpiTile(
                key: const Key('kpi_contract_value'),
                label: 'Awarded Value',
                value: CurrencyFormatter.formatLkrCompact(
                  summary.totalApprovedContract,
                ),
                icon: Icons.account_balance_wallet_outlined,
                accentColor: AppColors.info,
                tintColor: AppColors.infoLight,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _KpiTile extends StatelessWidget {
  const _KpiTile({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.accentColor,
    required this.tintColor,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color accentColor;
  final Color tintColor;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.space12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    label,
                    style: AppTypography.caption,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                CircleAvatar(
                  radius: 14,
                  backgroundColor: tintColor,
                  child: Icon(icon, size: 16, color: accentColor),
                ),
              ],
            ),
            const SizedBox(height: AppTokens.space8),
            Text(
              value,
              style: AppTypography.sectionHeading,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionsStrip extends StatelessWidget {
  const _QuickActionsStrip();

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppTokens.space8,
      runSpacing: AppTokens.space8,
      children: [
        ActionChip(
          avatar: const Icon(
            Icons.add_circle_outline,
            size: 18,
            color: AppColors.primary,
          ),
          label: const Text('New Project Brief'),
          onPressed: () => context.push(AppRoutes.projectCreateBasicPath()),
        ),
        ActionChip(
          avatar: const Icon(
            Icons.verified_user_outlined,
            size: 18,
            color: AppColors.success,
          ),
          label: const Text('Browse CIDA Builders'),
          onPressed: () => context.go(AppRoutes.explore),
        ),
        ActionChip(
          avatar: const Icon(
            Icons.folder_copy_outlined,
            size: 18,
            color: AppColors.info,
          ),
          label: const Text('My Projects'),
          onPressed: () => context.go(AppRoutes.myProjects),
        ),
        ActionChip(
          avatar: const Icon(
            Icons.notifications_outlined,
            size: 18,
            color: AppColors.navy,
          ),
          label: const Text('Alerts'),
          onPressed: () => context.push(AppRoutes.notifications),
        ),
      ],
    );
  }
}

class _PendingActionCard extends StatelessWidget {
  const _PendingActionCard({required this.item});

  final DashboardPendingItem item;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTokens.radiusCard),
        onTap: () => context.push(item.route),
        child: Padding(
          padding: const EdgeInsets.all(AppTokens.space12),
          child: Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: item.isUrgent
                    ? AppColors.primaryLight
                    : AppColors.infoLight,
                child: Icon(
                  item.isUrgent
                      ? Icons.priority_high_rounded
                      : Icons.task_alt_rounded,
                  size: 18,
                  color: item.isUrgent ? AppColors.primary : AppColors.info,
                ),
              ),
              const SizedBox(width: AppTokens.space12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppTokens.space8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: item.isUrgent
                                ? AppColors.warningLight
                                : AppColors.neutralLight,
                            borderRadius: BorderRadius.circular(
                              AppTokens.radiusFull,
                            ),
                          ),
                          child: Text(
                            item.categoryLabel,
                            style: AppTypography.micro.copyWith(
                              color: item.isUrgent
                                  ? AppColors.primaryDark
                                  : AppColors.textSecondary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppTokens.space4),
                    Text(
                      item.title,
                      style: AppTypography.primaryBody.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.subtitle,
                      style: AppTypography.caption,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashboardProjectCard extends StatelessWidget {
  const _DashboardProjectCard({required this.project});

  final Project project;

  @override
  Widget build(BuildContext context) {
    final displayMoney = project.isConfirmed && project.approvedContract.isPositive
        ? project.approvedContract
        : project.ownerBudget;

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTokens.radiusCard),
        onTap: () => context.push(resolveProjectRoute(project)),
        child: Padding(
          padding: const EdgeInsets.all(AppTokens.space16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(project.title, style: AppTypography.cardTitle),
                        const SizedBox(height: AppTokens.space4),
                        Text(
                          '${project.category} · ${project.district}',
                          style: AppTypography.caption,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppTokens.space8),
                  StatusPill.forProjectStatus(project.status),
                ],
              ),
              const SizedBox(height: AppTokens.space12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    project.isConfirmed
                        ? 'Contract: ${CurrencyFormatter.formatLkr(displayMoney)}'
                        : (project.isBudgetDisclosed
                              ? 'Target: ${CurrencyFormatter.formatLkr(displayMoney)}'
                              : 'Budget: Blind Tender (Undisclosed)'),
                    style: AppTypography.secondaryBody.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    size: 18,
                    color: AppColors.primary,
                  ),
                ],
              ),
              if (project.status == ProjectStatus.active) ...[
                const SizedBox(height: AppTokens.space12),
                LinearProgressIndicator(
                  value: (project.acceptedProgressPercent / 100).clamp(0.0, 1.0),
                  backgroundColor: AppColors.neutralLight,
                  color: AppColors.success,
                  minHeight: 7,
                  borderRadius: BorderRadius.circular(AppTokens.radiusFull),
                ),
                const SizedBox(height: AppTokens.space4),
                Text(
                  'Reported ${project.reportedProgressPercent}% · Accepted ${project.acceptedProgressPercent}%',
                  style: AppTypography.caption,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
