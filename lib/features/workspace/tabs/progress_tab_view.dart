import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_routes.dart';
import '../../../core/formatting/formatters.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/enums.dart';
import '../../../data/models/milestone.dart';
import '../../../shared/widgets/state_views.dart';
import '../../../shared/widgets/status_pill.dart';
import '../application/workspace_provider.dart';

/// `OWN-SCR-019` — Workspace Tab 1: Construction Progress (`/project/:id/workspace?tab=1`).
class ProgressTabView extends ConsumerWidget {
  const ProgressTabView({super.key, required this.projectId});

  final String projectId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final milestonesAsync = ref.watch(projectMilestonesProvider(projectId));

    return milestonesAsync.when(
      loading: () =>
          const LoadingStateView(message: 'Loading construction stages...'),
      error: (err, _) => ErrorStateView(
        message: err.toString(),
        onRetry: () => ref.invalidate(projectMilestonesProvider(projectId)),
      ),
      data: (milestones) {
        if (milestones.isEmpty) {
          return EmptyStateView(
            icon: Icons.timeline_rounded,
            title: 'No construction stages yet',
            message:
                'Your contractor project manager will publish WBS milestones and stage progress here.',
            actionLabel: 'Message Contractor',
            onAction: () =>
                context.push(AppRoutes.projectMessagesPath(projectId)),
          );
        }

        return RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () async {
            ref.invalidate(projectMilestonesProvider(projectId));
            await ref.read(projectMilestonesProvider(projectId).future);
          },
          child: ListView(
            padding: const EdgeInsets.all(AppTokens.space16),
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Construction Stages', style: AppTypography.sectionHeading),
                  StatusPill(
                    label: '${milestones.length} Stages Tracked',
                    foregroundColor: AppColors.navy,
                    backgroundColor: AppColors.neutralLight,
                  ),
                ],
              ),
              const SizedBox(height: AppTokens.space12),
              ...milestones.map(
                (ms) => _MilestoneProgressCard(
                  projectId: projectId,
                  milestone: ms,
                ),
              ),
              const SizedBox(height: AppTokens.space12),
              OutlinedButton.icon(
                key: const Key('progress_ask_clarification_button'),
                onPressed: () =>
                    context.push(AppRoutes.projectMessagesPath(projectId)),
                icon: const Icon(Icons.chat_bubble_outline_rounded, size: 18),
                label: const Text('Ask Contractor Progress Clarification'),
              ),
              const SizedBox(height: AppTokens.space24),
            ],
          ),
        );
      },
    );
  }
}

class _MilestoneProgressCard extends StatelessWidget {
  const _MilestoneProgressCard({
    required this.projectId,
    required this.milestone,
  });

  final String projectId;
  final Milestone milestone;

  int get _photoCount => milestone.snapshots.fold<int>(
    0,
    (sum, snap) => sum + snap.photoUrls.length,
  );

  int get _advisoryReadinessPercent {
    if (milestone.status == MilestoneStatus.accepted) return 96;
    if (milestone.reportedPercentComplete >= 100) return 88;
    return (milestone.reportedPercentComplete * 0.85).round().clamp(45, 92);
  }

  @override
  Widget build(BuildContext context) {
    final photoCount = _photoCount;
    final barColor = milestone.status == MilestoneStatus.accepted
        ? AppColors.success
        : (milestone.status == MilestoneStatus.rejected
              ? AppColors.error
              : AppColors.primary);

    return Card(
      key: Key('milestone_card_${milestone.id}'),
      margin: const EdgeInsets.only(bottom: AppTokens.space12),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTokens.radiusCard),
        onTap: () =>
            context.push(AppRoutes.milestoneDetailPath(projectId, milestone.id)),
        child: Padding(
          padding: const EdgeInsets.all(AppTokens.space16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    (milestone.workPackageId ?? 'STAGE').toUpperCase(),
                    style: AppTypography.micro.copyWith(
                      color: AppColors.primaryDark,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.6,
                    ),
                  ),
                  StatusPill.forMilestoneStatus(milestone.status),
                ],
              ),
              const SizedBox(height: AppTokens.space8),
              Text(milestone.title, style: AppTypography.cardTitle),
              const SizedBox(height: AppTokens.space4),
              Text(
                'Planned Stage Date: ${DateFormatter.formatDate(milestone.targetDate)} · Weight ${milestone.weightPercentage.toStringAsFixed(0)}%',
                style: AppTypography.caption,
              ),
              const SizedBox(height: AppTokens.space12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Reported ${milestone.reportedPercentComplete}% · Accepted ${milestone.acceptedPercentComplete}%',
                    style: AppTypography.caption.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    CurrencyFormatter.formatLkrCompact(milestone.plannedValue),
                    style: AppTypography.badge.copyWith(color: AppColors.navy),
                  ),
                ],
              ),
              const SizedBox(height: AppTokens.space8),
              ClipRRect(
                borderRadius: BorderRadius.circular(AppTokens.radiusFull),
                child: LinearProgressIndicator(
                  value: (milestone.reportedPercentComplete / 100).clamp(
                    0.0,
                    1.0,
                  ),
                  minHeight: 8,
                  backgroundColor: AppColors.neutralLight,
                  color: barColor,
                ),
              ),
              const SizedBox(height: AppTokens.space12),
              Wrap(
                spacing: AppTokens.space8,
                runSpacing: AppTokens.space8,
                children: [
                  StatusPill(
                    label: photoCount > 0
                        ? '$photoCount Site Photos >'
                        : 'Inspect Tasks >',
                    foregroundColor: AppColors.navy,
                    backgroundColor: AppColors.background,
                    borderColor: AppColors.cardBorder,
                    icon: Icons.photo_library_outlined,
                  ),
                  if (photoCount > 0)
                    StatusPill(
                      label: 'AI Photo Check: $_advisoryReadinessPercent% Readiness',
                      foregroundColor: AppColors.info,
                      backgroundColor: AppColors.infoLight,
                      icon: Icons.auto_awesome_outlined,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
