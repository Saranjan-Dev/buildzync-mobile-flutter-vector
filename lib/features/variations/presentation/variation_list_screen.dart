import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_routes.dart';
import '../../../core/formatting/formatters.dart';
import '../../../core/money/money.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/enums.dart';
import '../../../data/models/variation.dart';
import '../../../shared/widgets/state_views.dart';
import '../../../shared/widgets/status_pill.dart';
import '../application/variation_provider.dart';

enum _VariationFilter { all, pending, approved, rejected }

/// `OWN-SCR-028` — Scope Variations List (`/project/:id/actions/variations`).
class VariationListScreen extends ConsumerStatefulWidget {
  const VariationListScreen({super.key, required this.projectId});

  final String projectId;

  @override
  ConsumerState<VariationListScreen> createState() =>
      _VariationListScreenState();
}

class _VariationListScreenState extends ConsumerState<VariationListScreen> {
  _VariationFilter _filter = _VariationFilter.all;

  Future<void> _openRequestModal() async {
    final formKey = GlobalKey<FormState>();
    final workItemCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final reasonCtrl = TextEditingController();
    final estCostCtrl = TextEditingController();
    final estDaysCtrl = TextEditingController();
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
              child: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Request Scope Change',
                        style: AppTypography.sectionHeading,
                      ),
                      const SizedBox(height: AppTokens.space4),
                      const Text(
                        'Submitted to Contractor PM for formal cost (LKR) and schedule assessment.',
                        style: AppTypography.caption,
                      ),
                      const SizedBox(height: AppTokens.space12),
                      TextFormField(
                        key: const Key('variation_request_work_item_field'),
                        controller: workItemCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Work Item / Title *',
                          hintText: 'e.g., Rear Terrace Polycarbonate Canopy',
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Enter a work item title.'
                            : null,
                      ),
                      const SizedBox(height: AppTokens.space12),
                      TextFormField(
                        key: const Key('variation_request_desc_field'),
                        controller: descCtrl,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'Scope Change Description *',
                          hintText: 'Specify dimensions, location, or materials.',
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Enter scope details.'
                            : null,
                      ),
                      const SizedBox(height: AppTokens.space12),
                      TextFormField(
                        key: const Key('variation_request_reason_field'),
                        controller: reasonCtrl,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          labelText: 'Reason / Justification *',
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Enter justification.'
                            : null,
                      ),
                      const SizedBox(height: AppTokens.space12),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: estCostCtrl,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Est. Cost (LKR)',
                                hintText: 'Optional',
                              ),
                            ),
                          ),
                          const SizedBox(width: AppTokens.space12),
                          Expanded(
                            child: TextFormField(
                              controller: estDaysCtrl,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Est. Days',
                                hintText: 'Optional',
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppTokens.space16),
                      ElevatedButton(
                        key: const Key('variation_request_submit_button'),
                        onPressed: isSubmitting
                            ? null
                            : () async {
                                if (!(formKey.currentState?.validate() ??
                                    false)) {
                                  return;
                                }
                                setModalState(() => isSubmitting = true);
                                try {
                                  final costMajor = int.tryParse(
                                    estCostCtrl.text.replaceAll(
                                      RegExp(r'[^0-9]'),
                                      '',
                                    ),
                                  );
                                  final estDays = int.tryParse(
                                    estDaysCtrl.text.trim(),
                                  );
                                  await ref
                                      .read(variationActionsProvider.notifier)
                                      .requestVariation(
                                        projectId: widget.projectId,
                                        workItem: workItemCtrl.text,
                                        description: descCtrl.text,
                                        reason: reasonCtrl.text,
                                        estimatedCost: costMajor != null &&
                                                costMajor > 0
                                            ? Money.fromMajorUnits(costMajor)
                                            : null,
                                        estimatedDays: estDays,
                                      );
                                  if (!sheetContext.mounted) return;
                                  Navigator.of(sheetContext).pop();
                                  if (mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Variation request submitted for assessment.',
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
                          isSubmitting
                              ? 'Submitting...'
                              : 'Submit Variation Request',
                        ),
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

    workItemCtrl.dispose();
    descCtrl.dispose();
    reasonCtrl.dispose();
    estCostCtrl.dispose();
    estDaysCtrl.dispose();
  }

  List<VariationRequest> _applyFilter(List<VariationRequest> items) {
    return switch (_filter) {
      _VariationFilter.all => items,
      _VariationFilter.pending =>
        items
            .where(
              (v) =>
                  v.status == VariationStatus.proposed ||
                  v.status == VariationStatus.assessmentPending ||
                  v.status == VariationStatus.assessed ||
                  v.status == VariationStatus.clarificationRequested,
            )
            .toList(),
      _VariationFilter.approved =>
        items.where((v) => v.status == VariationStatus.approved).toList(),
      _VariationFilter.rejected =>
        items
            .where(
              (v) =>
                  v.status == VariationStatus.rejected ||
                  v.status == VariationStatus.withdrawn,
            )
            .toList(),
    };
  }

  @override
  Widget build(BuildContext context) {
    final variationsAsync = ref.watch(
      projectVariationsProvider(widget.projectId),
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Scope Variations')),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('variation_request_fab'),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.textOnDark,
        onPressed: _openRequestModal,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Request Scope Change'),
      ),
      body: variationsAsync.when(
        loading: () =>
            const LoadingStateView(message: 'Loading scope variations...'),
        error: (err, _) => ErrorStateView(
          message: err.toString(),
          onRetry: () =>
              ref.invalidate(projectVariationsProvider(widget.projectId)),
        ),
        data: (items) {
          final filtered = _applyFilter(items);
          return ListView(
            padding: const EdgeInsets.fromLTRB(
              AppTokens.space16,
              AppTokens.space16,
              AppTokens.space16,
              96,
            ),
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final entry in const [
                      (_VariationFilter.all, 'All'),
                      (_VariationFilter.pending, 'Pending'),
                      (_VariationFilter.approved, 'Approved'),
                      (_VariationFilter.rejected, 'Rejected'),
                    ]) ...[
                      ChoiceChip(
                        key: Key('variation_filter_${entry.$1.name}'),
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
                  icon: Icons.compare_arrows_rounded,
                  title: 'No variations in this view',
                  message:
                      'Formal scope changes initiated by you or your contractor PM appear here.',
                )
              else
                ...filtered.map(
                  (variation) => _VariationCard(
                    variation: variation,
                    onTap: () => context.push(
                      AppRoutes.variationDetailPath(
                        widget.projectId,
                        variation.id,
                      ),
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

class _VariationCard extends StatelessWidget {
  const _VariationCard({required this.variation, required this.onTap});

  final VariationRequest variation;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final costLabel = variation.assessedCostImpact != null
        ? CurrencyFormatter.formatLkr(variation.assessedCostImpact!)
        : 'Pending Pricing';
    final daysLabel = variation.assessedTimeImpactDays != null
        ? '+${variation.assessedTimeImpactDays} day(s)'
        : 'Schedule TBD';

    return Card(
      key: Key('variation_card_${variation.id}'),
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
                    child: Text(
                      variation.workItem,
                      style: AppTypography.cardTitle,
                    ),
                  ),
                  const SizedBox(width: AppTokens.space8),
                  _VariationStatusPill(status: variation.status),
                ],
              ),
              const SizedBox(height: AppTokens.space8),
              Text(
                variation.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.secondaryBody,
              ),
              const SizedBox(height: AppTokens.space12),
              Wrap(
                spacing: AppTokens.space8,
                runSpacing: AppTokens.space8,
                children: [
                  StatusPill(
                    label: variation.originRole == 'Owner'
                        ? 'Owner Request'
                        : 'Contractor Proposed',
                    foregroundColor: AppColors.navy,
                    backgroundColor: AppColors.neutralLight,
                  ),
                  StatusPill(
                    label: '$costLabel · $daysLabel',
                    foregroundColor: AppColors.info,
                    backgroundColor: AppColors.infoLight,
                  ),
                  if (variation.appliedToContract)
                    const StatusPill(
                      label: 'Baseline Applied',
                      foregroundColor: AppColors.successBadgeText,
                      backgroundColor: AppColors.successLight,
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

class _VariationStatusPill extends StatelessWidget {
  const _VariationStatusPill({required this.status});

  final VariationStatus status;

  @override
  Widget build(BuildContext context) {
    return switch (status) {
      VariationStatus.proposed => const StatusPill(
        label: 'Proposed',
        foregroundColor: AppColors.info,
        backgroundColor: AppColors.infoLight,
      ),
      VariationStatus.assessmentPending => const StatusPill(
        label: 'Assessing',
        foregroundColor: AppColors.warning,
        backgroundColor: AppColors.warningLight,
      ),
      VariationStatus.assessed => const StatusPill(
        label: 'Assessed · Action Due',
        foregroundColor: AppColors.primaryDark,
        backgroundColor: AppColors.primaryLight,
      ),
      VariationStatus.clarificationRequested => const StatusPill(
        label: 'Clarification',
        foregroundColor: AppColors.warning,
        backgroundColor: AppColors.warningLight,
      ),
      VariationStatus.approved => const StatusPill(
        label: 'Approved',
        foregroundColor: AppColors.successBadgeText,
        backgroundColor: AppColors.successLight,
      ),
      VariationStatus.rejected => const StatusPill(
        label: 'Rejected',
        foregroundColor: AppColors.error,
        backgroundColor: AppColors.errorLight,
      ),
      VariationStatus.withdrawn => const StatusPill(
        label: 'Withdrawn',
        foregroundColor: AppColors.textSecondary,
        backgroundColor: AppColors.neutralLight,
      ),
    };
  }
}
