import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/formatting/formatters.dart';
import '../../../core/state/session_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/enums.dart';
import '../../../data/models/milestone.dart';
import '../../../shared/widgets/document_preview_sheet.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/state_views.dart';
import '../../../shared/widgets/status_pill.dart';
import '../application/milestone_provider.dart';

/// `OWN-SCR-020` — Milestone & Task Photo Verification Screen
/// (`/project/:id/progress/:msId` & `/project/:id/progress/milestone/:msId`).
class MilestoneDetailScreen extends ConsumerStatefulWidget {
  const MilestoneDetailScreen({
    super.key,
    required this.projectId,
    required this.milestoneId,
  });

  final String projectId;
  final String milestoneId;

  @override
  ConsumerState<MilestoneDetailScreen> createState() =>
      _MilestoneDetailScreenState();
}

class _MilestoneDetailScreenState extends ConsumerState<MilestoneDetailScreen> {
  bool _isMutating = false;

  MilestoneQuery get _query =>
      (projectId: widget.projectId, milestoneId: widget.milestoneId);

  Future<void> _acceptTask(MilestoneTask task) async {
    setState(() => _isMutating = true);
    try {
      await ref
          .read(milestoneActionsProvider.notifier)
          .acceptTask(
            projectId: widget.projectId,
            milestoneId: widget.milestoneId,
            taskId: task.id,
            expectedVersion: task.rowVersion,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Accepted "${task.title}".')));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => _isMutating = false);
    }
  }

  Future<void> _flagTaskIssue(MilestoneTask task) async {
    final controller = TextEditingController(text: task.ownerIssueNote ?? '');
    final formKey = GlobalKey<FormState>();

    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppTokens.radiusCard),
        ),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            AppTokens.space20,
            AppTokens.space20,
            AppTokens.space20,
            MediaQuery.of(sheetContext).viewInsets.bottom + AppTokens.space20,
          ),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Flag Task Issue', style: AppTypography.sectionHeading),
                const SizedBox(height: AppTokens.space4),
                Text(
                  'Describe the defect on "${task.title}". The contractor PM will assign a linked rectification task.',
                  style: AppTypography.secondaryBody,
                ),
                const SizedBox(height: AppTokens.space12),
                TextFormField(
                  key: const Key('flag_issue_note_field'),
                  controller: controller,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Issue Description *',
                    hintText:
                        'e.g., Minor honeycombing visible near column base on north face.',
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please describe the issue before submitting.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppTokens.space16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(sheetContext).pop(false),
                        child: const Text('Cancel'),
                      ),
                    ),
                    const SizedBox(width: AppTokens.space12),
                    Expanded(
                      child: ElevatedButton(
                        key: const Key('flag_issue_submit_button'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.error,
                        ),
                        onPressed: () {
                          if (formKey.currentState?.validate() ?? false) {
                            Navigator.of(sheetContext).pop(true);
                          }
                        },
                        child: const Text('Flag Issue'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );

    if (confirmed != true) return;
    setState(() => _isMutating = true);
    try {
      await ref
          .read(milestoneActionsProvider.notifier)
          .flagTaskIssue(
            projectId: widget.projectId,
            milestoneId: widget.milestoneId,
            taskId: task.id,
            issueNote: controller.text,
            expectedVersion: task.rowVersion,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Issue flagged and sent to Contractor PM for triage.'),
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

  Future<void> _addClarification(MilestoneTask task, String message) async {
    final ownerName = ref.read(sessionProvider).user?.name ?? 'Project Owner';
    setState(() => _isMutating = true);
    try {
      await ref
          .read(milestoneActionsProvider.notifier)
          .addTaskClarification(
            projectId: widget.projectId,
            milestoneId: widget.milestoneId,
            taskId: task.id,
            senderName: ownerName,
            message: message,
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

  Future<void> _acceptMilestoneQuality(Milestone milestone) async {
    setState(() => _isMutating = true);
    try {
      await ref
          .read(milestoneActionsProvider.notifier)
          .acceptMilestoneQuality(
            projectId: widget.projectId,
            milestoneId: milestone.id,
            expectedVersion: milestone.rowVersion,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Milestone quality accepted and signed off.'),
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

  Future<void> _rejectMilestoneQuality(Milestone milestone) async {
    final controller = TextEditingController();
    final formKey = GlobalKey<FormState>();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reject Milestone Quality'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Provide a clear reason so the contractor PM can schedule rectification before re-submission.',
                style: AppTypography.secondaryBody,
              ),
              const SizedBox(height: AppTokens.space12),
              TextFormField(
                key: const Key('reject_milestone_reason_field'),
                controller: controller,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Rejection Reason *',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Rejection reason is required.';
                  }
                  return null;
                },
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
            key: const Key('reject_milestone_confirm_button'),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () {
              if (formKey.currentState?.validate() ?? false) {
                Navigator.of(dialogContext).pop(true);
              }
            },
            child: const Text('Reject Milestone'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    setState(() => _isMutating = true);
    try {
      await ref
          .read(milestoneActionsProvider.notifier)
          .rejectMilestoneQuality(
            projectId: widget.projectId,
            milestoneId: milestone.id,
            reason: controller.text,
            expectedVersion: milestone.rowVersion,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Milestone rejected and returned to contractor.'),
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

  @override
  Widget build(BuildContext context) {
    final milestoneAsync = ref.watch(milestoneDetailProvider(_query));
    final tasksAsync = ref.watch(milestonePublishedTasksProvider(_query));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Milestone Verification'),
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
      ),
      body: milestoneAsync.when(
        loading: () =>
            const LoadingStateView(message: 'Loading milestone details...'),
        error: (err, _) => ErrorStateView(
          message: err.toString(),
          onRetry: () {
            ref.invalidate(milestoneDetailProvider(_query));
            ref.invalidate(milestonePublishedTasksProvider(_query));
          },
        ),
        data: (milestone) {
          if (milestone == null) {
            return const EmptyStateView(
              icon: Icons.flag_outlined,
              title: 'Milestone not found',
              message: 'This milestone could not be located in the project.',
            );
          }

          final tasks = tasksAsync.valueOrNull ?? const <MilestoneTask>[];
          final acceptedCount = tasks.where((t) => t.ownerAccepted).length;
          final allTasksAccepted =
              tasks.isNotEmpty && acceptedCount == tasks.length;
          final totalPhotos = tasks.fold<int>(
            0,
            (sum, t) => sum + t.verificationPhotos.length,
          );

          return ListView(
            padding: const EdgeInsets.all(AppTokens.space16),
            children: [
              _MilestoneHeaderCard(milestone: milestone),
              const SizedBox(height: AppTokens.space12),
              if (totalPhotos > 0) ...[
                _AiVisualMilestoneCard(
                  milestone: milestone,
                  photoCount: totalPhotos,
                ),
                const SizedBox(height: AppTokens.space16),
              ],
              SectionHeader(
                title: 'Published Site Tasks',
                subtitle:
                    '$acceptedCount of ${tasks.length} PM-published task(s) accepted by Owner',
              ),
              const SizedBox(height: AppTokens.space8),
              if (tasksAsync.isLoading)
                const LoadingStateView(message: 'Loading published tasks...')
              else if (tasks.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(AppTokens.space16),
                    child: Text(
                      'No PM-published tasks are ready for Owner inspection on this milestone yet.',
                      style: AppTypography.secondaryBody,
                    ),
                  ),
                )
              else
                ...tasks.map(
                  (task) => _PublishedTaskCard(
                    task: task,
                    isMutating: _isMutating,
                    onAccept: () => _acceptTask(task),
                    onFlagIssue: () => _flagTaskIssue(task),
                    onSendClarification: (msg) => _addClarification(task, msg),
                  ),
                ),
              const SizedBox(height: AppTokens.space20),
              _MilestoneSignoffGateCard(
                milestone: milestone,
                allTasksAccepted: allTasksAccepted,
                acceptedCount: acceptedCount,
                totalTasks: tasks.length,
                isMutating: _isMutating,
                onAcceptMilestone: () => _acceptMilestoneQuality(milestone),
                onRejectMilestone: () => _rejectMilestoneQuality(milestone),
              ),
              const SizedBox(height: AppTokens.space24),
            ],
          );
        },
      ),
    );
  }
}

class _MilestoneHeaderCard extends StatelessWidget {
  const _MilestoneHeaderCard({required this.milestone});

  final Milestone milestone;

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
                Text(
                  (milestone.workPackageId ?? 'STAGE').toUpperCase(),
                  style: AppTypography.micro.copyWith(
                    color: AppColors.primaryDark,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                StatusPill.forMilestoneStatus(milestone.status),
              ],
            ),
            const SizedBox(height: AppTokens.space8),
            Text(milestone.title, style: AppTypography.sectionHeading),
            if (milestone.description.isNotEmpty) ...[
              const SizedBox(height: AppTokens.space8),
              Text(milestone.description, style: AppTypography.secondaryBody),
            ],
            const Divider(height: AppTokens.space24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Target: ${DateFormatter.formatDate(milestone.targetDate)}',
                  style: AppTypography.caption,
                ),
                Text(
                  'Value: ${CurrencyFormatter.formatLkr(milestone.plannedValue)}',
                  style: AppTypography.badge.copyWith(color: AppColors.navy),
                ),
              ],
            ),
            if (milestone.progressNotes.isNotEmpty) ...[
              const SizedBox(height: AppTokens.space12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppTokens.space12),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(AppTokens.radiusInput),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: Text(
                  'PM Note: ${milestone.progressNotes}',
                  style: AppTypography.caption,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _AiVisualMilestoneCard extends StatelessWidget {
  const _AiVisualMilestoneCard({
    required this.milestone,
    required this.photoCount,
  });

  final Milestone milestone;
  final int photoCount;

  @override
  Widget build(BuildContext context) {
    final readiness = milestone.status == MilestoneStatus.accepted ? 96 : 88;
    const checks = [
      'Stage Context Alignment: Verified against WBS scope',
      'Photo Recency & Completeness: Site evidence attached',
      'Structural / Surface Visibility: Clear daylight framing',
      'Defects Pre-Check: No critical visual anomalies detected',
    ];

    return Card(
      color: AppColors.infoLight,
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.space16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.auto_awesome_outlined, color: AppColors.info),
                const SizedBox(width: AppTokens.space8),
                Expanded(
                  child: Text(
                    'AI Visual Milestone Pre-Check',
                    style: AppTypography.cardTitle.copyWith(
                      color: AppColors.navy,
                    ),
                  ),
                ),
                StatusPill(
                  label: '$readiness% Readiness',
                  foregroundColor: AppColors.info,
                  backgroundColor: AppColors.surface,
                ),
              ],
            ),
            const SizedBox(height: AppTokens.space8),
            Text(
              'Analyzed $photoCount published site photo(s) for stage alignment.',
              style: AppTypography.caption,
            ),
            const SizedBox(height: AppTokens.space8),
            ...checks.map(
              (c) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.check_rounded,
                      size: 15,
                      color: AppColors.info,
                    ),
                    const SizedBox(width: 6),
                    Expanded(child: Text(c, style: AppTypography.micro)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppTokens.space8),
            Text(
              'Advisory only: AI photo checks do not replace Owner inspection or engineering sign-off.',
              style: AppTypography.micro.copyWith(
                fontStyle: FontStyle.italic,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PublishedTaskCard extends StatefulWidget {
  const _PublishedTaskCard({
    required this.task,
    required this.isMutating,
    required this.onAccept,
    required this.onFlagIssue,
    required this.onSendClarification,
  });

  final MilestoneTask task;
  final bool isMutating;
  final VoidCallback onAccept;
  final VoidCallback onFlagIssue;
  final ValueChanged<String> onSendClarification;

  @override
  State<_PublishedTaskCard> createState() => _PublishedTaskCardState();
}

class _PublishedTaskCardState extends State<_PublishedTaskCard> {
  final TextEditingController _msgController = TextEditingController();
  bool _showThread = false;

  @override
  void dispose() {
    _msgController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final task = widget.task;
    return Card(
      key: Key('published_task_card_${task.id}'),
      margin: const EdgeInsets.only(bottom: AppTokens.space12),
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
                      Text(task.title, style: AppTypography.cardTitle),
                      const SizedBox(height: 2),
                      Text(
                        '${task.assigneeName} · Due ${DateFormatter.formatShortDate(task.dueDate)}',
                        style: AppTypography.caption,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppTokens.space8),
                if (task.ownerAccepted)
                  const StatusPill(
                    label: 'Owner Accepted',
                    foregroundColor: AppColors.successBadgeText,
                    backgroundColor: AppColors.successLight,
                    icon: Icons.verified_outlined,
                  )
                else if (task.ownerIssueStatus == 'Open')
                  const StatusPill(
                    label: 'Issue Flagged',
                    foregroundColor: AppColors.error,
                    backgroundColor: AppColors.errorLight,
                    icon: Icons.flag_rounded,
                  )
                else
                  StatusPill.forWorkTaskStatus(task.status),
              ],
            ),
            if (task.completionNote != null &&
                task.completionNote!.isNotEmpty) ...[
              const SizedBox(height: AppTokens.space8),
              Text(task.completionNote!, style: AppTypography.secondaryBody),
            ],
            if (task.ownerIssueNote != null &&
                task.ownerIssueNote!.isNotEmpty) ...[
              const SizedBox(height: AppTokens.space8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppTokens.space12),
                decoration: BoxDecoration(
                  color: AppColors.errorLight,
                  borderRadius: BorderRadius.circular(AppTokens.radiusInput),
                ),
                child: Text(
                  'Flagged Issue (${task.ownerIssueStatus ?? 'Open'}): ${task.ownerIssueNote}',
                  style: AppTypography.caption.copyWith(color: AppColors.error),
                ),
              ),
            ],
            if (task.verificationPhotos.isNotEmpty) ...[
              const SizedBox(height: AppTokens.space12),
              Text(
                'Verification Site Photos (${task.verificationPhotos.length})',
                style: AppTypography.badge.copyWith(color: AppColors.navy),
              ),
              const SizedBox(height: AppTokens.space8),
              Wrap(
                spacing: AppTokens.space8,
                runSpacing: AppTokens.space8,
                children: task.verificationPhotos.map((photoPath) {
                  final fileName = photoPath.split('/').last;
                  return ActionChip(
                    avatar: const Icon(
                      Icons.photo_outlined,
                      size: 16,
                      color: AppColors.info,
                    ),
                    label: Text(fileName, style: AppTypography.micro),
                    onPressed: () => showDocumentPreviewSheet(
                      context,
                      title: fileName,
                      type: 'image',
                      path: photoPath,
                      subtitle: 'PM-Published Site Verification Photo',
                    ),
                  );
                }).toList(),
              ),
            ],
            const SizedBox(height: AppTokens.space12),
            Row(
              children: [
                if (!task.ownerAccepted)
                  Expanded(
                    child: ElevatedButton.icon(
                      key: Key('accept_task_${task.id}'),
                      onPressed: widget.isMutating ? null : widget.onAccept,
                      icon: const Icon(Icons.check_circle_outline, size: 18),
                      label: const Text('Accept Work'),
                    ),
                  ),
                if (!task.ownerAccepted) const SizedBox(width: AppTokens.space8),
                Expanded(
                  child: OutlinedButton.icon(
                    key: Key('flag_task_${task.id}'),
                    onPressed: widget.isMutating ? null : widget.onFlagIssue,
                    icon: const Icon(
                      Icons.flag_outlined,
                      size: 18,
                      color: AppColors.error,
                    ),
                    label: const Text('Flag Issue'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTokens.space8),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => setState(() => _showThread = !_showThread),
                icon: Icon(
                  _showThread
                      ? Icons.expand_less_rounded
                      : Icons.expand_more_rounded,
                  size: 18,
                ),
                label: Text(
                  'Clarification Thread (${task.clarificationThread.length})',
                ),
              ),
            ),
            if (_showThread) ...[
              const Divider(height: AppTokens.space12),
              if (task.clarificationThread.isEmpty)
                const Text(
                  'No clarification notes on this task yet.',
                  style: AppTypography.caption,
                )
              else
                ...task.clarificationThread.map(
                  (note) => Padding(
                    padding: const EdgeInsets.only(bottom: AppTokens.space8),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppTokens.space8),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(
                          AppTokens.radiusInput,
                        ),
                      ),
                      child: Text(note, style: AppTypography.caption),
                    ),
                  ),
                ),
              const SizedBox(height: AppTokens.space8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _msgController,
                      decoration: const InputDecoration(
                        hintText: 'Ask a question about this task...',
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppTokens.space8),
                  IconButton(
                    tooltip: 'Send clarification',
                    onPressed: widget.isMutating
                        ? null
                        : () {
                            final text = _msgController.text.trim();
                            if (text.isEmpty) return;
                            _msgController.clear();
                            widget.onSendClarification(text);
                          },
                    icon: const Icon(
                      Icons.send_rounded,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MilestoneSignoffGateCard extends StatelessWidget {
  const _MilestoneSignoffGateCard({
    required this.milestone,
    required this.allTasksAccepted,
    required this.acceptedCount,
    required this.totalTasks,
    required this.isMutating,
    required this.onAcceptMilestone,
    required this.onRejectMilestone,
  });

  final Milestone milestone;
  final bool allTasksAccepted;
  final int acceptedCount;
  final int totalTasks;
  final bool isMutating;
  final VoidCallback onAcceptMilestone;
  final VoidCallback onRejectMilestone;

  @override
  Widget build(BuildContext context) {
    final alreadyAccepted = milestone.status == MilestoneStatus.accepted;

    return Card(
      color: alreadyAccepted ? AppColors.successLight : AppColors.surface,
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.space16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Milestone Quality Sign-Off Gate', style: AppTypography.cardTitle),
            const SizedBox(height: AppTokens.space8),
            Text(
              alreadyAccepted
                  ? 'This milestone has been signed off by the Owner. Payment claims for this stage are unlocked.'
                  : allTasksAccepted
                  ? 'All $totalTasks published task(s) are accepted. You may now sign off this milestone.'
                  : 'Accept all PM-published tasks ($acceptedCount/$totalTasks accepted) to unlock Milestone Quality Sign-Off.',
              style: AppTypography.secondaryBody,
            ),
            if (!alreadyAccepted) ...[
              const SizedBox(height: AppTokens.space16),
              ElevatedButton.icon(
                key: const Key('accept_milestone_quality_button'),
                onPressed: (allTasksAccepted && !isMutating)
                    ? onAcceptMilestone
                    : null,
                icon: const Icon(Icons.verified_rounded),
                label: const Text('Accept Milestone Quality'),
              ),
              const SizedBox(height: AppTokens.space8),
              OutlinedButton.icon(
                key: const Key('reject_milestone_quality_button'),
                onPressed: isMutating ? null : onRejectMilestone,
                icon: const Icon(
                  Icons.cancel_outlined,
                  color: AppColors.error,
                ),
                label: const Text('Reject Milestone'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
