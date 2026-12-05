import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_routes.dart';
import '../../../core/formatting/formatters.dart';
import '../../../core/money/money.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/finance.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/state_views.dart';
import '../../../shared/widgets/status_pill.dart';
import '../application/workspace_provider.dart';

/// `OWN-SCR-023` — Workspace Tab 3: Finance & Claims (`/project/:id/workspace?tab=3`).
class FinanceTabView extends ConsumerWidget {
  const FinanceTabView({super.key, required this.projectId});

  final String projectId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final financeAsync = ref.watch(projectFinanceSummaryProvider(projectId));

    return financeAsync.when(
      loading: () =>
          const LoadingStateView(message: 'Loading financial ledger...'),
      error: (err, _) => ErrorStateView(
        message: err.toString(),
        onRetry: () => ref.invalidate(projectFinanceSummaryProvider(projectId)),
      ),
      data: (summary) {
        return RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () async {
            ref.invalidate(projectFinanceSummaryProvider(projectId));
            await ref.read(projectFinanceSummaryProvider(projectId).future);
          },
          child: ListView(
            padding: const EdgeInsets.all(AppTokens.space16),
            children: [
              _ContractFinancialSummaryCard(
                approvedContract: summary.approvedContract,
                verifiedPaid: summary.verifiedPaidTotal,
                pendingVerification: summary.pendingVerificationTotal,
                remainingBalance: summary.remainingBalance,
              ),
              const SizedBox(height: AppTokens.space12),
              _ThreeCategoryCostRow(
                planned: summary.plannedCategoryTotal,
                variation: summary.variationCategoryTotal,
                unforeseen: summary.unforeseenCategoryTotal,
              ),
              const SizedBox(height: AppTokens.space20),
              SectionHeader(
                title: 'Milestone & Advance Claims',
                subtitle:
                    '${summary.claims.length} claim(s) recorded under this contract',
              ),
              const SizedBox(height: AppTokens.space8),
              if (summary.claims.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(AppTokens.space16),
                    child: Text(
                      'No milestone claims have been submitted yet.',
                      style: AppTypography.secondaryBody,
                    ),
                  ),
                )
              else
                ...summary.claims.map(
                  (claim) => _ClaimListCard(projectId: projectId, claim: claim),
                ),
              const SizedBox(height: AppTokens.space20),
              SectionHeader(
                title: 'External Payment Ledger',
                subtitle:
                    'Payments made externally via bank transfer & contractor verification',
              ),
              const SizedBox(height: AppTokens.space8),
              if (summary.payments.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(AppTokens.space16),
                    child: Text(
                      'No external bank transfers recorded yet.',
                      style: AppTypography.secondaryBody,
                    ),
                  ),
                )
              else
                ...summary.payments.map(
                  (payment) => _PaymentLedgerCard(payment: payment),
                ),
              const SizedBox(height: AppTokens.space24),
            ],
          ),
        );
      },
    );
  }
}

class _ContractFinancialSummaryCard extends StatelessWidget {
  const _ContractFinancialSummaryCard({
    required this.approvedContract,
    required this.verifiedPaid,
    required this.pendingVerification,
    required this.remainingBalance,
  });

