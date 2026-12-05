import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_routes.dart';
import '../../../core/formatting/formatters.dart';
import '../../../core/state/session_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/enums.dart';
import '../../../data/models/quotation.dart';
import '../../../shared/widgets/document_preview_sheet.dart';
import '../../../shared/widgets/state_views.dart';
import '../../../shared/widgets/status_pill.dart';
import '../application/quotations_provider.dart';

/// `OWN-SCR-016` — Quotation BOQ Detail, Attachments & Owner Actions
/// (`/project/:id/tenders/quotes/:quoteId` & `/quotation/:quoteId`).
class QuotationDetailScreen extends ConsumerStatefulWidget {
  const QuotationDetailScreen({
    super.key,
    required this.quotationId,
    this.projectId,
  });

  final String quotationId;
  final String? projectId;

  @override
  ConsumerState<QuotationDetailScreen> createState() =>
      _QuotationDetailScreenState();
}

class _QuotationDetailScreenState extends ConsumerState<QuotationDetailScreen> {
  final TextEditingController _clarificationController =
      TextEditingController();
  bool _isMutating = false;

  @override
  void dispose() {
    _clarificationController.dispose();
    super.dispose();
  }

  bool _isActionable(QuotationStatus status) {
    return status == QuotationStatus.submitted ||
        status == QuotationStatus.underReview ||
        status == QuotationStatus.revised ||
        status == QuotationStatus.preferred;
  }

  Future<void> _sendClarification(Quotation quote) async {
    final text = _clarificationController.text.trim();
    if (text.isEmpty) return;

    final ownerName = ref.read(sessionProvider).user?.name ?? 'Project Owner';
    setState(() => _isMutating = true);
    try {
      await ref
          .read(quotationActionsProvider.notifier)
          .postClarification(
            projectId: quote.projectId,
            quotationId: quote.id,
            senderName: ownerName,
            message: text,
          );
      _clarificationController.clear();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      if (mounted) {
        setState(() => _isMutating = false);
      }
    }
  }

