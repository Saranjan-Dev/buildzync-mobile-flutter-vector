import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_routes.dart';
import '../../../core/formatting/formatters.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/enums.dart';
import '../../../data/models/handover.dart';
import '../../../shared/widgets/document_preview_sheet.dart';
import '../../../shared/widgets/state_views.dart';
import '../../../shared/widgets/status_pill.dart';
import '../../projects/application/projects_provider.dart';
import '../application/handover_provider.dart';

/// `OWN-SCR-031` — Digital Handover & Contractor Review Portal
/// (`/project/:id/actions/handover`).
class DigitalHandoverScreen extends ConsumerStatefulWidget {
  const DigitalHandoverScreen({super.key, required this.projectId});

  final String projectId;

  @override
  ConsumerState<DigitalHandoverScreen> createState() =>
      _DigitalHandoverScreenState();
}

class _DigitalHandoverScreenState extends ConsumerState<DigitalHandoverScreen> {
  bool _isMutating = false;

  Future<void> _acknowledgeHandover(DigitalHandover handover) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Acknowledge Handover Package?'),
        content: Text(
          'Confirming Handover Package ${handover.version} records your formal Owner acknowledgement and marks the project Completed. '
          'This does not constitute statutory engineering certification or waive defects liability.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            key: const Key('handover_acknowledge_confirm_button'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Acknowledge Handover'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    setState(() => _isMutating = true);
    try {
      await ref
          .read(handoverActionsProvider.notifier)
          .acknowledgeHandover(
            projectId: widget.projectId,
            handoverId: handover.id,
            expectedVersion: handover.rowVersion,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Handover acknowledged. Project marked Completed.'),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => _isMutating = false);
    }
  }

  Future<void> _returnForRectification(DigitalHandover handover) async {
    final controller = TextEditingController();
    final formKey = GlobalKey<FormState>();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Return for Rectification'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Specify remaining closeout items or defects to resolve before re-submission.',
                style: AppTypography.secondaryBody,
              ),
              const SizedBox(height: AppTokens.space12),
              TextFormField(
                key: const Key('handover_return_reason_field'),
                controller: controller,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Rectification Reason *',
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Please enter a reason.'
                    : null,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            key: const Key('handover_return_confirm_button'),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () {
              if (formKey.currentState?.validate() ?? false) {
                Navigator.of(dialogContext).pop(true);
              }
            },
            child: const Text('Return Package'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      setState(() => _isMutating = true);
      try {
        await ref
            .read(handoverActionsProvider.notifier)
            .returnForRectification(
              projectId: widget.projectId,
              handoverId: handover.id,
              reason: controller.text,
              expectedVersion: handover.rowVersion,
            );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Handover returned to contractor for rectification.',
              ),
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(e.toString())));
        }
      } finally {
        if (mounted) setState(() => _isMutating = false);
      }
    }
    controller.dispose();
  }

  Future<void> _openContractorReviewSheet(DigitalHandover handover) async {
    final commentController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    var selectedRating = 5.0;
    var isSubmitting = false;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppTokens.radiusCard),
        ),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (sheetContext, setModalState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                AppTokens.space20,
                AppTokens.space20,
                AppTokens.space20,
                MediaQuery.of(sheetContext).viewInsets.bottom +
                    AppTokens.space24,
              ),
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Contractor Review Portal',
                      style: AppTypography.sectionHeading,
                    ),
                    const SizedBox(height: AppTokens.space4),
                    const Text(
                      'Verified Owner reviews are published only after handover acknowledgement.',
                      style: AppTypography.caption,
                    ),
                    const SizedBox(height: AppTokens.space12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(5, (index) {
                        final starValue = index + 1.0;
                        return IconButton(
                          key: Key('review_star_${index + 1}'),
                          onPressed: isSubmitting
                              ? null
                              : () => setModalState(
                                    () => selectedRating = starValue,
                                  ),
                          icon: Icon(
                            selectedRating >= starValue
                                ? Icons.star_rounded
                                : Icons.star_border_rounded,
                            color: AppColors.warning,
                            size: 32,
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: AppTokens.space8),
                    TextFormField(
                      key: const Key('handover_review_comment_field'),
                      controller: commentController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Your Verified Review *',
                        hintText:
                            'Share workmanship quality, schedule adherence, and communication feedback.',
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Please write a brief review.'
                          : null,
                    ),
                    const SizedBox(height: AppTokens.space16),
                    ElevatedButton(
                      key: const Key('handover_review_submit_button'),
                      onPressed: isSubmitting
                          ? null
                          : () async {
                              if (!(formKey.currentState?.validate() ??
                                  false)) {
                                return;
                              }
                              setModalState(() => isSubmitting = true);
                              try {
                                await ref
                                    .read(handoverActionsProvider.notifier)
                                    .submitContractorReview(
                                      projectId: widget.projectId,
                                      handoverId: handover.id,
                                      rating: selectedRating,
                                      comment: commentController.text,
                                    );
                                if (!sheetContext.mounted) return;
                                Navigator.of(sheetContext).pop();
                                if (mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Verified contractor review published.',
                                      ),
                                    ),
                                  );
                                }
                              } catch (e) {
                                if (sheetContext.mounted) {
                                  setModalState(() => isSubmitting = false);
                                }
                                if (mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text(e.toString())),
                                  );
                                }
                              }
                            },
                      child: Text(
                        isSubmitting ? 'Publishing...' : 'Publish Verified Review',
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
    commentController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final handoverAsync = ref.watch(projectHandoverProvider(widget.projectId));
    final project = ref.watch(projectDetailProvider(widget.projectId)).valueOrNull;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Digital Handover')),
      body: handoverAsync.when(
        loading: () =>
            const LoadingStateView(message: 'Loading handover package...'),
        error: (err, _) => ErrorStateView(
          message: err.toString(),
          onRetry: () =>
              ref.invalidate(projectHandoverProvider(widget.projectId)),
        ),
        data: (handover) {
          if (handover == null) {
            return const EmptyStateView(
              icon: Icons.assignment_turned_in_outlined,
              title: 'Handover Package Staged',
              message:
                  'Your Contractor PM will publish the closeout checklist, warranty certificates, and as-built drawings once construction stages are ready.',
            );
          }

          final canRespond =
              handover.status == HandoverStatus.submitted ||
              handover.status == HandoverStatus.underReview;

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
                              'Handover Package ${handover.version}',
                              style: AppTypography.sectionHeading,
                            ),
                          ),
                          _HandoverStatusPill(status: handover.status),
                        ],
                      ),
                      const SizedBox(height: AppTokens.space8),
                      Text(
                        'Published ${DateFormatter.formatDate(handover.submissionDate)}',
                        style: AppTypography.caption,
                      ),
                      if (handover.acknowledgedAt != null) ...[
                        const SizedBox(height: AppTokens.space4),
                        Text(
                          'Acknowledged by Owner on ${DateFormatter.formatDate(handover.acknowledgedAt!)} · Project Completed',
                          style: AppTypography.caption.copyWith(
                            color: AppColors.success,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              if (handover.status == HandoverStatus.returnedForCompletion &&
                  handover.returnReason != null) ...[
                const SizedBox(height: AppTokens.space12),
                Card(
                  color: AppColors.warningLight,
                  child: ListTile(
                    leading: const Icon(
                      Icons.warning_amber_rounded,
                      color: AppColors.warning,
                    ),
                    title: const Text(
                      'Returned for Rectification',
                      style: AppTypography.cardTitle,
                    ),
                    subtitle: Text(
                      handover.returnReason!,
                      style: AppTypography.secondaryBody,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: AppTokens.space12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppTokens.space16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Closeout Checklist',
                            style: AppTypography.cardTitle,
                          ),
                          Text(
                            '${handover.completedChecklist.length} / ${handover.checklistItems.length}',
                            style: AppTypography.badge.copyWith(
                              color: AppColors.navy,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppTokens.space8),
                      for (final item in handover.checklistItems)
                        Padding(
                          padding: const EdgeInsets.only(bottom: AppTokens.space8),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                handover.completedChecklist.contains(item)
                                    ? Icons.check_circle_rounded
                                    : Icons.radio_button_unchecked_rounded,
                                size: 18,
                                color:
                                    handover.completedChecklist.contains(item)
                                    ? AppColors.success
                                    : AppColors.textMuted,
                              ),
                              const SizedBox(width: AppTokens.space8),
                              Expanded(
                                child: Text(
                                  item,
                                  style: AppTypography.secondaryBody,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              if (handover.outstandingDefects.isNotEmpty) ...[
                const SizedBox(height: AppTokens.space12),
                Card(
                  color: AppColors.warningLight,
                  child: Padding(
                    padding: const EdgeInsets.all(AppTokens.space16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Handover Package Open Notes',
                          style: AppTypography.cardTitle,
                        ),
                        const SizedBox(height: AppTokens.space8),
                        for (final defect in handover.outstandingDefects)
                          Text(
                            '• $defect',
                            style: AppTypography.secondaryBody,
                          ),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: AppTokens.space12),
              _HandoverDocSection(
                title: 'Warranty Certificates',
                files: handover.warrantyDocuments,
              ),
              const SizedBox(height: AppTokens.space12),
              _HandoverDocSection(
                title: 'As-Built Drawings & Manuals',
                files: [
                  ...handover.asBuiltDocuments,
                  ...handover.manualDocuments,
                ],
              ),
              if (canRespond) ...[
                const SizedBox(height: AppTokens.space20),
                ElevatedButton.icon(
                  key: const Key('handover_acknowledge_button'),
                  onPressed: _isMutating
                      ? null
                      : () => _acknowledgeHandover(handover),
                  icon: const Icon(Icons.assignment_turned_in_outlined),
                  label: const Text('Acknowledge Handover Package'),
                ),
                const SizedBox(height: AppTokens.space8),
                OutlinedButton.icon(
                  key: const Key('handover_return_button'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.error,
                    side: const BorderSide(color: AppColors.error),
                  ),
                  onPressed: _isMutating
                      ? null
                      : () => _returnForRectification(handover),
                  icon: const Icon(Icons.replay_rounded),
                  label: const Text('Return for Rectification'),
                ),
              ],
              if (handover.status == HandoverStatus.acknowledged) ...[
                const SizedBox(height: AppTokens.space16),
                if (handover.ownerRating != null)
                  Card(
                    color: AppColors.successLight,
                    child: ListTile(
                      leading: const Icon(
                        Icons.star_rounded,
                        color: AppColors.warning,
                        size: 28,
                      ),
                      title: Text(
                        'Your Verified Review (${handover.ownerRating!.toStringAsFixed(1)} / 5.0)',
                        style: AppTypography.cardTitle,
                      ),
                      subtitle: Text(
                        handover.ownerReviewComment ?? '',
                        style: AppTypography.secondaryBody,
                      ),
                    ),
                  )
                else
                  ElevatedButton.icon(
                    key: const Key('handover_open_review_button'),
                    onPressed: () => _openContractorReviewSheet(handover),
                    icon: const Icon(Icons.rate_review_outlined),
                    label: const Text('Rate & Review Contractor'),
                  ),
                if (project?.awardedContractorId != null) ...[
                  const SizedBox(height: AppTokens.space8),
                  OutlinedButton.icon(
                    onPressed: () => context.push(
                      AppRoutes.contractorProfilePath(
                        project!.awardedContractorId!,
                      ),
                    ),
                    icon: const Icon(Icons.business_outlined),
                    label: const Text('Open Contractor Profile & Reviews'),
                  ),
                ],
              ],
              const SizedBox(height: AppTokens.space24),
            ],
          );
        },
      ),
    );
  }
}

class _HandoverDocSection extends StatelessWidget {
  const _HandoverDocSection({required this.title, required this.files});

  final String title;
  final List<String> files;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.space16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: AppTypography.cardTitle),
            const SizedBox(height: AppTokens.space8),
            if (files.isEmpty)
              const Text(
                'No files attached in this section.',
                style: AppTypography.caption,
              )
            else
              ...files.map(
                (file) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  leading: const Icon(
                    Icons.picture_as_pdf_outlined,
                    color: AppColors.primary,
                  ),
                  title: Text(file, style: AppTypography.secondaryBody),
                  trailing: const Icon(Icons.visibility_outlined, size: 18),
                  onTap: () => showDocumentPreviewSheet(
                    context,
                    title: file,
                    type: 'document',
                    subtitle: title,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _HandoverStatusPill extends StatelessWidget {
  const _HandoverStatusPill({required this.status});

  final HandoverStatus status;

  @override
  Widget build(BuildContext context) {
    return switch (status) {
      HandoverStatus.draft => const StatusPill(
        label: 'Draft',
        foregroundColor: AppColors.textSecondary,
        backgroundColor: AppColors.neutralLight,
      ),
      HandoverStatus.submitted => const StatusPill(
        label: 'Ready for Review',
        foregroundColor: AppColors.primaryDark,
        backgroundColor: AppColors.primaryLight,
      ),
      HandoverStatus.underReview => const StatusPill(
        label: 'Under Review',
        foregroundColor: AppColors.info,
        backgroundColor: AppColors.infoLight,
      ),
      HandoverStatus.acknowledged => const StatusPill(
        label: 'Acknowledged',
        foregroundColor: AppColors.successBadgeText,
        backgroundColor: AppColors.successLight,
      ),
      HandoverStatus.returnedForCompletion => const StatusPill(
        label: 'Returned',
        foregroundColor: AppColors.warning,
        backgroundColor: AppColors.warningLight,
      ),
    };
  }
}