  final Money approvedContract;
  final Money verifiedPaid;
  final Money pendingVerification;
  final Money remainingBalance;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.navy,
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.space16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Approved Contract Value',
              style: AppTypography.caption.copyWith(
                color: AppColors.textMutedOnDark,
              ),
            ),
            const SizedBox(height: AppTokens.space4),
            Text(
              CurrencyFormatter.formatLkr(approvedContract),
              style: AppTypography.mainScreenHeading.copyWith(
                color: AppColors.textOnDark,
              ),
            ),
            const SizedBox(height: AppTokens.space16),
            Row(
              children: [
                Expanded(
                  child: _DarkMetric(
                    label: 'Verified Paid',
                    value: CurrencyFormatter.formatLkrCompact(verifiedPaid),
                    accent: AppColors.success,
                  ),
                ),
                Expanded(
                  child: _DarkMetric(
                    label: 'Pending Verification',
                    value: CurrencyFormatter.formatLkrCompact(
                      pendingVerification,
                    ),
                    accent: AppColors.warning,
                  ),
                ),
                Expanded(
                  child: _DarkMetric(
                    label: 'Remaining',
                    value: CurrencyFormatter.formatLkrCompact(remainingBalance),
                    accent: AppColors.textOnDark,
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

class _DarkMetric extends StatelessWidget {
  const _DarkMetric({
    required this.label,
    required this.value,
    required this.accent,
  });

  final String label;
  final String value;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.micro.copyWith(color: AppColors.textMutedOnDark),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: AppTypography.primaryBody.copyWith(
            color: accent,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _ThreeCategoryCostRow extends StatelessWidget {
  const _ThreeCategoryCostRow({
    required this.planned,
    required this.variation,
    required this.unforeseen,
  });

  final Money planned;
  final Money variation;
  final Money unforeseen;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _CostCategoryTile(
            label: 'Planned',
            amount: planned,
            color: AppColors.info,
          ),
        ),
        const SizedBox(width: AppTokens.space8),
        Expanded(
          child: _CostCategoryTile(
            label: 'Variation',
            amount: variation,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(width: AppTokens.space8),
        Expanded(
          child: _CostCategoryTile(
            label: 'Unforeseen',
            amount: unforeseen,
            color: AppColors.warning,
          ),
        ),
      ],
    );
  }
}

class _CostCategoryTile extends StatelessWidget {
  const _CostCategoryTile({
    required this.label,
    required this.amount,
    required this.color,
  });

  final String label;
  final Money amount;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.space12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: AppTypography.micro.copyWith(
                color: color,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppTokens.space4),
            Text(
              CurrencyFormatter.formatLkrCompact(amount),
              style: AppTypography.primaryBody.copyWith(
                fontWeight: FontWeight.w700,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _ClaimListCard extends StatelessWidget {
  const _ClaimListCard({required this.projectId, required this.claim});

  final String projectId;
  final MilestoneClaim claim;

  @override
  Widget build(BuildContext context) {
    return Card(
      key: Key('claim_card_${claim.id}'),
      margin: const EdgeInsets.only(bottom: AppTokens.space12),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTokens.radiusCard),
        onTap: () =>
            context.push(AppRoutes.claimDetailPath(projectId, claim.id)),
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
              Text(claim.milestoneTitle, style: AppTypography.cardTitle),
              const SizedBox(height: AppTokens.space8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    CurrencyFormatter.formatLkr(claim.claimAmount),
                    style: AppTypography.sectionHeading.copyWith(
                      color: AppColors.navy,
                    ),
                  ),
                  Text(
                    'Submitted ${DateFormatter.formatShortDate(claim.submittedAt)}',
                    style: AppTypography.caption,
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

class _PaymentLedgerCard extends StatelessWidget {
  const _PaymentLedgerCard({required this.payment});

  final ExternalPaymentRecord payment;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppTokens.space8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: payment.contractorAcknowledged
              ? AppColors.successLight
              : AppColors.warningLight,
          child: Icon(
            payment.contractorAcknowledged
                ? Icons.verified_rounded
                : Icons.hourglass_bottom_rounded,
            color: payment.contractorAcknowledged
                ? AppColors.success
                : AppColors.warning,
          ),
        ),
        title: Text(
          CurrencyFormatter.formatLkr(payment.amountSent),
          style: AppTypography.primaryBody.copyWith(fontWeight: FontWeight.w700),
        ),
        subtitle: Text(
          '${payment.paymentMethod} · Ref ${payment.referenceNumber}\n${DateFormatter.formatDate(payment.dateSent)} · ${payment.contractorAcknowledged ? 'Verified by Contractor' : 'Awaiting Contractor Bank Verification'}',
          style: AppTypography.caption,
        ),
        isThreeLine: true,
      ),
    );
  }
}
