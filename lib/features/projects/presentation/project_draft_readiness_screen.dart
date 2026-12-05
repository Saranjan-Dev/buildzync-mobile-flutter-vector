import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_routes.dart';
import '../../../core/formatting/formatters.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/document_preview_sheet.dart';
import '../../../shared/widgets/state_views.dart';
import '../../../shared/widgets/status_pill.dart';
import '../application/projects_provider.dart';

/// `OWN-SCR-012` — Project Draft Readiness & Sourcing Gate (`/project/:id/draft-readiness`).
class ProjectDraftReadinessScreen extends ConsumerStatefulWidget {
  const ProjectDraftReadinessScreen({super.key, required this.projectId});

  final String projectId;

  @override
  ConsumerState<ProjectDraftReadinessScreen> createState() =>
      _ProjectDraftReadinessScreenState();
}

class _ProjectDraftReadinessScreenState
    extends ConsumerState<ProjectDraftReadinessScreen> {
  bool _isMarkingReady = false;

  Future<void> _proceedToTenderComposer() async {
    setState(() => _isMarkingReady = true);
    try {
      await ref
          .read(projectsListProvider.notifier)
          .markTenderReady(widget.projectId);
      if (!mounted) return;
      context.push(AppRoutes.tenderComposerPath(widget.projectId));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      if (mounted) {
        setState(() => _isMarkingReady = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final readinessAsync = ref.watch(projectReadinessProvider(widget.projectId));

    return Scaffold(
      appBar: AppBar(title: const Text('Draft Readiness Gate')),
      body: readinessAsync.when(
        loading: () =>
            const LoadingStateView(message: 'Checking draft readiness...'),
        error: (error, _) => ErrorStateView(
          message: error.toString(),
          onRetry: () =>
              ref.invalidate(projectReadinessProvider(widget.projectId)),
        ),
        data: (report) {
          final project = report.project;
          return ListView(
            padding: const EdgeInsets.all(AppTokens.space16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppTokens.space16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              project.title,
                              style: AppTypography.cardTitle,
                            ),
                          ),
                          StatusPill.forProjectStatus(project.status),
                        ],
                      ),
                      const SizedBox(height: AppTokens.space12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Tender Readiness Score',
                            style: AppTypography.secondaryBody,
                          ),
                          Text(
                            '${report.readinessPercent}%',
                            style: AppTypography.sectionHeading.copyWith(
                              color: report.canProceedToTender
                                  ? AppColors.success
                                  : AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppTokens.space8),
                      LinearProgressIndicator(
                        value: (report.readinessPercent / 100).clamp(0.0, 1.0),
                        backgroundColor: AppColors.neutralLight,
                        color: report.canProceedToTender
                            ? AppColors.success
                            : AppColors.primary,
                        minHeight: 8,
                        borderRadius: BorderRadius.circular(
                          AppTokens.radiusFull,
                        ),
                      ),
                      const SizedBox(height: AppTokens.space8),
                      Text(
                        report.canProceedToTender
                            ? 'All mandatory sourcing checks passed. Ready to invite 2–3 verified firms.'
                            : 'Complete missing required fields before sending a private tender.',
                        style: AppTypography.caption,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppTokens.space16),
              const Text(
                'Readiness Checklist',
                style: AppTypography.sectionHeading,
              ),
              const SizedBox(height: AppTokens.space8),
              ...report.items.map((item) {
                final isScopeOrLocOrDocs =
                    item.id == 'scope' ||
                    item.id == 'location' ||
                    item.id == 'docs';
                return Card(
                  child: ListTile(
                    leading: Icon(
                      item.isComplete
                          ? Icons.check_circle_rounded
                          : Icons.radio_button_unchecked_rounded,
                      color: item.isComplete
                          ? AppColors.success
                          : (item.isRequired
                                ? AppColors.warning
                                : AppColors.textMuted),
                    ),
                    title: Text(
                      item.label,
                      style: AppTypography.primaryBody.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(item.detail, style: AppTypography.caption),
                    trailing: TextButton(
                      onPressed: () => context.push(
                        isScopeOrLocOrDocs
                            ? AppRoutes.projectCreateBasicPath(
                                projectId: project.id,
                              )
                            : AppRoutes.projectCreateFinancePath(project.id),
                      ),
                      child: const Text('Edit'),
                    ),
                  ),
                );
              }),
              const SizedBox(height: AppTokens.space16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppTokens.space16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Brief Summary',
                        style: AppTypography.cardTitle,
                      ),
                      const SizedBox(height: AppTokens.space8),
                      Text(
                        'Budget: ${project.ownerBudget.isPositive ? CurrencyFormatter.formatLkr(project.ownerBudget) : 'Not set'} '
                        '(${project.isBudgetDisclosed ? 'Disclosed' : 'Blind Tender'})',
                        style: AppTypography.secondaryBody,
                      ),
                      const SizedBox(height: AppTokens.space4),
                      Text(
                        'Start: ${DateFormatter.formatDate(project.requestedStartDate)} · '
                        'Duration: ${project.requestedDurationMonths ?? 0} months',
                        style: AppTypography.secondaryBody,
                      ),
                      if (project.attachments.isNotEmpty) ...[
                        const SizedBox(height: AppTokens.space12),
                        const Text(
                          'Attached Documents',
                          style: AppTypography.formLabel,
                        ),
                        const SizedBox(height: AppTokens.space8),
                        Wrap(
                          spacing: AppTokens.space8,
                          runSpacing: AppTokens.space8,
                          children: project.attachments.map((attachment) {
                            return ActionChip(
                              avatar: Icon(
                                attachment.type == 'image'
                                    ? Icons.image_outlined
                                    : Icons.description_outlined,
                                size: 16,
                              ),
                              label: Text(attachment.name),
                              onPressed: () => showDocumentPreviewSheet(
                                context,
                                title: attachment.name,
                                type: attachment.type,
                                sizeBytes: attachment.sizeBytes,
                                isShared: attachment.isSharedWithContractors,
                                path: attachment.path,
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppTokens.space24),
              ElevatedButton.icon(
                key: const Key('readiness_proceed_tender_button'),
                onPressed: (!report.canProceedToTender || _isMarkingReady)
                    ? null
                    : _proceedToTenderComposer,
                icon: const Icon(Icons.send_outlined, size: 18),
                label: Text(
                  _isMarkingReady
                      ? 'Preparing Tender...'
                      : 'Proceed to Tender Composer (2–3 Firms)',
                ),
              ),
              const SizedBox(height: AppTokens.space12),
              OutlinedButton.icon(
                onPressed: () => context.go(AppRoutes.explore),
                icon: const Icon(Icons.explore_outlined, size: 18),
                label: const Text('Browse Verified Contractors'),
              ),
              const SizedBox(height: AppTokens.space24),
            ],
          );
        },
      ),
    );
  }
}
