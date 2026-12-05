import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/formatting/formatters.dart';
import '../../../core/money/money.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/enums.dart';
import '../../../data/models/finance.dart';
import '../../../shared/widgets/document_preview_sheet.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/state_views.dart';
import '../../../shared/widgets/status_pill.dart';
import '../application/finance_provider.dart';

/// `OWN-SCR-024` — Milestone Claim Detail & External Bank Receipt Upload
/// (`/project/:id/finance/claim/:claimId`).
class MilestoneClaimDetailScreen extends ConsumerStatefulWidget {
  const MilestoneClaimDetailScreen({
    super.key,
    required this.projectId,
    required this.claimId,
  });

  final String projectId;
  final String claimId;

  @override
  ConsumerState<MilestoneClaimDetailScreen> createState() =>
      _MilestoneClaimDetailScreenState();
}

class _MilestoneClaimDetailScreenState
    extends ConsumerState<MilestoneClaimDetailScreen> {
  bool _isSubmitting = false;

  ClaimQuery get _query =>
      (projectId: widget.projectId, claimId: widget.claimId);

  Future<void> _approveClaim(MilestoneClaim claim) async {
    setState(() => _isSubmitting = true);
    try {
      await ref
          .read(financeActionsProvider.notifier)
          .approveClaim(
            projectId: widget.projectId,
            claimId: claim.id,
            expectedVersion: claim.rowVersion,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Claim approved. You can now record your external bank transfer proof.',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _rejectOrDisputeClaim(
    MilestoneClaim claim, {
    required bool isDispute,
  }) async {
    final controller = TextEditingController();
    final formKey = GlobalKey<FormState>();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(isDispute ? 'Dispute Claim' : 'Reject Claim'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isDispute
                    ? 'Explain the discrepancy in this claim valuation or payment record.'
                    : 'Provide a reason for rejecting this claim so the contractor can revise it.',
                style: AppTypography.secondaryBody,
              ),
              const SizedBox(height: AppTokens.space12),
              TextFormField(
                key: const Key('claim_reject_reason_field'),
                controller: controller,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Reason *'),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'A reason is required.';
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
            key: const Key('claim_reject_confirm_button'),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () {
              if (formKey.currentState?.validate() ?? false) {
                Navigator.of(dialogContext).pop(true);
              }
            },
            child: Text(isDispute ? 'Submit Dispute' : 'Reject Claim'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    setState(() => _isSubmitting = true);
    try {
      await ref
          .read(financeActionsProvider.notifier)
          .rejectOrDisputeClaim(
            projectId: widget.projectId,
            claimId: claim.id,
            reason: controller.text,
            isDispute: isDispute,
            expectedVersion: claim.rowVersion,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isDispute ? 'Claim marked as disputed.' : 'Claim rejected.',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _openRecordExternalPaymentSheet(MilestoneClaim claim) async {
    final amountController = TextEditingController(
      text: claim.claimAmount.wholeMajorUnits.toString(),
    );
    final refController = TextEditingController();
    final receiptController = TextEditingController(
      text: 'Bank_Transfer_Slip_${claim.claimNumber}.pdf',
    );
    var selectedMethod = 'Bank Transfer';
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
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                AppTokens.space20,
                AppTokens.space20,
                AppTokens.space20,
                MediaQuery.of(sheetContext).viewInsets.bottom +
                    AppTokens.space20,
              ),
              child: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Record External Payment Sent',
                        style: AppTypography.sectionHeading,
                      ),
                      const SizedBox(height: AppTokens.space4),
                      Text(
                        'BuildZync does not process bank transfers. Record your external bank slip below for Contractor PM bank verification.',
                        style: AppTypography.caption,
                      ),
                      const SizedBox(height: AppTokens.space16),
                      DropdownButtonFormField<String>(
                        initialValue: selectedMethod,
                        decoration: const InputDecoration(
                          labelText: 'Payment Method',
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'Bank Transfer',
                            child: Text('Bank Transfer (CEFTS / SLIPS)'),
                          ),
                          DropdownMenuItem(
                            value: 'Online Deposit',
                            child: Text('Online Bank Deposit'),
                          ),
                          DropdownMenuItem(
                            value: 'Cheque',
                            child: Text('Crossed Bank Cheque'),
                          ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setSheetState(() => selectedMethod = value);
                          }
                        },
                      ),
                      const SizedBox(height: AppTokens.space12),
                      TextFormField(
                        key: const Key('payment_ref_field'),
                        controller: refController,
                        decoration: const InputDecoration(
                          labelText: 'Bank Reference Number *',
                          hintText: 'e.g., COMB-20261205-99104',
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Bank reference number is required.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: AppTokens.space12),
                      TextFormField(
                        key: const Key('payment_amount_field'),
                        controller: amountController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Amount Sent (LKR) *',
                        ),
                        validator: (value) {
                          final cleaned = (value ?? '').replaceAll(',', '').trim();
                          final parsed = int.tryParse(cleaned);
                          if (parsed == null || parsed <= 0) {
                            return 'Enter a valid LKR amount.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: AppTokens.space12),
                      TextFormField(
                        key: const Key('payment_receipt_field'),
                        controller: receiptController,
                        decoration: const InputDecoration(
                          labelText: 'Attached Bank Receipt File',
                          prefixIcon: Icon(Icons.attach_file_rounded),
                        ),
                      ),
                      const SizedBox(height: AppTokens.space16),
                      ElevatedButton.icon(
                        key: const Key('payment_submit_button'),
                        onPressed: () {
                          if (formKey.currentState?.validate() ?? false) {
                            Navigator.of(sheetContext).pop(true);
                          }
                        },
                        icon: const Icon(Icons.upload_file_outlined),
                        label: const Text('Record External Payment Proof'),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    if (confirmed != true) return;
    final majorAmount = int.parse(
      amountController.text.replaceAll(',', '').trim(),
    );

    setState(() => _isSubmitting = true);
    try {
      await ref
          .read(financeActionsProvider.notifier)
          .recordExternalPaymentSent(
            projectId: widget.projectId,
            claimId: claim.id,
            amountSent: Money.fromMajorUnits(majorAmount),
            paymentMethod: selectedMethod,
            referenceNumber: refController.text,
            dateSent: DateTime.now().toUtc(),
            receiptDocumentName: receiptController.text,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'External payment proof recorded. Awaiting contractor bank verification.',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final claimAsync = ref.watch(claimDetailProvider(_query));
    final paymentsAsync = ref.watch(claimPaymentsProvider(_query));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Milestone Claim Detail'),
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
      ),
      body: claimAsync.when(
        loading: () => const LoadingStateView(message: 'Loading claim...'),
        error: (err, _) => ErrorStateView(
          message: err.toString(),
          onRetry: () {
            ref.invalidate(claimDetailProvider(_query));
            ref.invalidate(claimPaymentsProvider(_query));
          },
        ),
        data: (claim) {
          if (claim == null) {
            return const EmptyStateView(
              icon: Icons.receipt_long_outlined,
              title: 'Claim not found',
              message: 'This milestone claim could not be found.',
            );
          }
          final payments = paymentsAsync.valueOrNull ?? const [];

          return ListView(
            padding: const EdgeInsets.all(AppTokens.space16),
            children: [
              _ClaimHeaderCard(claim: claim),
              const SizedBox(height: AppTokens.space12),
              _ClaimCostBreakdownCard(claim: claim),
              const SizedBox(height: AppTokens.space12),
              _ClaimEvidenceCard(claim: claim),
              if (claim.rejectionReason != null &&
                  claim.rejectionReason!.isNotEmpty) ...[
                const SizedBox(height: AppTokens.space12),
                Card(
                  color: AppColors.errorLight,
                  child: Padding(
                    padding: const EdgeInsets.all(AppTokens.space16),
                    child: Text(
                      'Owner Note: ${claim.rejectionReason}',
                      style: AppTypography.secondaryBody.copyWith(
                        color: AppColors.error,
                      ),
                    ),
                  ),
                ),
              ],
              if (payments.isNotEmpty) ...[
                const SizedBox(height: AppTokens.space20),
                const SectionHeader(
                  title: 'Recorded External Payments',
                  subtitle: 'Contractor bank verification status',
                ),
                const SizedBox(height: AppTokens.space8),
                ...payments.map((p) => _PaymentVerificationBanner(payment: p)),
              ],
              const SizedBox(height: AppTokens.space20),
              if (claim.status == ClaimStatus.submitted ||
                  claim.status == ClaimStatus.clarificationRequested) ...[
                ElevatedButton.icon(
                  key: const Key('claim_approve_button'),
                  onPressed: _isSubmitting ? null : () => _approveClaim(claim),
                  icon: const Icon(Icons.check_circle_outline_rounded),
                  label: const Text('Approve Claim'),
                ),
                const SizedBox(height: AppTokens.space8),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        key: const Key('claim_reject_button'),
                        onPressed: _isSubmitting
                            ? null
                            : () => _rejectOrDisputeClaim(
                                claim,
                                isDispute: false,
                              ),
                        icon: const Icon(
                          Icons.close_rounded,
                          color: AppColors.error,
                        ),
                        label: const Text('Reject'),
                      ),
                    ),
                    const SizedBox(width: AppTokens.space8),
                    Expanded(
                      child: OutlinedButton.icon(
                        key: const Key('claim_dispute_button'),
                        onPressed: _isSubmitting
                            ? null
                            : () => _rejectOrDisputeClaim(
                                claim,
                                isDispute: true,
                              ),
                        icon: const Icon(
                          Icons.report_problem_outlined,
                          color: AppColors.warning,
                        ),
                        label: const Text('Dispute'),
                      ),
                    ),
                  ],
                ),
              ] else if (claim.status == ClaimStatus.approved) ...[
                ElevatedButton.icon(
                  key: const Key('claim_record_payment_button'),
                  onPressed: _isSubmitting
                      ? null
                      : () => _openRecordExternalPaymentSheet(claim),
                  icon: const Icon(Icons.account_balance_outlined),
                  label: const Text('Record External Payment Sent'),
                ),
              ] else if (claim.status == ClaimStatus.paidSent) ...[
                OutlinedButton.icon(
                  onPressed: _isSubmitting
                      ? null
                      : () => _openRecordExternalPaymentSheet(claim),
                  icon: const Icon(Icons.add_card_outlined),
                  label: const Text('Attach Additional Remittance Proof'),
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

class _ClaimHeaderCard extends StatelessWidget {
  const _ClaimHeaderCard({required this.claim});

  final MilestoneClaim claim;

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
                  claim.claimNumber.isNotEmpty ? claim.claimNumber : claim.id,
                  style: AppTypography.badge.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                StatusPill.forClaimStatus(claim.status),
              ],
            ),
            const SizedBox(height: AppTokens.space8),
            Text(claim.milestoneTitle, style: AppTypography.sectionHeading),
            const SizedBox(height: AppTokens.space12),
            Text(
              CurrencyFormatter.formatLkr(claim.claimAmount),
              style: AppTypography.mainScreenHeading.copyWith(
                color: AppColors.navy,
              ),
            ),
            const SizedBox(height: AppTokens.space4),
            Text(
              'Submitted ${DateFormatter.formatDateTime(claim.submittedAt)}',
              style: AppTypography.caption,
            ),
          ],
        ),
      ),
    );
  }
}

class _ClaimCostBreakdownCard extends StatelessWidget {
  const _ClaimCostBreakdownCard({required this.claim});

  final MilestoneClaim claim;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.space16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('3-Category Cost Breakdown', style: AppTypography.cardTitle),
            const SizedBox(height: AppTokens.space12),
            _BreakdownRow(
              label: 'Planned Base Cost',
              value: CurrencyFormatter.formatLkr(claim.plannedBaseCost),
            ),
            const SizedBox(height: AppTokens.space8),
            _BreakdownRow(
              label: 'Approved Variation Extra',
              value: CurrencyFormatter.formatLkr(claim.variationExtraCost),
            ),
            const SizedBox(height: AppTokens.space8),
            _BreakdownRow(
              label: 'Unforeseen Extra',
              value: CurrencyFormatter.formatLkr(claim.unforeseenExtraCost),
            ),
            const Divider(height: AppTokens.space20),
            _BreakdownRow(
              label: 'Total Claim Amount',
              value: CurrencyFormatter.formatLkr(claim.claimAmount),
              isBold: true,
            ),
            if (claim.extraCostReason != null &&
                claim.extraCostReason!.isNotEmpty) ...[
              const SizedBox(height: AppTokens.space12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppTokens.space12),
                decoration: BoxDecoration(
                  color: AppColors.warningLight,
                  borderRadius: BorderRadius.circular(AppTokens.radiusInput),
                ),
                child: Text(
                  'Extra Cost Justification: ${claim.extraCostReason}',
                  style: AppTypography.caption.copyWith(color: AppColors.navy),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _BreakdownRow extends StatelessWidget {
  const _BreakdownRow({
    required this.label,
    required this.value,
    this.isBold = false,
  });

  final String label;
  final String value;
  final bool isBold;

  @override
  Widget build(BuildContext context) {
    final style = isBold
        ? AppTypography.primaryBody.copyWith(fontWeight: FontWeight.w700)
        : AppTypography.secondaryBody;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: style),
        Text(value, style: style),
      ],
    );
  }
}

class _ClaimEvidenceCard extends StatelessWidget {
  const _ClaimEvidenceCard({required this.claim});

  final MilestoneClaim claim;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.space16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Contractor Claim Proof', style: AppTypography.cardTitle),
            const SizedBox(height: AppTokens.space4),
            Text(
              claim.supportingEvidenceTitle,
              style: AppTypography.secondaryBody,
            ),
            if (claim.evidenceFiles.isNotEmpty) ...[
              const SizedBox(height: AppTokens.space12),
              ...claim.evidenceFiles.map(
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
                    subtitle: 'Claim Supporting Evidence',
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PaymentVerificationBanner extends StatelessWidget {
  const _PaymentVerificationBanner({required this.payment});

  final ExternalPaymentRecord payment;

  @override
  Widget build(BuildContext context) {
    final verified = payment.contractorAcknowledged;
    return Card(
      color: verified ? AppColors.successLight : AppColors.warningLight,
      margin: const EdgeInsets.only(bottom: AppTokens.space8),
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.space16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  verified
                      ? Icons.verified_rounded
                      : Icons.hourglass_top_rounded,
                  color: verified
                      ? AppColors.successBadgeText
                      : AppColors.warning,
                ),
                const SizedBox(width: AppTokens.space8),
                Expanded(
                  child: Text(
                    verified
                        ? 'Bank Receipt Verified by Contractor'
                        : 'Awaiting Contractor Bank Verification',
                    style: AppTypography.cardTitle.copyWith(
                      color: AppColors.navy,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTokens.space8),
            Text(
              'Amount Sent: ${CurrencyFormatter.formatLkr(payment.amountSent)}\n'
              'Method: ${payment.paymentMethod} · Ref: ${payment.referenceNumber}\n'
              'Date Sent: ${DateFormatter.formatDateTime(payment.dateSent)}',
              style: AppTypography.caption.copyWith(color: AppColors.navy),
            ),
            if (payment.receiptDocumentName != null) ...[
              const SizedBox(height: AppTokens.space8),
              OutlinedButton.icon(
                onPressed: () => showDocumentPreviewSheet(
                  context,
                  title: payment.receiptDocumentName!,
                  type: 'document',
                  subtitle: 'External Bank Transfer Slip',
                ),
                icon: const Icon(Icons.receipt_outlined, size: 16),
                label: Text('View ${payment.receiptDocumentName}'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
