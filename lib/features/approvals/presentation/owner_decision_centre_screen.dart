import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_routes.dart';
import '../../../core/formatting/formatters.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/decision.dart';
import '../../../data/models/enums.dart';
import '../../../shared/widgets/state_views.dart';
import '../../../shared/widgets/status_pill.dart';
import '../application/approval_provider.dart';

enum _DecisionFilter { all, pending, approved, paymentSent }

/// `OWN-SCR-026` — Owner Decision Centre (Finishes & Materials)
/// (`/project/:id/actions/decisions`).
class OwnerDecisionCentreScreen extends ConsumerStatefulWidget {
  const OwnerDecisionCentreScreen({super.key, required this.projectId});

  final String projectId;

  @override
  ConsumerState<OwnerDecisionCentreScreen> createState() =>
      _OwnerDecisionCentreScreenState();
}

class _OwnerDecisionCentreScreenState
    extends ConsumerState<OwnerDecisionCentreScreen> {
  _DecisionFilter _filter = _DecisionFilter.all;

  List<OwnerDecisionItem> _applyFilter(List<OwnerDecisionItem> items) {
    return switch (_filter) {
      _DecisionFilter.all => items,
      _DecisionFilter.pending =>
        items
            .where((d) => d.decisionResult == DecisionResult.pending)
            .toList(),
      _DecisionFilter.approved =>
        items
            .where((d) => d.decisionResult == DecisionResult.approved)
            .toList(),
      _DecisionFilter.paymentSent =>
        items
            .where(
              (d) =>
                  d.claimStatus == DecisionClaimStatus.paymentSent ||
                  d.claimStatus == DecisionClaimStatus.paymentReceived,
            )
            .toList(),
    };
  }

  @override
  Widget build(BuildContext context) {
    final decisionsAsync = ref.watch(projectDecisionsProvider(widget.projectId));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Owner Decision Centre')),
      body: decisionsAsync.when(
        loading: () =>
            const LoadingStateView(message: 'Loading finish & material decisions...'),
        error: (err, _) => ErrorStateView(
          message: err is ApiException ? err.message : err.toString(),
          onRetry: () =>
              ref.invalidate(projectDecisionsProvider(widget.projectId)),
        ),
        data: (items) {
          final filtered = _applyFilter(items);
          return RefreshIndicator(
            color: AppColors.primary,
            onRefresh: () async {
              ref.invalidate(projectDecisionsProvider(widget.projectId));
              await ref.read(
                projectDecisionsProvider(widget.projectId).future,
              );
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(AppTokens.space16),
              children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final entry in const [
                      (_DecisionFilter.all, 'All'),
                      (_DecisionFilter.pending, 'Pending'),
                      (_DecisionFilter.approved, 'Approved'),
                      (_DecisionFilter.paymentSent, 'Payment Sent'),
                    ]) ...[
                      ChoiceChip(
                        key: Key('decision_filter_${entry.$1.name}'),
                        label: Text(entry.$2),
                        selected: _filter == entry.$1,
                        selectedColor: AppColors.primaryLight,
                        onSelected: (_) => setState(() => _filter = entry.$1),
                      ),
                      const SizedBox(width: AppTokens.space8),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppTokens.space12),
              if (filtered.isEmpty)
                const EmptyStateView(
                  icon: Icons.palette_outlined,
                  title: 'No decisions in this filter',
                  message:
                      'Curated finish packages and standard material specs submitted by your contractor appear here.',
                )
              else
                ...filtered.map(
                  (item) => _DecisionItemCard(
                    item: item,
                    onTap: () => context.push(
                      AppRoutes.finishDecisionDetailPath(
                        widget.projectId,
                        item.id,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          );
        },
      ),
    );
  }
}

class _DecisionItemCard extends StatelessWidget {
  const _DecisionItemCard({required this.item, required this.onTap});

  final OwnerDecisionItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final resultPill = switch (item.decisionResult) {
      DecisionResult.pending => const StatusPill(
        label: 'Action Due',
        foregroundColor: AppColors.primaryDark,
        backgroundColor: AppColors.primaryLight,
      ),
      DecisionResult.approved => const StatusPill(
        label: 'Approved',
        foregroundColor: AppColors.successBadgeText,
        backgroundColor: AppColors.successLight,
      ),
      DecisionResult.rejected => const StatusPill(
        label: 'Rejected',
        foregroundColor: AppColors.error,
        backgroundColor: AppColors.errorLight,
      ),
      DecisionResult.clarificationRequested => const StatusPill(
        label: 'Clarification',
        foregroundColor: AppColors.warning,
        backgroundColor: AppColors.warningLight,
      ),
      DecisionResult.expired => const StatusPill(
        label: 'Expired',
        foregroundColor: AppColors.textSecondary,
        backgroundColor: AppColors.neutralLight,
      ),
    };

    return Card(
      key: Key('decision_card_${item.id}'),
      margin: const EdgeInsets.only(bottom: AppTokens.space12),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTokens.radiusCard),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppTokens.space16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(item.title, style: AppTypography.cardTitle),
                  ),
                  const SizedBox(width: AppTokens.space8),
                  resultPill,
                ],
              ),
              const SizedBox(height: AppTokens.space8),
              Text(
                item.isFinishChoice
                    ? '${item.category} · ${item.options.length} curated options'
                    : '${item.category} · Standard Material Spec',
                style: AppTypography.secondaryBody,
              ),
              if (item.selectedOptionName != null &&
                  item.selectedOptionName!.isNotEmpty) ...[
                const SizedBox(height: AppTokens.space4),
                Text(
                  'Selected: ${item.selectedOptionName}',
                  style: AppTypography.caption.copyWith(
                    color: AppColors.successBadgeText,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              const SizedBox(height: AppTokens.space12),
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
                    label: item.isFinishChoice
                        ? 'Curated Options'
                        : 'Standard Spec',
                    foregroundColor: AppColors.navy,
                    backgroundColor: AppColors.neutralLight,
                  ),
                  if (item.dueDate != null)
                    StatusPill(
                      label:
                          'Due ${DateFormatter.formatShortDate(item.dueDate!)}',
                      foregroundColor: AppColors.info,
                      backgroundColor: AppColors.infoLight,
                    ),
                  if (item.claimStatus == DecisionClaimStatus.claimSubmitted)
                    const StatusPill(
                      label: 'Advance Due',
                      foregroundColor: AppColors.warning,
                      backgroundColor: AppColors.warningLight,
                    )
                  else if (item.claimStatus == DecisionClaimStatus.paymentSent)
                    const StatusPill(
                      label: 'Payment Sent',
                      foregroundColor: AppColors.info,
                      backgroundColor: AppColors.infoLight,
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
