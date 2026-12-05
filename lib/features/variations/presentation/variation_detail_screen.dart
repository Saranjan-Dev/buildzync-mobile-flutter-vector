import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/formatting/formatters.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/enums.dart';
import '../../../data/models/variation.dart';
import '../../../shared/widgets/state_views.dart';
import '../../../shared/widgets/status_pill.dart';
import '../application/variation_provider.dart';

/// `OWN-SCR-029` — Variation Detail & Contract Impact Decision
/// (`/project/:id/actions/variations/:varId`).
class VariationDetailScreen extends ConsumerStatefulWidget {
  const VariationDetailScreen({
    super.key,
    required this.projectId,
    required this.variationId,
  });

  final String projectId;
  final String variationId;

  @override
  ConsumerState<VariationDetailScreen> createState() =>
      _VariationDetailScreenState();
}

class _VariationDetailScreenState extends ConsumerState<VariationDetailScreen> {
  bool _isMutating = false;

  VariationQuery get _query =>
      (projectId: widget.projectId, variationId: widget.variationId);

  Future<void> _approve(VariationRequest variation) async {
    final impactLabel = variation.assessedCostImpact != null
        ? CurrencyFormatter.formatLkr(variation.assessedCostImpact!)
        : 'no cost adjustment';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Approve Scope Variation?'),
        content: Text(
          'Approving "${variation.workItem}" (Assessment v${variation.assessmentVersion}) will apply $impactLabel to your approved contract value once.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            key: const Key('variation_approve_confirm_button'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Approve Variation'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    setState(() => _isMutating = true);
    try {
      await ref
          .read(variationActionsProvider.notifier)
          .approveVariation(
            projectId: widget.projectId,
            variationId: variation.id,
            expectedVersion: variation.rowVersion,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Variation approved and applied to contract baseline.'),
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

  Future<void> _promptNoteDialog({
    required String title,
    required String subtitle,
    required String fieldLabel,
    required String confirmLabel,
    required bool isDestructive,
    required Future<void> Function(String note) onSubmit,
  }) async {
    final controller = TextEditingController();
    final formKey = GlobalKey<FormState>();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(subtitle, style: AppTypography.secondaryBody),
              const SizedBox(height: AppTokens.space12),
              TextFormField(
                key: const Key('variation_note_dialog_field'),
                controller: controller,
                maxLines: 3,
                decoration: InputDecoration(labelText: '$fieldLabel *'),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Please enter $fieldLabel.'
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
            key: const Key('variation_note_dialog_confirm'),
            style: isDestructive
                ? ElevatedButton.styleFrom(backgroundColor: AppColors.error)
                : null,
            onPressed: () {
              if (formKey.currentState?.validate() ?? false) {
                Navigator.of(dialogContext).pop(true);
              }
            },
            child: Text(confirmLabel),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      setState(() => _isMutating = true);
      try {
        await onSubmit(controller.text);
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

  Future<void> _withdraw(VariationRequest variation) async {
    setState(() => _isMutating = true);
    try {
      await ref
          .read(variationActionsProvider.notifier)
          .withdrawVariation(
            projectId: widget.projectId,
            variationId: variation.id,
            expectedVersion: variation.rowVersion,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Variation request withdrawn.')),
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
    final variationAsync = ref.watch(variationDetailProvider(_query));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Variation Detail')),
      body: variationAsync.when(
        loading: () =>
            const LoadingStateView(message: 'Loading variation detail...'),
        error: (err, _) => ErrorStateView(
          message: err.toString(),
          onRetry: () => ref.invalidate(variationDetailProvider(_query)),
        ),
        data: (variation) {
          if (variation == null) {
            return const EmptyStateView(
              icon: Icons.compare_arrows_rounded,
              title: 'Variation not found',
              message: 'This variation record could not be located.',
            );
          }

          final canDecide =
              variation.status == VariationStatus.assessed ||
              (variation.status == VariationStatus.proposed &&
                  variation.originRole != 'Owner');
          final canWithdraw =
              variation.originRole == 'Owner' &&
              (variation.status == VariationStatus.proposed ||
                  variation.status == VariationStatus.assessmentPending ||
                  variation.status == VariationStatus.clarificationRequested);

          return ListView(
            padding: const EdgeInsets.all(AppTokens.space16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppTokens.space16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        variation.workItem,
                        style: AppTypography.sectionHeading,
                      ),
                      const SizedBox(height: AppTokens.space8),
                      Wrap(
                        spacing: AppTokens.space8,
                        runSpacing: AppTokens.space8,
                        children: [
                          StatusPill(
                            label: variation.status.name.toUpperCase(),
                            foregroundColor: AppColors.navy,
                            backgroundColor: AppColors.neutralLight,
                          ),
                          StatusPill(
                            label: 'Origin: ${variation.originRole}',
                            foregroundColor: AppColors.info,
                            backgroundColor: AppColors.infoLight,
                          ),
                          StatusPill(
                            label: 'Assessment v${variation.assessmentVersion}',
                            foregroundColor: AppColors.textSecondary,
                            backgroundColor: AppColors.neutralLight,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppTokens.space12),
                      Text(
                        variation.description,
                        style: AppTypography.primaryBody,
                      ),
                      const SizedBox(height: AppTokens.space8),
                      Text(
                        'Reason: ${variation.reason}',
                        style: AppTypography.secondaryBody,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppTokens.space12),
              Card(
                color: variation.appliedToContract
                    ? AppColors.successLight
                    : AppColors.surface,
                child: Padding(
                  padding: const EdgeInsets.all(AppTokens.space16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Assessed Contract Impact',
                        style: AppTypography.cardTitle,
                      ),
                      const SizedBox(height: AppTokens.space8),
                      Row(
                        children: [
                          Expanded(
                            child: _MetricTile(
                              label: 'Cost Impact',
                              value: variation.assessedCostImpact != null
                                  ? CurrencyFormatter.formatLkr(
                                      variation.assessedCostImpact!,
                                    )
                                  : 'Pending PM Pricing',
                            ),
                          ),
                          Expanded(
                            child: _MetricTile(
                              label: 'Schedule Impact',
                              value: variation.assessedTimeImpactDays != null
                                  ? '+${variation.assessedTimeImpactDays} Day(s)'
                                  : 'Pending Assessment',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppTokens.space8),
                      Text(
                        variation.appliedToContract
                            ? 'Applied once to Approved Contract Value.'
                            : 'Not yet applied to contract baseline (requires formal approval).',
                        style: AppTypography.caption,
                      ),
                    ],
                  ),
                ),
              ),
              if (variation.contractorNotes != null &&
                  variation.contractorNotes!.isNotEmpty) ...[
                const SizedBox(height: AppTokens.space12),
                Card(
                  child: ListTile(
                    leading: const Icon(
                      Icons.engineering_outlined,
                      color: AppColors.info,
                    ),
                    title: const Text(
                      'Contractor Assessment Notes',
                      style: AppTypography.formLabel,
                    ),
                    subtitle: Text(
                      variation.contractorNotes!,
                      style: AppTypography.secondaryBody,
                    ),
                  ),
                ),
              ],
              if (variation.ownerClarificationNotes != null &&
                  variation.ownerClarificationNotes!.isNotEmpty) ...[
                const SizedBox(height: AppTokens.space12),
                Card(
                  color: AppColors.warningLight,
                  child: ListTile(
                    leading: const Icon(
                      Icons.comment_outlined,
                      color: AppColors.warning,
                    ),
                    title: const Text(
                      'Owner Note / Decision Rationale',
                      style: AppTypography.formLabel,
                    ),
                    subtitle: Text(
                      variation.ownerClarificationNotes!,
                      style: AppTypography.secondaryBody,
                    ),
                  ),
                ),
              ],
              if (canDecide) ...[
                const SizedBox(height: AppTokens.space20),
                ElevatedButton.icon(
                  key: const Key('variation_approve_button'),
                  onPressed: _isMutating ? null : () => _approve(variation),
                  icon: const Icon(Icons.check_circle_outline_rounded),
                  label: const Text('Approve Variation & Update Contract'),
                ),
                const SizedBox(height: AppTokens.space8),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        key: const Key('variation_clarify_button'),
                        onPressed: _isMutating
                            ? null
                            : () => _promptNoteDialog(
                                title: 'Request Clarification',
                                subtitle:
                                    'Ask the Contractor PM to clarify pricing or technical details.',
                                fieldLabel: 'Clarification Note',
                                confirmLabel: 'Send Clarification',
                                isDestructive: false,
                                onSubmit: (note) async {
                                  final messenger = ScaffoldMessenger.of(
                                    context,
                                  );
                                  await ref
                                      .read(variationActionsProvider.notifier)
                                      .requestClarification(
                                        projectId: widget.projectId,
                                        variationId: variation.id,
                                        note: note,
                                        expectedVersion: variation.rowVersion,
                                      );
                                  if (mounted) {
                                    messenger.showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Clarification request sent.',
                                        ),
                                      ),
                                    );
                                  }
                                },
                              ),
                        icon: const Icon(Icons.help_outline_rounded, size: 18),
                        label: const Text('Clarify'),
                      ),
                    ),
                    const SizedBox(width: AppTokens.space8),
                    Expanded(
                      child: OutlinedButton.icon(
                        key: const Key('variation_reject_button'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.error,
                          side: const BorderSide(color: AppColors.error),
                        ),
                        onPressed: _isMutating
                            ? null
                            : () => _promptNoteDialog(
                                title: 'Reject Variation',
                                subtitle:
                                    'Provide a mandatory reason for declining this variation.',
                                fieldLabel: 'Rejection Reason',
                                confirmLabel: 'Reject Variation',
                                isDestructive: true,
                                onSubmit: (reason) async {
                                  final messenger = ScaffoldMessenger.of(
                                    context,
                                  );
                                  await ref
                                      .read(variationActionsProvider.notifier)
                                      .rejectVariation(
                                        projectId: widget.projectId,
                                        variationId: variation.id,
                                        reason: reason,
                                        expectedVersion: variation.rowVersion,
                                      );
                                  if (mounted) {
                                    messenger.showSnackBar(
                                      const SnackBar(
                                        content: Text('Variation rejected.'),
                                      ),
                                    );
                                  }
                                },
                              ),
                        icon: const Icon(Icons.cancel_outlined, size: 18),
                        label: const Text('Reject'),
                      ),
                    ),
                  ],
                ),
              ],
              if (canWithdraw) ...[
                const SizedBox(height: AppTokens.space16),
                OutlinedButton.icon(
                  key: const Key('variation_withdraw_button'),
                  onPressed: _isMutating ? null : () => _withdraw(variation),
                  icon: const Icon(Icons.undo_rounded),
                  label: const Text('Withdraw Owner Request'),
                ),
              ],
              const SizedBox(height: AppTokens.space24),
            ],
          );
        },
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTypography.caption),
        const SizedBox(height: AppTokens.space4),
        Text(value, style: AppTypography.cardTitle),
      ],
    );
  }
}