  Future<void> _confirmAccept(Quotation quote) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Select Contractor & Proceed to Agreement?'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'You are selecting ${quote.contractorName} (v${quote.version}) for ${CurrencyFormatter.formatLkr(quote.totalAmount)}.',
                style: AppTypography.secondaryBody,
              ),
              const SizedBox(height: AppTokens.space8),
              if (quote.hasUnpricedItems)
                Container(
                  padding: const EdgeInsets.all(AppTokens.space8),
                  decoration: BoxDecoration(
                    color: AppColors.warningLight,
                    borderRadius: BorderRadius.circular(AppTokens.radiusInput),
                  ),
                  child: const Text(
                    'Note: This quotation contains unpriced BOQ items. Those allowances are excluded from the contract sum.',
                    style: AppTypography.caption,
                  ),
                ),
              const SizedBox(height: AppTokens.space8),
              const Text(
                'Selecting a bid creates the Agreement Draft. Project execution starts only after both parties confirm the Agreement.',
                style: AppTypography.caption,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              key: const Key('accept_quote_confirm_button'),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Accept & Review Agreement'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;
    setState(() => _isMutating = true);
    try {
      await ref
          .read(quotationActionsProvider.notifier)
          .acceptQuotation(projectId: quote.projectId, quotationId: quote.id);
      if (!mounted) return;
      context.push(AppRoutes.agreementSelectPath(quote.projectId, quote.id));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      if (mounted) {
        setState(() => _isMutating = false);
      }
    }
  }

  Future<void> _confirmRequestRevision(Quotation quote) async {
    final reasonController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Request Quotation Revision'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tell ${quote.contractorName} what needs to be updated or priced in their next BOQ revision.',
                  style: AppTypography.secondaryBody,
                ),
                const SizedBox(height: AppTokens.space12),
                TextFormField(
                  key: const Key('revision_reason_field'),
                  controller: reasonController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Revision Notes *',
                    hintText: 'e.g., Please price solar provision and clarify tiling allowance.',
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Revision notes are required.';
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
              key: const Key('revision_confirm_button'),
              onPressed: () {
                if (formKey.currentState?.validate() ?? false) {
                  Navigator.of(dialogContext).pop(true);
                }
              },
              child: const Text('Send Revision Request'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;
    final ownerName = ref.read(sessionProvider).user?.name ?? 'Project Owner';
    setState(() => _isMutating = true);
    try {
      await ref
          .read(quotationActionsProvider.notifier)
          .requestRevision(
            projectId: quote.projectId,
            quotationId: quote.id,
            reason: reasonController.text,
            ownerName: ownerName,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Revision request sent to contractor.'),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      if (mounted) {
        setState(() => _isMutating = false);
      }
    }
  }

  Future<void> _confirmReject(Quotation quote) async {
    final reasonController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Reject Quotation?'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Confirm rejecting ${quote.contractorName}\'s quotation v${quote.version}. This action is recorded in the tender audit log.',
                  style: AppTypography.secondaryBody,
                ),
                const SizedBox(height: AppTokens.space12),
                TextFormField(
                  key: const Key('reject_reason_field'),
                  controller: reasonController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Rejection Reason *',
                    hintText: 'e.g., Exceeds budget / incomplete scope coverage',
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
              key: const Key('reject_confirm_button'),
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
              onPressed: () {
                if (formKey.currentState?.validate() ?? false) {
                  Navigator.of(dialogContext).pop(true);
                }
              },
              child: const Text('Confirm Reject'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;
    setState(() => _isMutating = true);
    try {
      await ref
          .read(quotationActionsProvider.notifier)
          .rejectQuotation(
            projectId: quote.projectId,
            quotationId: quote.id,
            reason: reasonController.text,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Quotation rejected.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      if (mounted) {
        setState(() => _isMutating = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final quoteAsync = ref.watch(quotationDetailProvider(widget.quotationId));

    return Scaffold(
      appBar: AppBar(title: const Text('Quotation BOQ Detail')),
      body: quoteAsync.when(
        loading: () => const LoadingStateView(message: 'Loading quotation...'),
        error: (error, _) => ErrorStateView(
          message: error.toString(),
          onRetry: () =>
              ref.invalidate(quotationDetailProvider(widget.quotationId)),
        ),
        data: (quote) {
          if (quote == null) {
            return const EmptyStateView(
              icon: Icons.description_outlined,
              title: 'Quotation not found',
              message: 'This quotation version could not be loaded.',
            );
          }

          final actionable = _isActionable(quote.status);

          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(AppTokens.space16),
                  children: [
                    Card(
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
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        quote.contractorName,
                                        style: AppTypography.cardTitle,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'Quote v${quote.version} · Scope v${quote.scopeVersion}',
                                        style: AppTypography.caption,
                                      ),
                                    ],
                                  ),
                                ),
                                StatusPill.forQuotationStatus(quote.status),
                              ],
                            ),
                            const SizedBox(height: AppTokens.space12),
                            Text(
                              CurrencyFormatter.formatLkr(quote.totalAmount),
                              style: AppTypography.displayHero.copyWith(
                                color: AppColors.navy,
                              ),
                            ),
                            const SizedBox(height: AppTokens.space8),
                            Text(
                              'Duration: ${quote.durationMonths} months (${DateFormatter.formatShortDate(quote.proposedStartDate)} – ${DateFormatter.formatShortDate(quote.proposedEndDate)})',
                              style: AppTypography.secondaryBody,
                            ),
                            Text(
                              'Valid until ${DateFormatter.formatDate(quote.validityDate)} · Submitted ${DateFormatter.formatDate(quote.submittedAt)}',
                              style: AppTypography.caption,
                            ),
                            const SizedBox(height: AppTokens.space8),
                            const Text(
                              'Read-only contractor proposal — Owner cannot modify BOQ pricing directly.',
                              style: AppTypography.micro,
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (quote.status == QuotationStatus.selected) ...[
                      const SizedBox(height: AppTokens.space12),
                      Card(
                        color: AppColors.successLight,
                        child: ListTile(
                          leading: const Icon(
                            Icons.handshake_outlined,
                            color: AppColors.success,
                          ),
                          title: const Text(
                            'Quotation Selected',
                            style: AppTypography.cardTitle,
                          ),
                          subtitle: const Text(
                            'Proceed to Agreement Review & Dual Confirmation to activate this project.',
                            style: AppTypography.caption,
                          ),
                          trailing: ElevatedButton(
                            onPressed: () => context.push(
                              AppRoutes.agreementSelectPath(
                                quote.projectId,
                                quote.id,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size(0, 36),
                            ),
                            child: const Text('Agreement'),
                          ),
                        ),
                      ),
                    ],
                    if (quote.hasUnpricedItems || quote.exclusions.isNotEmpty) ...[
                      const SizedBox(height: AppTokens.space12),
                      _BoqRiskCard(quote: quote),
                    ],
                    const SizedBox(height: AppTokens.space16),
                    Text(
                      'Itemized BOQ Breakdown (${quote.lineItems.length})',
                      style: AppTypography.sectionHeading,
                    ),
                    const SizedBox(height: AppTokens.space8),
                    ...quote.lineItems.map(
                      (item) => Card(
                        child: Padding(
                          padding: const EdgeInsets.all(AppTokens.space12),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.title,
                                      style: AppTypography.primaryBody.copyWith(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      item.description,
                                      style: AppTypography.caption,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: AppTokens.space12),
                              if (item.isUnpriced)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppTokens.space8,
                                    vertical: AppTokens.space4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.warningLight,
                                    borderRadius: BorderRadius.circular(
                                      AppTokens.radiusFull,
                                    ),
                                    border: Border.all(
                                      color: AppColors.warningBorder,
                                    ),
                                  ),
                                  child: Text(
                                    'Unpriced',
                                    style: AppTypography.badge.copyWith(
                                      color: AppColors.warning,
                                    ),
                                  ),
                                )
                              else
                                Text(
                                  CurrencyFormatter.formatLkr(item.amount!),
                                  style: AppTypography.primaryBody.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppTokens.space16),
                    _InclusionsExclusionsCard(quote: quote),
                    const SizedBox(height: AppTokens.space16),
                    Text(
                      'Quotation Attachments (${quote.attachments.length})',
                      style: AppTypography.sectionHeading,
                    ),
                    const SizedBox(height: AppTokens.space8),
                    if (quote.attachments.isEmpty)
                      const Card(
                        child: Padding(
                          padding: EdgeInsets.all(AppTokens.space12),
                          child: Text(
                            'No PDF attachments uploaded by contractor.',
                            style: AppTypography.caption,
                          ),
                        ),
                      )
                    else
                      ...quote.attachments.map(
                        (attachment) => Card(
                          child: ListTile(
                            leading: const Icon(
                              Icons.picture_as_pdf_outlined,
                              color: AppColors.primary,
                            ),
                            title: Text(
                              attachment.name,
                              style: AppTypography.primaryBody,
                            ),
                            subtitle: const Text(
                              'Tap to preview contractor document',
                              style: AppTypography.caption,
                            ),
                            trailing: const Icon(Icons.visibility_outlined),
                            onTap: () => showDocumentPreviewSheet(
                              context,
                              title: attachment.name,
                              type: attachment.type,
                              sizeBytes: attachment.sizeBytes,
                              path: attachment.path,
                            ),
                          ),
                        ),
                      ),
                    const SizedBox(height: AppTokens.space16),
                    Text(
                      'Clarification Dialogue (${quote.clarifications.length})',
                      style: AppTypography.sectionHeading,
                    ),
                    const SizedBox(height: AppTokens.space8),
                    ...quote.clarifications.map(
                      (entry) => Card(
                        color: entry.senderRole == 'Owner'
                            ? AppColors.primaryLight
                            : AppColors.surface,
                        child: Padding(
                          padding: const EdgeInsets.all(AppTokens.space12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '${entry.senderName} (${entry.senderRole})',
                                    style: AppTypography.badge.copyWith(
                                      color: AppColors.navy,
                                    ),
                                  ),
                                  Text(
                                    DateFormatter.formatShortDate(
                                      entry.timestamp,
                                    ),
                                    style: AppTypography.micro,
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppTokens.space4),
                              Text(
                                entry.message,
                                style: AppTypography.secondaryBody,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppTokens.space8),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            key: const Key('clarification_input_field'),
                            controller: _clarificationController,
                            decoration: const InputDecoration(
                              hintText: 'Ask a BOQ clarification question...',
                            ),
                          ),
                        ),
                        const SizedBox(width: AppTokens.space8),
                        IconButton.filled(
                          key: const Key('clarification_send_button'),
                          style: IconButton.styleFrom(
                            backgroundColor: AppColors.navy,
                          ),
                          onPressed: _isMutating
                              ? null
                              : () => _sendClarification(quote),
                          icon: const Icon(Icons.send_rounded),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppTokens.space24),
                  ],
                ),
              ),
              if (actionable)
                SafeArea(
                  top: false,
                  child: Container(
                    padding: const EdgeInsets.all(AppTokens.space12),
                    decoration: const BoxDecoration(
                      color: AppColors.surface,
                      border: Border(
                        top: BorderSide(color: AppColors.cardBorder),
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ElevatedButton.icon(
                          key: const Key('quotation_accept_button'),
                          onPressed: _isMutating
                              ? null
                              : () => _confirmAccept(quote),
                          icon: const Icon(Icons.check_circle_outline, size: 18),
                          label: const Text('Accept & Proceed to Agreement'),
                        ),
                        const SizedBox(height: AppTokens.space8),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                key: const Key(
                                  'quotation_request_revision_button',
                                ),
                                onPressed: _isMutating
                                    ? null
                                    : () => _confirmRequestRevision(quote),
                                child: const Text('Request Revision'),
                              ),
                            ),
                            const SizedBox(width: AppTokens.space8),
                            Expanded(
                              child: OutlinedButton(
                                key: const Key('quotation_reject_button'),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.error,
                                  side: const BorderSide(
                                    color: AppColors.error,
                                  ),
                                ),
                                onPressed: _isMutating
                                    ? null
                                    : () => _confirmReject(quote),
                                child: const Text('Reject'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _BoqRiskCard extends StatelessWidget {
  const _BoqRiskCard({required this.quote});

  final Quotation quote;

  @override
  Widget build(BuildContext context) {
    final unpricedCount = quote.lineItems.where((i) => i.isUnpriced).length;
    return Container(
      padding: const EdgeInsets.all(AppTokens.space16),
      decoration: BoxDecoration(
        color: AppColors.warningLight,
        borderRadius: BorderRadius.circular(AppTokens.radiusCard),
        border: Border.all(color: AppColors.warningBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.warning_amber_rounded,
                size: 18,
                color: AppColors.warning,
              ),
              const SizedBox(width: AppTokens.space8),
              Text(
                'BOQ Risk & Unpriced Check (Advisory)',
                style: AppTypography.cardTitle.copyWith(color: AppColors.navy),
              ),
            ],
          ),
          const SizedBox(height: AppTokens.space8),
          if (unpricedCount > 0)
            Text(
              '• $unpricedCount BOQ line item(s) marked Unpriced (null) — these are NOT included in the total LKR contract sum.',
              style: AppTypography.secondaryBody,
            ),
          if (quote.exclusions.isNotEmpty)
            Text(
              '• ${quote.exclusions.length} explicit exclusion(s) listed by contractor.',
              style: AppTypography.secondaryBody,
            ),
        ],
      ),
    );
  }
}

class _InclusionsExclusionsCard extends StatelessWidget {
  const _InclusionsExclusionsCard({required this.quote});

  final Quotation quote;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.space16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Inclusions', style: AppTypography.cardTitle),
            const SizedBox(height: AppTokens.space4),
            ...quote.inclusions.map(
              (inc) => Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.check_rounded,
                      size: 16,
                      color: AppColors.success,
                    ),
                    const SizedBox(width: AppTokens.space8),
                    Expanded(
                      child: Text(inc, style: AppTypography.secondaryBody),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppTokens.space12),
            const Text('Exclusions', style: AppTypography.cardTitle),
            const SizedBox(height: AppTokens.space4),
            ...quote.exclusions.map(
              (exc) => Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.remove_circle_outline_rounded,
                      size: 16,
                      color: AppColors.error,
                    ),
                    const SizedBox(width: AppTokens.space8),
                    Expanded(
                      child: Text(exc, style: AppTypography.secondaryBody),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
