import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_routes.dart';
import '../../../core/formatting/formatters.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/agreement.dart';
import '../../../shared/ai/pre_award_ai_widgets.dart';
import '../../../shared/widgets/document_preview_sheet.dart';
import '../../../shared/widgets/state_views.dart';
import '../../../shared/widgets/status_pill.dart';
import '../../projects/application/projects_provider.dart';
import '../application/agreement_provider.dart';

/// `OWN-SCR-017` — Contract Agreement Review & Dual Confirmation.
///
/// Implements the BuildZync 4-step Dual Digital Sign-Off protocol (`OWN-UC-022`,
/// `OWN-UC-023`, `T06`). A project transitions to `ACTIVE` ONLY when both Owner
/// and Contractor confirm the exact same immutable agreement version.
class AgreementReviewScreen extends ConsumerStatefulWidget {
  const AgreementReviewScreen({
    super.key,
    required this.projectId,
    this.quotationId,
  });

  final String projectId;
  final String? quotationId;

  @override
  ConsumerState<AgreementReviewScreen> createState() =>
      _AgreementReviewScreenState();
}

class _AgreementReviewScreenState extends ConsumerState<AgreementReviewScreen> {
  bool _hasAcceptedTerms = false;
  bool _isSubmitting = false;

  AgreementQuery get _query =>
      (projectId: widget.projectId, quotationId: widget.quotationId);

  int _resolveCurrentStep(Agreement agreement) {
    if (agreement.isBothPartiesConfirmed && agreement.isActivated) return 4;
    if (agreement.ownerConfirmed || agreement.contractorConfirmed) return 3;
    return 2;
  }

