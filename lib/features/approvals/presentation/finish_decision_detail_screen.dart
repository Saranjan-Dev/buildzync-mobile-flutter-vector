import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/formatting/formatters.dart';
import '../../../core/money/money.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/decision.dart';
import '../../../data/models/enums.dart';
import '../../../shared/widgets/state_views.dart';
import '../../../shared/widgets/status_pill.dart';
import '../application/approval_provider.dart';

/// `OWN-SCR-027` — Finish / Material Decision Detail & Advance Settlement
/// (`/project/:id/actions/decisions/:decId`).
class FinishDecisionDetailScreen extends ConsumerStatefulWidget {
  const FinishDecisionDetailScreen({
    super.key,
    required this.projectId,
    required this.decisionId,
  });

  final String projectId;
  final String decisionId;

  @override
  ConsumerState<FinishDecisionDetailScreen> createState() =>
      _FinishDecisionDetailScreenState();
}

class _FinishDecisionDetailScreenState
    extends ConsumerState<FinishDecisionDetailScreen> {
  final _notesController = TextEditingController();
  final _bankNameController = TextEditingController();
  final _bankRefController = TextEditingController();
  final _advanceAmountController = TextEditingController();
  final _remitFormKey = GlobalKey<FormState>();

  String? _selectedOptionId;
  bool _hydrated = false;
  bool _isMutating = false;

  DecisionQuery get _query =>
      (projectId: widget.projectId, decisionId: widget.decisionId);

  @override
  void dispose() {
    _notesController.dispose();
    _bankNameController.dispose();
    _bankRefController.dispose();
    _advanceAmountController.dispose();
    super.dispose();
  }

  void _hydrate(OwnerDecisionItem item) {
    if (_hydrated) return;
    _hydrated = true;
    _selectedOptionId =
        item.selectedOptionId ??
        item.options.where((o) => o.isRecommended).firstOrNull?.id ??
        item.options.firstOrNull?.id;
    _notesController.text = item.ownerNotes ?? '';
    if (item.claimedAmount != null && item.claimedAmount!.isPositive) {
      _advanceAmountController.text =
          item.claimedAmount!.wholeMajorUnits.toString();
    }
  }

  String _formatError(Object error) {
    if (error is ApiException) return error.message;
    return error.toString();
  }

  Future<void> _confirmCuratedSelection(OwnerDecisionItem item) async {
    if (_selectedOptionId == null) return;
    setState(() => _isMutating = true);
    try {
      await ref
          .read(approvalActionsProvider.notifier)
          .selectFinishOption(
            projectId: widget.projectId,
            decisionId: item.id,
            optionId: _selectedOptionId!,
            ownerNotes: _notesController.text,
            expectedVersion: item.version,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Finish selection confirmed.')),
      );
    } on ConflictException catch (e) {
      ref.invalidate(decisionDetailProvider(_query));
      ref.invalidate(projectDecisionsProvider(widget.projectId));
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.message)));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_formatError(e))));
    } finally {
      if (mounted) setState(() => _isMutating = false);
    }
  }

  Future<void> _rejectWithReason(
    OwnerDecisionItem item, {
    required bool isStandard,
  }) async {
    final reasonController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          isStandard ? 'Reject Material Spec' : 'Reject Proposed Options',
        ),
        content: Form(
          key: formKey,
          child: TextFormField(
            key: const Key('decision_reject_reason_field'),
            controller: reasonController,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Rejection Rationale *',
              hintText: 'Explain why new options or specs are requested.',
            ),
            validator: (v) => (v == null || v.trim().isEmpty)
                ? 'Please provide a reason.'
                : null,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            key: const Key('decision_reject_confirm_button'),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () {
              if (formKey.currentState?.validate() ?? false) {
                Navigator.of(dialogContext).pop(true);
              }
            },
            child: const Text('Reject'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      setState(() => _isMutating = true);
      try {
        if (isStandard) {
          await ref
              .read(approvalActionsProvider.notifier)
              .decideStandardMaterial(
                projectId: widget.projectId,
                decisionId: item.id,
                approve: false,
                notes: reasonController.text,
                expectedVersion: item.version,
              );
        } else {
          await ref
              .read(approvalActionsProvider.notifier)
              .rejectDecisionOptions(
                projectId: widget.projectId,
                decisionId: item.id,
                reason: reasonController.text,
                expectedVersion: item.version,
              );
        }
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Decision rejected with rationale.')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(_formatError(e))));
        }
      } finally {
        if (mounted) setState(() => _isMutating = false);
      }
    }
    reasonController.dispose();
  }

  Future<void> _approveStandardSpec(OwnerDecisionItem item) async {
    setState(() => _isMutating = true);
    try {
      await ref
          .read(approvalActionsProvider.notifier)
          .decideStandardMaterial(
            projectId: widget.projectId,
            decisionId: item.id,
            approve: true,
            notes: _notesController.text,
            expectedVersion: item.version,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Standard material specification approved.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_formatError(e))));
    } finally {
      if (mounted) setState(() => _isMutating = false);
    }
  }

  Future<void> _recordAdvancePayment(OwnerDecisionItem item) async {
    if (!(_remitFormKey.currentState?.validate() ?? false)) return;
    final major =
        int.tryParse(
          _advanceAmountController.text.replaceAll(RegExp(r'[^0-9]'), ''),
        ) ??
        0;
    if (major <= 0) return;

    setState(() => _isMutating = true);
    try {
      await ref
          .read(approvalActionsProvider.notifier)
          .recordMaterialAdvancePayment(
            projectId: widget.projectId,
            decisionId: item.id,
            bankName: _bankNameController.text,
            referenceNumber: _bankRefController.text,
            amount: Money.fromMajorUnits(major),
            sentDate: DateTime.now().toUtc(),
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'External material advance remittance recorded. Awaiting contractor bank verification.',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_formatError(e))));
    } finally {
      if (mounted) setState(() => _isMutating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final decisionAsync = ref.watch(decisionDetailProvider(_query));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Decision Detail')),
      body: decisionAsync.when(
        loading: () =>
            const LoadingStateView(message: 'Loading decision options...'),
        error: (err, _) => ErrorStateView(
          message: _formatError(err),
          onRetry: () => ref.invalidate(decisionDetailProvider(_query)),
        ),
        data: (item) {
          if (item == null) {
            return const EmptyStateView(
              icon: Icons.palette_outlined,
              title: 'Decision not found',
              message: 'This finish or material decision could not be loaded.',
            );
          }
          _hydrate(item);
          final isPending = item.decisionResult == DecisionResult.pending;

          return ListView(
            padding: const EdgeInsets.all(AppTokens.space16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppTokens.space16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.title, style: AppTypography.sectionHeading),
                      if (item.description != null &&
                          item.description!.trim().isNotEmpty) ...[
                        const SizedBox(height: AppTokens.space4),
                        Text(
                          item.description!,
                          style: AppTypography.secondaryBody,
                        ),
                      ],
                      const SizedBox(height: AppTokens.space8),
                      Wrap(
                        spacing: AppTokens.space8,
                        runSpacing: AppTokens.space8,
                        children: [
                          if (item.decisionCode != null &&
                              item.decisionCode!.isNotEmpty)
                            StatusPill(
                              label: item.decisionCode!,
                              foregroundColor: AppColors.navy,
                              backgroundColor: AppColors.neutralLight,
                            ),
                          StatusPill(
                            label: item.category,
                            foregroundColor: AppColors.navy,
                            backgroundColor: AppColors.neutralLight,
                          ),
                          if (item.dueDate != null)
                            StatusPill(
                              label:
                                  'Due ${DateFormatter.formatDate(item.dueDate!)}',
                              foregroundColor: AppColors.info,
                              backgroundColor: AppColors.infoLight,
                            ),
                          StatusPill(
                            label: item.decisionResult.name.toUpperCase(),
                            foregroundColor:
                                item.decisionResult == DecisionResult.approved
                                ? AppColors.successBadgeText
                                : AppColors.primaryDark,
                            backgroundColor:
                                item.decisionResult == DecisionResult.approved
                                ? AppColors.successLight
                                : AppColors.primaryLight,
                          ),
                        ],
                      ),
                      if (item.decisionResult == DecisionResult.approved &&
                          item.selectedOptionName != null &&
                          item.selectedOptionName!.isNotEmpty) ...[
                        const SizedBox(height: AppTokens.space12),
                        Container(
                          padding: const EdgeInsets.all(AppTokens.space12),
                          decoration: BoxDecoration(
                            color: AppColors.successLight,
                            borderRadius: BorderRadius.circular(
                              AppTokens.radiusInput,
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.check_circle_rounded,
                                color: AppColors.successBadgeText,
                                size: 18,
                              ),
                              const SizedBox(width: AppTokens.space8),
                              Expanded(
                                child: Text(
                                  item.selectedAt != null
                                      ? 'Selected: ${item.selectedOptionName} · ${DateFormatter.formatDate(item.selectedAt!)}'
                                      : 'Selected: ${item.selectedOptionName}',
                                  style: AppTypography.caption.copyWith(
                                    color: AppColors.successBadgeText,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppTokens.space12),
              if (item.isFinishChoice) ...[
                Text(
                  'Curated Finish Options (${item.options.length})',
                  style: AppTypography.sectionHeading,
                ),
                const SizedBox(height: AppTokens.space8),
                if (item.options.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(AppTokens.space16),
                      child: Text(
                        'No curated finish options have been published for this decision yet.',
                        style: AppTypography.secondaryBody,
                      ),
                    ),
                  )
                else
                  ...item.options.map((option) {
                    final selected = isPending
                        ? (_selectedOptionId == option.id)
                        : (item.selectedOptionId == option.id);
                    final varianceLabel = option.costImpact.isZero
                        ? 'Within Base Allowance (LKR 0)'
                        : option.costImpact.isPositive
                            ? '+${CurrencyFormatter.formatLkr(option.costImpact)}'
                            : CurrencyFormatter.formatLkr(option.costImpact);
                    return Card(
                      key: Key('decision_option_${option.id}'),
                      margin: const EdgeInsets.only(bottom: AppTokens.space12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          AppTokens.radiusCard,
                        ),
                        side: BorderSide(
                          color: selected
                              ? AppColors.primary
                              : AppColors.cardBorder,
                          width: selected ? 1.5 : 1,
                        ),
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(
                          AppTokens.radiusCard,
                        ),
                        onTap: isPending
                            ? () =>
                                  setState(() => _selectedOptionId = option.id)
                            : null,
                        child: Padding(
                          padding: const EdgeInsets.all(AppTokens.space16),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                selected
                                    ? Icons.radio_button_checked
                                    : Icons.radio_button_off,
                                color: selected
                                    ? AppColors.primary
                                    : AppColors.textMuted,
                              ),
                              const SizedBox(width: AppTokens.space12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            option.name,
                                            style: AppTypography.cardTitle,
                                          ),
                                        ),
                                        if (option.isRecommended)
                                          const StatusPill(
                                            label: 'Recommended',
                                            foregroundColor:
                                                AppColors.successBadgeText,
                                            backgroundColor:
                                                AppColors.successLight,
                                          ),
                                      ],
                                    ),
                                    if (option.brand.isNotEmpty) ...[
                                      const SizedBox(height: 2),
                                      Text(
                                        option.brand,
                                        style: AppTypography.caption.copyWith(
                                          color: AppColors.textSecondary,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                    if (option.specification.isNotEmpty) ...[
                                      const SizedBox(height: AppTokens.space4),
                                      Text(
                                        option.specification,
                                        style: AppTypography.secondaryBody,
                                      ),
                                    ],
                                    const SizedBox(height: AppTokens.space8),
                                    Text(
                                      '$varianceLabel · ${option.timeImpactDays > 0 ? '+${option.timeImpactDays} days lead' : 'No delay'}',
                                      style: AppTypography.caption.copyWith(
                                        color: AppColors.navy,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
              ] else ...[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppTokens.space16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Standard Material Specification',
                          style: AppTypography.cardTitle,
                        ),
                        const SizedBox(height: AppTokens.space8),
                        Text(
                          item.standardMaterialName ?? item.title,
                          style: AppTypography.primaryBody.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (item.standardSpecification != null) ...[
                          const SizedBox(height: AppTokens.space4),
                          Text(
                            item.standardSpecification!,
                            style: AppTypography.secondaryBody,
                          ),
                        ],
                        const SizedBox(height: AppTokens.space8),
                        if (item.standardQty != null)
                          Text(
                            'Quantity: ${item.standardQty} ${item.standardUnit ?? ''}',
                            style: AppTypography.caption,
                          ),
                        if (item.estimatedCost != null)
                          Text(
                            'Estimated Cost: ${CurrencyFormatter.formatLkr(item.estimatedCost!)}',
                            style: AppTypography.caption,
                          ),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: AppTokens.space12),
              TextField(
                key: const Key('decision_owner_notes_field'),
                controller: _notesController,
                enabled: isPending && !_isMutating,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Owner Notes (Optional)',
                  hintText: 'Add shade, placement, or delivery remarks...',
                ),
              ),
              if (isPending) ...[
                const SizedBox(height: AppTokens.space16),
                ElevatedButton.icon(
                  key: const Key('decision_confirm_button'),
                  onPressed:
                      (_isMutating ||
                          (item.isFinishChoice && _selectedOptionId == null))
                      ? null
                      : () => item.isFinishChoice
                            ? _confirmCuratedSelection(item)
                            : _approveStandardSpec(item),
                  icon: const Icon(Icons.check_circle_outline_rounded),
                  label: Text(
                    item.isFinishChoice
                        ? 'Confirm Selection'
                        : 'Approve Specification',
                  ),
                ),
                const SizedBox(height: AppTokens.space8),
                OutlinedButton.icon(
                  key: const Key('decision_reject_button'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.error,
                    side: const BorderSide(color: AppColors.error),
                  ),
                  onPressed: _isMutating
                      ? null
                      : () => _rejectWithReason(
                          item,
                          isStandard: !item.isFinishChoice,
                        ),
                  icon: const Icon(Icons.close_rounded),
                  label: Text(
                    item.isFinishChoice
                        ? 'Reject Options'
                        : 'Reject Specification',
                  ),
                ),
              ],
              if (item.decisionResult == DecisionResult.approved &&
                  item.claimStatus != DecisionClaimStatus.notClaimed) ...[
                const SizedBox(height: AppTokens.space20),
                _MaterialAdvanceSection(
                  item: item,
                  formKey: _remitFormKey,
                  bankNameController: _bankNameController,
                  bankRefController: _bankRefController,
                  amountController: _advanceAmountController,
                  isMutating: _isMutating,
                  onSubmit: () => _recordAdvancePayment(item),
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

class _MaterialAdvanceSection extends StatelessWidget {
  const _MaterialAdvanceSection({
    required this.item,
    required this.formKey,
    required this.bankNameController,
    required this.bankRefController,
    required this.amountController,
    required this.isMutating,
    required this.onSubmit,
  });

  final OwnerDecisionItem item;
  final GlobalKey<FormState> formKey;
  final TextEditingController bankNameController;
  final TextEditingController bankRefController;
  final TextEditingController amountController;
  final bool isMutating;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    if (item.claimStatus == DecisionClaimStatus.paymentReceived) {
      return Card(
        color: AppColors.successLight,
        child: ListTile(
          leading: const Icon(Icons.verified_rounded, color: AppColors.success),
          title: const Text(
            'Material Advance Verified by Contractor',
            style: AppTypography.cardTitle,
          ),
          subtitle: Text(
            'Ref: ${item.paymentReferenceNumber ?? 'N/A'} · ${item.claimedAmount != null ? CurrencyFormatter.formatLkr(item.claimedAmount!) : ''}',
            style: AppTypography.caption,
          ),
        ),
      );
    }

    if (item.claimStatus == DecisionClaimStatus.paymentSent) {
      return Card(
        color: AppColors.warningLight,
        child: ListTile(
          leading: const Icon(
            Icons.hourglass_top_rounded,
            color: AppColors.warning,
          ),
          title: const Text(
            'Awaiting Contractor Bank Verification',
            style: AppTypography.cardTitle,
          ),
          subtitle: Text(
            'Recorded external transfer (${item.paymentBankName ?? 'Bank'} · Ref ${item.paymentReferenceNumber ?? ''}). BuildZync never processes bank transfers directly.',
            style: AppTypography.caption,
          ),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.space16),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Record External Material Advance Payment',
                style: AppTypography.cardTitle,
              ),
              const SizedBox(height: AppTokens.space4),
              const Text(
                'Transfers are made externally via your bank. Record your remittance reference below for contractor verification.',
                style: AppTypography.caption,
              ),
              const SizedBox(height: AppTokens.space12),
              TextFormField(
                key: const Key('advance_bank_name_field'),
                controller: bankNameController,
                decoration: const InputDecoration(
                  labelText: 'Bank Name *',
                  hintText: 'e.g., Commercial Bank',
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Enter bank name.' : null,
              ),
              const SizedBox(height: AppTokens.space12),
              TextFormField(
                key: const Key('advance_bank_ref_field'),
                controller: bankRefController,
                decoration: const InputDecoration(
                  labelText: 'Transfer Reference *',
                  hintText: 'e.g., CEFT-20261205-9912',
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Enter bank reference.'
                    : null,
              ),
              const SizedBox(height: AppTokens.space12),
              TextFormField(
                key: const Key('advance_amount_field'),
                controller: amountController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Amount Sent (LKR) *',
                  prefixText: 'LKR ',
                ),
                validator: (v) {
                  final parsed = int.tryParse(
                    (v ?? '').replaceAll(RegExp(r'[^0-9]'), ''),
                  );
                  if (parsed == null || parsed <= 0) {
                    return 'Enter a positive LKR amount.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppTokens.space16),
              ElevatedButton.icon(
                key: const Key('advance_record_submit_button'),
                onPressed: isMutating ? null : onSubmit,
                icon: const Icon(Icons.receipt_long_rounded),
                label: const Text('Record External Payment Sent'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
