import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_routes.dart';
import '../../../core/formatting/formatters.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/repositories/workspace_repository.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/state_views.dart';
import '../../../shared/widgets/status_pill.dart';
import '../application/workspace_provider.dart';
import '../tabs/actions_tab_view.dart';
import '../tabs/documents_tab_view.dart';
import '../tabs/finance_tab_view.dart';
import '../tabs/progress_tab_view.dart';

/// `OWN-SCR-018` — Active Project Workspace Shell & Tab 0 Overview
/// (`/project/:id/workspace?tab=0..4`).
class ProjectWorkspaceOverviewScreen extends ConsumerStatefulWidget {
  const ProjectWorkspaceOverviewScreen({
    super.key,
    required this.projectId,
    this.initialTabIndex = 0,
  });

  final String projectId;
  final int initialTabIndex;

  @override
  ConsumerState<ProjectWorkspaceOverviewScreen> createState() =>
      _ProjectWorkspaceOverviewScreenState();
}

class _ProjectWorkspaceOverviewScreenState
    extends ConsumerState<ProjectWorkspaceOverviewScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 5,
      vsync: this,
      initialIndex: widget.initialTabIndex.clamp(0, 4),
    );
  }

  @override
  void didUpdateWidget(covariant ProjectWorkspaceOverviewScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    final nextIndex = widget.initialTabIndex.clamp(0, 4);
    if (oldWidget.initialTabIndex != widget.initialTabIndex &&
        _tabController.index != nextIndex) {
      _tabController.animateTo(nextIndex);
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _jumpToTab(int index) {
    _tabController.animateTo(index.clamp(0, 4));
  }

  @override
  Widget build(BuildContext context) {
    final summaryAsync = ref.watch(workspaceSummaryProvider(widget.projectId));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back to Projects',
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go(AppRoutes.myProjects);
            }
          },
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: summaryAsync.when(
          data: (summary) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                summary.project.title,
                style: AppTypography.cardTitle.copyWith(
                  color: AppColors.textOnDark,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                summary.project.awardedContractorName ??
                    '${summary.project.category} · ${summary.project.district}',
                style: AppTypography.micro.copyWith(
                  color: AppColors.textMutedOnDark,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
          loading: () => const Text('Project Workspace'),
          error: (_, _) => const Text('Project Workspace'),
        ),
        actions: [
          if (summaryAsync.valueOrNull != null)
            Center(
              child: Padding(
                padding: const EdgeInsets.only(right: AppTokens.space4),
                child: StatusPill.forProjectStatus(
                  summaryAsync.valueOrNull!.project.status,
                ),
              ),
            ),
          IconButton(
            tooltip: 'Notifications',
            onPressed: () => context.push(AppRoutes.notifications),
            icon: const Icon(Icons.notifications_none_rounded),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          indicatorColor: AppColors.primary,
          labelColor: AppColors.textOnDark,
          unselectedLabelColor: AppColors.textMutedOnDark,
          tabs: const [
            Tab(key: Key('workspace_tab_0'), text: 'Overview'),
            Tab(key: Key('workspace_tab_1'), text: 'Progress'),
            Tab(key: Key('workspace_tab_2'), text: 'Documents'),
            Tab(key: Key('workspace_tab_3'), text: 'Finance'),
            Tab(key: Key('workspace_tab_4'), text: 'Actions'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _OverviewTabBody(
            projectId: widget.projectId,
            summaryAsync: summaryAsync,
            onRefresh: () async {
              ref.invalidate(workspaceSummaryProvider(widget.projectId));
              await ref.read(
                workspaceSummaryProvider(widget.projectId).future,
              );
            },
            onJumpToTab: _jumpToTab,
          ),
          ProgressTabView(projectId: widget.projectId),
          DocumentsTabView(projectId: widget.projectId),
          FinanceTabView(projectId: widget.projectId),
          ActionsTabView(projectId: widget.projectId),
        ],
      ),
    );
  }
}

class _OverviewTabBody extends StatelessWidget {
  const _OverviewTabBody({
    required this.projectId,
    required this.summaryAsync,
    required this.onRefresh,
    required this.onJumpToTab,
  });

  final String projectId;
  final AsyncValue<ProjectWorkspaceSummary> summaryAsync;
  final Future<void> Function() onRefresh;
  final ValueChanged<int> onJumpToTab;

  @override
  Widget build(BuildContext context) {
    return summaryAsync.when(
      loading: () =>
          const LoadingStateView(message: 'Loading project overview...'),
      error: (err, _) => ErrorStateView(
        message: err.toString(),
        onRetry: () {
          onRefresh();
        },
      ),
      data: (summary) {
        final project = summary.project;
        return RefreshIndicator(
          color: AppColors.primary,
          onRefresh: onRefresh,
          child: ListView(
            padding: const EdgeInsets.all(AppTokens.space16),
            children: [
              _DualProgressGaugeCard(
                reportedPercent: project.reportedProgressPercent,
                acceptedPercent: project.acceptedProgressPercent,
                acceptedMilestones: summary.acceptedMilestones,
                totalMilestones: summary.totalMilestones,
                onViewProgress: () => onJumpToTab(1),
              ),
              const SizedBox(height: AppTokens.space12),
              _OverviewFinancialCard(
                summary: summary,
                onViewFinance: () => onJumpToTab(3),
              ),
              if (summary.currentStageTitle != null) ...[
                const SizedBox(height: AppTokens.space12),
                _CurrentStageCard(
                  stageTitle: summary.currentStageTitle!,
                  stagePercent: summary.currentStagePercent,
                  onTap: () {
                    if (summary.currentStageId != null) {
                      context.push(
                        AppRoutes.milestoneDetailPath(
                          projectId,
                          summary.currentStageId!,
                        ),
                      );
                    } else {
                      onJumpToTab(1);
                    }
                  },
                ),
              ],
              const SizedBox(height: AppTokens.space20),
              const SectionHeader(
                title: 'Quick Actions',
                subtitle: 'Jump directly to items awaiting Owner review',
              ),
              const SizedBox(height: AppTokens.space8),
              Wrap(
                spacing: AppTokens.space8,
                runSpacing: AppTokens.space8,
                children: [
                  _QuickActionChip(
                    icon: Icons.receipt_long_outlined,
                    label: summary.pendingClaimsCount > 0
                        ? 'Review Claims (${summary.pendingClaimsCount})'
                        : 'Finance & Claims',
                    highlight: summary.pendingClaimsCount > 0,
                    onTap: () => onJumpToTab(3),
                  ),
                  _QuickActionChip(
                    icon: Icons.architecture_rounded,
                    label: summary.pendingDocumentsCount > 0
                        ? 'Acknowledge Docs (${summary.pendingDocumentsCount})'
                        : 'Drawings & Docs',
                    highlight: summary.pendingDocumentsCount > 0,
                    onTap: () => onJumpToTab(2),
                  ),
                  _QuickActionChip(
                    icon: Icons.palette_outlined,
                    label: summary.pendingDecisionsCount > 0
                        ? 'Finish Decisions (${summary.pendingDecisionsCount})'
                        : 'Actions Hub',
                    highlight: summary.pendingDecisionsCount > 0,
                    onTap: () => onJumpToTab(4),
                  ),
                  _QuickActionChip(
                    icon: Icons.forum_outlined,
                    label: 'Project Chat',
                    highlight: summary.unreadMessagesCount > 0,
                    onTap: () =>
                        context.push(AppRoutes.projectMessagesPath(projectId)),
                  ),
                  _QuickActionChip(
                    icon: Icons.verified_user_outlined,
                    label: 'Signed Agreement',
                    highlight: false,
                    onTap: () =>
                        context.push('/project/$projectId/agreement/direct'),
                  ),
                ],
              ),
              const SizedBox(height: AppTokens.space24),
            ],
          ),
        );
      },
    );
  }
}

class _DualProgressGaugeCard extends StatelessWidget {
  const _DualProgressGaugeCard({
    required this.reportedPercent,
    required this.acceptedPercent,
    required this.acceptedMilestones,
    required this.totalMilestones,
    required this.onViewProgress,
  });

  final int reportedPercent;
  final int acceptedPercent;
  final int acceptedMilestones;
  final int totalMilestones;
  final VoidCallback onViewProgress;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.space16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Construction Progress', style: AppTypography.cardTitle),
                TextButton(
                  onPressed: onViewProgress,
                  child: const Text('Inspect Stages'),
                ),
              ],
            ),
            const SizedBox(height: AppTokens.space8),
            _ProgressMetricBar(
              label: 'Contractor Reported',
              percent: reportedPercent,
              color: AppColors.primary,
            ),
            const SizedBox(height: AppTokens.space12),
            _ProgressMetricBar(
              label: 'Owner Accepted (Verified)',
              percent: acceptedPercent,
              color: AppColors.success,
            ),
            const SizedBox(height: AppTokens.space12),
            Text(
              '$acceptedMilestones of $totalMilestones milestones signed off by Owner',
              style: AppTypography.caption,
            ),
          ],
        ),
      ),
    );
  }
}

