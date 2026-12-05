import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_routes.dart';
import '../../../core/formatting/formatters.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/quotation.dart';
import '../../../data/repositories/quotation_repository.dart';
import '../../../shared/widgets/state_views.dart';
import '../../../shared/widgets/status_pill.dart';
import '../application/quotations_provider.dart';

/// `OWN-SCR-015` — Quotation Inbox & Comparison (`/project/:id/tenders/quotes`).
class QuotationInboxScreen extends ConsumerStatefulWidget {
  const QuotationInboxScreen({super.key, required this.projectId});

  final String projectId;

  @override
  ConsumerState<QuotationInboxScreen> createState() =>
      _QuotationInboxScreenState();
}

class _QuotationInboxScreenState extends ConsumerState<QuotationInboxScreen> {
  bool _compareTableMode = false;

  @override
  Widget build(BuildContext context) {
    final quotesAsync = ref.watch(projectQuotationsProvider(widget.projectId));
    final comparisonAsync = ref.watch(
      quotationComparisonProvider(widget.projectId),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Quotation Inbox')),
      body: quotesAsync.when(
        loading: () =>
            const LoadingStateView(message: 'Loading quotations...'),
        error: (error, _) => ErrorStateView(
          message: error.toString(),
          onRetry: () =>
              ref.invalidate(projectQuotationsProvider(widget.projectId)),
        ),
        data: (quotes) {
          if (quotes.isEmpty) {
            return EmptyStateView(
              icon: Icons.inbox_outlined,
              title: 'No quotations received yet',
              message:
                  'Invited contractors are preparing their itemized BOQs. Check Tender Tracking for live statuses.',
              actionLabel: 'View Tender Tracking',
              onAction: () =>
                  context.push(AppRoutes.tenderTrackingPath(widget.projectId)),
            );
          }

          final summary = comparisonAsync.valueOrNull;

          return ListView(
            padding: const EdgeInsets.all(AppTokens.space16),
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      '${quotes.length} Contractor Bid(s) Received',
                      style: AppTypography.sectionHeading,
                    ),
                  ),
                  SegmentedButton<bool>(
                    key: const Key('quotation_inbox_view_toggle'),
                    segments: const [
                      ButtonSegment<bool>(
                        value: false,
                        icon: Icon(Icons.view_agenda_outlined, size: 16),
                        label: Text('Cards'),
                      ),
                      ButtonSegment<bool>(
                        value: true,
                        icon: Icon(Icons.table_chart_outlined, size: 16),
                        label: Text('Compare'),
                      ),
                    ],
                    selected: {_compareTableMode},
                    onSelectionChanged: (selected) =>
                        setState(() => _compareTableMode = selected.first),
                  ),
                ],
              ),
              const SizedBox(height: AppTokens.space12),
              if (summary != null) _AiComparatorCard(summary: summary),
              const SizedBox(height: AppTokens.space12),
              if (_compareTableMode)
                _ComparisonTableView(
                  projectId: widget.projectId,
                  quotes: quotes,
                )
              else
                ...quotes.map(
                  (quote) => _QuotationCard(
                    projectId: widget.projectId,
                    quote: quote,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _AiComparatorCard extends StatelessWidget {
  const _AiComparatorCard({required this.summary});

  final QuotationComparisonSummary summary;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppTokens.space16),
      decoration: BoxDecoration(
        color: AppColors.infoLight,
        borderRadius: BorderRadius.circular(AppTokens.radiusCard),
        border: Border.all(color: AppColors.info.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.auto_awesome_rounded,
                size: 18,
                color: AppColors.info,
              ),
              const SizedBox(width: AppTokens.space8),
              Text(
                'AI Quotation Comparator (Advisory)',
                style: AppTypography.cardTitle.copyWith(color: AppColors.navy),
              ),
            ],
          ),
          const SizedBox(height: AppTokens.space8),
          if (summary.lowestBid != null && summary.highestBid != null)
            Text(
              'Bid Range: ${CurrencyFormatter.formatLkr(summary.lowestBid!)} – ${CurrencyFormatter.formatLkr(summary.highestBid!)}',
              style: AppTypography.primaryBody.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          const SizedBox(height: AppTokens.space4),
          ...summary.advisoryHighlights.map(
            (line) => Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text('• $line', style: AppTypography.caption),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuotationCard extends StatelessWidget {
  const _QuotationCard({required this.projectId, required this.quote});

  final String projectId;
  final Quotation quote;

  @override
  Widget build(BuildContext context) {
    return Card(
      key: Key('quotation_card_${quote.id}'),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTokens.radiusCard),
        onTap: () => context.push(
          AppRoutes.quotationDetailPath(projectId, quote.id),
        ),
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
                        Text(
                          quote.contractorName,
                          style: AppTypography.cardTitle,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Version v${quote.version} · Scope v${quote.scopeVersion}',
                          style: AppTypography.caption,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppTokens.space8),
                  StatusPill.forQuotationStatus(quote.status),
                ],
              ),
              const SizedBox(height: AppTokens.space12),
              Text(
                CurrencyFormatter.formatLkr(quote.totalAmount),
                style: AppTypography.mainScreenHeading.copyWith(
                  color: AppColors.navy,
                ),
              ),
              const SizedBox(height: AppTokens.space4),
              Text(
                '${quote.durationMonths} months · Valid until ${DateFormatter.formatDate(quote.validityDate)} · ${quote.attachments.length} file(s)',
                style: AppTypography.caption,
              ),
              if (quote.hasUnpricedItems) ...[
                const SizedBox(height: AppTokens.space12),
                Container(
                  padding: const EdgeInsets.all(AppTokens.space8),
                  decoration: BoxDecoration(
                    color: AppColors.warningLight,
                    borderRadius: BorderRadius.circular(AppTokens.radiusInput),
                    border: Border.all(color: AppColors.warningBorder),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.warning_amber_rounded,
                        size: 16,
                        color: AppColors.warning,
                      ),
                      const SizedBox(width: AppTokens.space8),
                      Expanded(
                        child: Text(
                          'Contains unpriced BOQ item(s) — verify exclusions before awarding.',
                          style: AppTypography.caption.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: AppTokens.space12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  key: Key('inspect_quotation_${quote.id}'),
                  onPressed: () => context.push(
                    AppRoutes.quotationDetailPath(projectId, quote.id),
                  ),
                  child: const Text('Inspect BOQ & Actions'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ComparisonTableView extends StatelessWidget {
  const _ComparisonTableView({required this.projectId, required this.quotes});

  final String projectId;
  final List<Quotation> quotes;

  @override
  Widget build(BuildContext context) {
    final allLineTitles = <String>[];
    for (final quote in quotes) {
      for (final item in quote.lineItems) {
        if (!allLineTitles.contains(item.title)) {
          allLineTitles.add(item.title);
        }
      }
    }

    return Card(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.all(AppTokens.space12),
        child: DataTable(
          headingRowColor: WidgetStateProperty.all(AppColors.background),
          columns: [
            const DataColumn(
              label: Text('Comparison Metric', style: AppTypography.formLabel),
            ),
            ...quotes.map(
              (quote) => DataColumn(
                label: InkWell(
                  onTap: () => context.push(
                    AppRoutes.quotationDetailPath(projectId, quote.id),
                  ),
                  child: Text(
                    quote.contractorName,
                    style: AppTypography.primaryBody.copyWith(
                      color: AppColors.primaryDark,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ],
          rows: [
            DataRow(
              cells: [
                const DataCell(Text('Status', style: AppTypography.formLabel)),
                ...quotes.map(
                  (q) => DataCell(StatusPill.forQuotationStatus(q.status)),
                ),
              ],
            ),
            DataRow(
              cells: [
                const DataCell(
                  Text('Total Quoted (LKR)', style: AppTypography.formLabel),
                ),
                ...quotes.map(
                  (q) => DataCell(
                    Text(
                      CurrencyFormatter.formatLkr(q.totalAmount),
                      style: AppTypography.primaryBody.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            DataRow(
              cells: [
                const DataCell(
                  Text('Duration', style: AppTypography.formLabel),
                ),
                ...quotes.map(
                  (q) => DataCell(Text('${q.durationMonths} months')),
                ),
              ],
            ),
            DataRow(
              cells: [
                const DataCell(
                  Text('Unpriced Items', style: AppTypography.formLabel),
                ),
                ...quotes.map((q) {
                  final count = q.lineItems.where((i) => i.isUnpriced).length;
                  return DataCell(
                    Text(
                      count == 0 ? 'None' : '$count Unpriced',
                      style: AppTypography.secondaryBody.copyWith(
                        color: count == 0
                            ? AppColors.successBadgeText
                            : AppColors.warning,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  );
                }),
              ],
            ),
            ...allLineTitles.map((title) {
              return DataRow(
                cells: [
                  DataCell(Text(title, style: AppTypography.caption)),
                  ...quotes.map((q) {
                    QuotationLineItem? match;
                    for (final item in q.lineItems) {
                      if (item.title == title) {
                        match = item;
                        break;
                      }
                    }
                    if (match == null) {
                      return const DataCell(
                        Text('—', style: AppTypography.caption),
                      );
                    }
                    if (match.isUnpriced) {
                      return DataCell(
                        Text(
                          'Unpriced',
                          style: AppTypography.badge.copyWith(
                            color: AppColors.warning,
                          ),
                        ),
                      );
                    }
                    return DataCell(
                      Text(
                        CurrencyFormatter.formatLkr(match.amount!),
                        style: AppTypography.secondaryBody,
                      ),
                    );
                  }),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }
}