  Future<void> _confirmAsOwner(Agreement agreement) async {
    setState(() => _isSubmitting = true);
    try {
      final updated = await ref
          .read(agreementActionsProvider.notifier)
          .confirmAsOwner(
            projectId: widget.projectId,
            agreementId: agreement.id,
            expectedVersion: agreement.rowVersion,
            quotationId: widget.quotationId,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            updated.isBothPartiesConfirmed
                ? 'Agreement mutually confirmed. Project is now ACTIVE.'
                : 'Owner confirmation recorded. Awaiting contractor counter-sign.',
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

  Future<void> _returnForAmendment(Agreement agreement) async {
    final controller = TextEditingController();
    final formKey = GlobalKey<FormState>();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Return Agreement for Amendment'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Returning this agreement creates a new draft version and resets any existing confirmations.',
                style: AppTypography.secondaryBody,
              ),
              const SizedBox(height: AppTokens.space12),
              TextFormField(
                key: const Key('agreement_amendment_reason_field'),
                controller: controller,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Amendment Reason *',
                  hintText:
                      'e.g., Clarify defects liability retention and milestone dates.',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please provide a reason for amendment.';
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
            key: const Key('agreement_amendment_submit_button'),
            onPressed: () {
              if (formKey.currentState?.validate() ?? false) {
                Navigator.of(dialogContext).pop(true);
              }
            },
            child: const Text('Return for Amendment'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    setState(() => _isSubmitting = true);
    try {
      await ref
          .read(agreementActionsProvider.notifier)
          .returnForAmendment(
            projectId: widget.projectId,
            agreementId: agreement.id,
            reason: controller.text,
            expectedVersion: agreement.rowVersion,
            quotationId: widget.quotationId,
          );
      if (!mounted) return;
      setState(() => _hasAcceptedTerms = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Agreement returned for amendment. Confirmations have been reset.',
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
    final agreementAsync = ref.watch(agreementDetailProvider(_query));
    final projectAsync = ref.watch(projectDetailProvider(widget.projectId));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Agreement Review'),
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
      ),
      body: agreementAsync.when(
        loading: () =>
            const LoadingStateView(message: 'Loading contract agreement...'),
        error: (err, _) => ErrorStateView(
          message: err.toString(),
          onRetry: () => ref.invalidate(agreementDetailProvider(_query)),
        ),
        data: (agreement) {
          final projectTitle =
              projectAsync.valueOrNull?.title ?? 'Construction Project';
          final currentStep = _resolveCurrentStep(agreement);

          return ListView(
            padding: const EdgeInsets.all(AppTokens.space16),
            children: [
              _DualSignoffStepper(currentStep: currentStep),
              const SizedBox(height: AppTokens.space16),
              _ContractSummaryCard(
                projectTitle: projectTitle,
                agreement: agreement,
              ),
              const SizedBox(height: AppTokens.space12),
              _AgreementDocumentCard(
                agreement: agreement,
                onPreview: () => showDocumentPreviewSheet(
                  context,
                  title: agreement.agreementDocumentName,
                  type: 'document',
                  subtitle:
                      'Immutable Agreement v${agreement.version} · Quote v${agreement.quoteVersion}',
                ),
                onDownload: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Prepared ${agreement.agreementDocumentName} for download.',
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: AppTokens.space12),
              const _ContractClausesCard(),
              const SizedBox(height: AppTokens.space12),
              AiAgreementExplainerCard(agreementId: agreement.id),
              const SizedBox(height: AppTokens.space12),
              _DualConfirmationStatusCard(agreement: agreement),
              if (agreement.declineReason != null &&
                  agreement.declineReason!.isNotEmpty) ...[
                const SizedBox(height: AppTokens.space12),
                _AmendmentBanner(reason: agreement.declineReason!),
              ],
              const SizedBox(height: AppTokens.space16),
              if (agreement.isBothPartiesConfirmed) ...[
                _ActivatedWorkspaceBanner(
                  onOpenWorkspace: () => context.go(
                    AppRoutes.projectWorkspacePath(widget.projectId, tab: 0),
                  ),
                ),
              ] else ...[
                if (!agreement.ownerConfirmed) ...[
                  CheckboxListTile(
                    key: const Key('agreement_terms_checkbox'),
                    value: _hasAcceptedTerms,
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    activeColor: AppColors.primary,
                    title: Text(
                      'I have reviewed Agreement v${agreement.version} (${CurrencyFormatter.formatLkr(agreement.agreedTotal)}) and confirm these terms for project activation.',
                      style: AppTypography.secondaryBody,
                    ),
                    onChanged: _isSubmitting
                        ? null
                        : (value) =>
                              setState(() => _hasAcceptedTerms = value ?? false),
                  ),
                  const SizedBox(height: AppTokens.space12),
                  ElevatedButton.icon(
                    key: const Key('agreement_confirm_owner_button'),
                    onPressed: (_hasAcceptedTerms && !_isSubmitting)
                        ? () => _confirmAsOwner(agreement)
                        : null,
                    icon: const Icon(Icons.verified_user_outlined),
                    label: Text(
                      _isSubmitting
                          ? 'Recording Confirmation...'
                          : 'Confirm Agreement as Owner',
                    ),
                  ),
                  const SizedBox(height: AppTokens.space8),
                  OutlinedButton.icon(
                    key: const Key('agreement_return_amendment_button'),
                    onPressed: _isSubmitting
                        ? null
                        : () => _returnForAmendment(agreement),
                    icon: const Icon(Icons.edit_note_rounded),
                    label: const Text('Return for Amendment'),
                  ),
                ] else ...[
                  Card(
                    color: AppColors.warningLight,
                    child: Padding(
                      padding: const EdgeInsets.all(AppTokens.space16),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.hourglass_top_rounded,
                            color: AppColors.warning,
                          ),
                          const SizedBox(width: AppTokens.space12),
                          Expanded(
                            child: Text(
                              'Your confirmation is recorded. The Active Project Workspace will unlock as soon as ${agreement.contractorName} counter-signs Agreement v${agreement.version}.',
                              style: AppTypography.secondaryBody,
                            ),
                          ),
                        ],
                      ),
                    ),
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

class _DualSignoffStepper extends StatelessWidget {
  const _DualSignoffStepper({required this.currentStep});

  final int currentStep;

  @override
  Widget build(BuildContext context) {
    const labels = ['1. Terms', '2. PDF', '3. Dual Sign', '4. Active'];
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppTokens.space12,
          vertical: AppTokens.space12,
        ),
        child: Row(
          children: List.generate(labels.length, (index) {
            final stepNum = index + 1;
            final isDone = stepNum < currentStep || currentStep == 4;
            final isCurrent = stepNum == currentStep;
            final color = isDone
                ? AppColors.success
                : (isCurrent ? AppColors.primary : AppColors.textMuted);

            return Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircleAvatar(
                    radius: 13,
                    backgroundColor: color.withValues(alpha: 0.15),
                    child: isDone
                        ? Icon(Icons.check_rounded, size: 15, color: color)
                        : Text(
                            '$stepNum',
                            style: AppTypography.badge.copyWith(color: color),
                          ),
                  ),
                  const SizedBox(height: AppTokens.space4),
                  Text(
                    labels[index],
                    style: AppTypography.micro.copyWith(
                      color: color,
                      fontWeight: isCurrent || isDone
                          ? FontWeight.w700
                          : FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            );
          }),
        ),
      ),
    );
  }
}

class _ContractSummaryCard extends StatelessWidget {
  const _ContractSummaryCard({
    required this.projectTitle,
    required this.agreement,
  });

  final String projectTitle;
  final Agreement agreement;

  @override
  Widget build(BuildContext context) {
    return Card(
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
                      Text(projectTitle, style: AppTypography.cardTitle),
                      const SizedBox(height: AppTokens.space4),
                      Text(
                        'Contractor: ${agreement.contractorName}',
                        style: AppTypography.secondaryBody,
                      ),
                    ],
                  ),
                ),
                StatusPill(
                  label: agreement.isBothPartiesConfirmed
                      ? 'Active Contract'
                      : 'Pending Sign-Off',
                  foregroundColor: agreement.isBothPartiesConfirmed
                      ? AppColors.successBadgeText
                      : AppColors.warning,
                  backgroundColor: agreement.isBothPartiesConfirmed
                      ? AppColors.successLight
                      : AppColors.warningLight,
                ),
              ],
            ),
            const Divider(height: AppTokens.space24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Agreed Contract Total', style: AppTypography.caption),
                    const SizedBox(height: AppTokens.space4),
                    Text(
                      CurrencyFormatter.formatLkr(agreement.agreedTotal),
                      style: AppTypography.sectionHeading.copyWith(
                        color: AppColors.navy,
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('Immutable Version', style: AppTypography.caption),
                    const SizedBox(height: AppTokens.space4),
                    Text(
                      'Agreement v${agreement.version} · Quote v${agreement.quoteVersion}',
                      style: AppTypography.badge.copyWith(
                        color: AppColors.info,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AgreementDocumentCard extends StatelessWidget {
  const _AgreementDocumentCard({
    required this.agreement,
    required this.onPreview,
    required this.onDownload,
  });

  final Agreement agreement;
  final VoidCallback onPreview;
  final VoidCallback onDownload;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.space16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(
                  backgroundColor: AppColors.primaryLight,
                  child: Icon(
                    Icons.description_outlined,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: AppTokens.space12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Contract Agreement PDF', style: AppTypography.cardTitle),
                      const SizedBox(height: AppTokens.space4),
                      Text(
                        agreement.agreementDocumentName,
                        style: AppTypography.caption,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTokens.space12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    key: const Key('agreement_preview_pdf_button'),
                    onPressed: onPreview,
                    icon: const Icon(Icons.visibility_outlined, size: 18),
                    label: const Text('Preview PDF'),
                  ),
                ),
                const SizedBox(width: AppTokens.space8),
                Expanded(
                  child: OutlinedButton.icon(
                    key: const Key('agreement_download_pdf_button'),
                    onPressed: onDownload,
                    icon: const Icon(Icons.download_outlined, size: 18),
                    label: const Text('Download'),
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

class _ContractClausesCard extends StatelessWidget {
  const _ContractClausesCard();

  @override
  Widget build(BuildContext context) {
    const clauses = [
      (
        'Milestone-Gated Claims',
        'Stage payment claims require 100% Owner acceptance of PM-published milestone tasks.',
      ),
      (
        'External Bank Payments Only',
        'All payments occur via external bank transfer; BuildZync records receipts and contractor verification.',
      ),
      (
        'Controlled Scope Variations',
        'Variations apply to contract baseline once mutually approved with explicit LKR and schedule impact.',
      ),
      (
        'Digital Handover Closeout',
        'Project closes upon Owner acknowledgement of the final handover package and warranty documents.',
      ),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.space16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Key Contract Governance Terms', style: AppTypography.cardTitle),
            const SizedBox(height: AppTokens.space12),
            ...clauses.map(
              (clause) => Padding(
                padding: const EdgeInsets.only(bottom: AppTokens.space12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.check_circle_outline_rounded,
                      size: 18,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: AppTokens.space8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            clause.$1,
                            style: AppTypography.primaryBody.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(clause.$2, style: AppTypography.caption),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(AppTokens.space12),
              decoration: BoxDecoration(
                color: AppColors.infoLight,
                borderRadius: BorderRadius.circular(AppTokens.radiusInput),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.info_outline_rounded,
                    size: 18,
                    color: AppColors.info,
                  ),
                  const SizedBox(width: AppTokens.space8),
                  Expanded(
                    child: Text(
                      'Summary highlights are advisory only and do not replace legal review of the signed PDF.',
                      style: AppTypography.micro.copyWith(color: AppColors.navy),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DualConfirmationStatusCard extends StatelessWidget {
  const _DualConfirmationStatusCard({required this.agreement});

  final Agreement agreement;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.space16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Dual Digital Confirmation', style: AppTypography.cardTitle),
            const SizedBox(height: AppTokens.space12),
            _PartySignoffRow(
              roleLabel: 'Project Owner (You)',
              isConfirmed: agreement.ownerConfirmed,
              confirmedAt: agreement.ownerConfirmedAt,
            ),
            const Divider(height: AppTokens.space16),
            _PartySignoffRow(
              roleLabel: agreement.contractorName,
              isConfirmed: agreement.contractorConfirmed,
              confirmedAt: agreement.contractorConfirmedAt,
            ),
          ],
        ),
      ),
    );
  }
}

class _PartySignoffRow extends StatelessWidget {
  const _PartySignoffRow({
    required this.roleLabel,
    required this.isConfirmed,
    required this.confirmedAt,
  });

  final String roleLabel;
  final bool isConfirmed;
  final DateTime? confirmedAt;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          isConfirmed ? Icons.verified_rounded : Icons.schedule_rounded,
          color: isConfirmed ? AppColors.success : AppColors.warning,
        ),
        const SizedBox(width: AppTokens.space12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                roleLabel,
                style: AppTypography.primaryBody.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                isConfirmed && confirmedAt != null
                    ? 'Confirmed ${DateFormatter.formatDateTime(confirmedAt!)}'
                    : 'Awaiting digital confirmation',
                style: AppTypography.caption,
              ),
            ],
          ),
        ),
        StatusPill(
          label: isConfirmed ? 'Confirmed' : 'Pending',
          foregroundColor: isConfirmed
              ? AppColors.successBadgeText
              : AppColors.warning,
          backgroundColor: isConfirmed
              ? AppColors.successLight
              : AppColors.warningLight,
        ),
      ],
    );
  }
}

class _AmendmentBanner extends StatelessWidget {
  const _AmendmentBanner({required this.reason});

  final String reason;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.warningLight,
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.space16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Amendment Requested',
              style: AppTypography.cardTitle.copyWith(color: AppColors.navy),
            ),
            const SizedBox(height: AppTokens.space4),
            Text(reason, style: AppTypography.secondaryBody),
          ],
        ),
      ),
    );
  }
}

class _ActivatedWorkspaceBanner extends StatelessWidget {
  const _ActivatedWorkspaceBanner({required this.onOpenWorkspace});

  final VoidCallback onOpenWorkspace;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.successLight,
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.space16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.celebration_outlined,
                  color: AppColors.successBadgeText,
                ),
                const SizedBox(width: AppTokens.space8),
                Expanded(
                  child: Text(
                    'Project Activated!',
                    style: AppTypography.cardTitle.copyWith(
                      color: AppColors.successBadgeText,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTokens.space8),
            Text(
              'Both parties have confirmed this contract version. Your Active Project Workspace is now unlocked.',
              style: AppTypography.secondaryBody,
            ),
            const SizedBox(height: AppTokens.space16),
            ElevatedButton.icon(
              key: const Key('agreement_open_workspace_button'),
              onPressed: onOpenWorkspace,
              icon: const Icon(Icons.dashboard_customize_outlined),
              label: const Text('Open Active Project Workspace'),
            ),
          ],
        ),
      ),
    );
  }
}