class _ProgressMetricBar extends StatelessWidget {
  const _ProgressMetricBar({
    required this.label,
    required this.percent,
    required this.color,
  });

  final String label;
  final int percent;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: AppTypography.secondaryBody),
            Text(
              '$percent%',
              style: AppTypography.primaryBody.copyWith(
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppTokens.space4),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppTokens.radiusFull),
          child: LinearProgressIndicator(
            value: (percent / 100).clamp(0.0, 1.0),
            minHeight: 8,
            backgroundColor: AppColors.neutralLight,
            color: color,
          ),
        ),
      ],
    );
  }
}

class _OverviewFinancialCard extends StatelessWidget {
  const _OverviewFinancialCard({
    required this.summary,
    required this.onViewFinance,
  });

  final ProjectWorkspaceSummary summary;
  final VoidCallback onViewFinance;

  @override
  Widget build(BuildContext context) {
    final approved = summary.project.approvedContract.isPositive
        ? summary.project.approvedContract
        : summary.project.ownerBudget;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.space16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Financial Overview', style: AppTypography.cardTitle),
                TextButton(
                  onPressed: onViewFinance,
                  child: const Text('Open Ledger'),
                ),
              ],
            ),
            const SizedBox(height: AppTokens.space8),
            Row(
              children: [
                Expanded(
                  child: _FinanceKpiColumn(
                    label: 'Approved Contract',
                    value: CurrencyFormatter.formatLkrCompact(approved),
                    color: AppColors.navy,
                  ),
                ),
                Expanded(
                  child: _FinanceKpiColumn(
                    label: 'Verified Paid',
                    value: CurrencyFormatter.formatLkrCompact(
                      summary.verifiedPaidTotal,
                    ),
                    color: AppColors.successBadgeText,
                  ),
                ),
                Expanded(
                  child: _FinanceKpiColumn(
                    label: 'Remaining',
                    value: CurrencyFormatter.formatLkrCompact(
                      summary.remainingBalance,
                    ),
                    color: AppColors.primaryDark,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FinanceKpiColumn extends StatelessWidget {
  const _FinanceKpiColumn({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTypography.micro),
        const SizedBox(height: AppTokens.space4),
        Text(
          value,
          style: AppTypography.primaryBody.copyWith(
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      ],
    );
  }
}

class _CurrentStageCard extends StatelessWidget {
  const _CurrentStageCard({
    required this.stageTitle,
    required this.stagePercent,
    required this.onTap,
  });

  final String stageTitle;
  final int stagePercent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppTokens.space16,
          vertical: AppTokens.space8,
        ),
        leading: const CircleAvatar(
          backgroundColor: AppColors.primaryLight,
          child: Icon(Icons.engineering_outlined, color: AppColors.primary),
        ),
        title: Text('Current Active Stage', style: AppTypography.caption),
        subtitle: Text(
          '$stageTitle ($stagePercent% reported)',
          style: AppTypography.primaryBody.copyWith(fontWeight: FontWeight.w600),
        ),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: onTap,
      ),
    );
  }
}

class _QuickActionChip extends StatelessWidget {
  const _QuickActionChip({
    required this.icon,
    required this.label,
    required this.highlight,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool highlight;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      avatar: Icon(
        icon,
        size: 18,
        color: highlight ? AppColors.primaryDark : AppColors.navy,
      ),
      backgroundColor: highlight ? AppColors.primaryLight : AppColors.surface,
      side: BorderSide(
        color: highlight
            ? AppColors.primary.withValues(alpha: 0.4)
            : AppColors.cardBorder,
      ),
      label: Text(
        label,
        style: AppTypography.badge.copyWith(
          color: highlight ? AppColors.primaryDark : AppColors.navy,
        ),
      ),
      onPressed: onTap,
    );
  }
}
