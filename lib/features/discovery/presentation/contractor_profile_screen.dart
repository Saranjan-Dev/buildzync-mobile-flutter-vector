import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_routes.dart';
import '../../../core/state/session_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/contractor.dart';
import '../../../shared/widgets/document_preview_sheet.dart';
import '../../../shared/widgets/state_views.dart';
import '../application/contractors_provider.dart';

/// `OWN-SCR-007` — Contractor Public Profile (`/contractor/:id`).
class ContractorProfileScreen extends ConsumerWidget {
  const ContractorProfileScreen({super.key, required this.contractorId});

  final String contractorId;

  void _handleBookmark(BuildContext context, WidgetRef ref, Contractor firm) {
    final session = ref.read(sessionProvider);
    if (!session.isAuthenticated) {
      ref
          .read(sessionProvider.notifier)
          .setIntendedRoute(AppRoutes.contractorProfilePath(firm.id));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Sign in to save contractors to your shortlist.'),
          action: SnackBarAction(
            label: 'Sign In',
            onPressed: () => context.push(AppRoutes.authPath(mode: 'login')),
          ),
        ),
      );
      return;
    }
    ref.read(contractorsListProvider.notifier).toggleSave(firm.id);
  }

  void _handleRequestDirectQuote(
    BuildContext context,
    WidgetRef ref,
    Contractor firm,
  ) {
    final targetPath = AppRoutes.contractorDirectIntakePath(firm.id);
    final session = ref.read(sessionProvider);
    if (!session.isAuthenticated) {
      // Guest gate (`OWN-UC-010`): preserve intendedRoute for post-login replay.
      ref.read(sessionProvider.notifier).setIntendedRoute(targetPath);
      context.push(AppRoutes.authPath(mode: 'login'));
      return;
    }
    context.push(targetPath);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final contractorAsync = ref.watch(contractorDetailProvider(contractorId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Contractor Profile'),
        actions: [
          contractorAsync.maybeWhen(
            data: (firm) => firm == null
                ? const SizedBox.shrink()
                : IconButton(
                    key: const Key('profile_bookmark_button'),
                    tooltip: firm.isSaved ? 'Remove Bookmark' : 'Save Firm',
                    onPressed: () => _handleBookmark(context, ref, firm),
                    icon: Icon(
                      firm.isSaved
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_outline_rounded,
                      color: firm.isSaved
                          ? AppColors.primary
                          : AppColors.textOnDark,
                    ),
                  ),
            orElse: () => const SizedBox.shrink(),
          ),
        ],
      ),
      body: contractorAsync.when(
        loading: () =>
            const LoadingStateView(message: 'Loading contractor profile...'),
        error: (error, _) => ErrorStateView(
          message: error.toString(),
          onRetry: () => ref.invalidate(contractorDetailProvider(contractorId)),
        ),
        data: (firm) {
          if (firm == null) {
            return const EmptyStateView(
              icon: Icons.business_outlined,
              title: 'Contractor not found',
              message: 'This profile may no longer be verified or available.',
            );
          }

          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(AppTokens.space16),
                  children: [
                    _HeroProfileCard(firm: firm),
                    const SizedBox(height: AppTokens.space16),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(AppTokens.space16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'About & Specializations',
                              style: AppTypography.cardTitle,
                            ),
                            const SizedBox(height: AppTokens.space8),
                            Text(firm.bio, style: AppTypography.secondaryBody),
                            const SizedBox(height: AppTokens.space12),
                            Wrap(
                              spacing: AppTokens.space8,
                              runSpacing: AppTokens.space8,
                              children: firm.services
                                  .map(
                                    (s) => Chip(
                                      label: Text(s),
                                      backgroundColor: AppColors.primaryLight,
                                    ),
                                  )
                                  .toList(),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppTokens.space16),
                    const Text(
                      'Completed Portfolio',
                      style: AppTypography.sectionHeading,
                    ),
                    const SizedBox(height: AppTokens.space8),
                    if (firm.previousProjects.isEmpty)
                      const Card(
                        child: Padding(
                          padding: EdgeInsets.all(AppTokens.space16),
                          child: Text(
                            'No portfolio case studies published yet.',
                            style: AppTypography.caption,
                          ),
                        ),
                      )
                    else
                      ...firm.previousProjects.map(
                        (item) => Card(
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: AppColors.infoLight,
                              child: const Icon(
                                Icons.home_work_outlined,
                                color: AppColors.info,
                              ),
                            ),
                            title: Text(
                              item.title,
                              style: AppTypography.primaryBody.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              '${item.category} · ${item.year} · ${item.size}\n${item.description}',
                              style: AppTypography.caption,
                            ),
                            isThreeLine: true,
                            onTap: () => showDocumentPreviewSheet(
                              context,
                              title: item.title,
                              type: 'image',
                              path: item.image,
                              subtitle:
                                  '${item.category} · ${item.size} · Completed ${item.year}',
                            ),
                          ),
                        ),
                      ),
                    const SizedBox(height: AppTokens.space16),
                    Text(
                      'Verified Owner Reviews (${firm.verifiedReviews.length})',
                      style: AppTypography.sectionHeading,
                    ),
                    const SizedBox(height: AppTokens.space8),
                    if (firm.verifiedReviews.isEmpty)
                      const Card(
                        child: Padding(
                          padding: EdgeInsets.all(AppTokens.space16),
                          child: Text(
                            'No verified Owner reviews yet.',
                            style: AppTypography.caption,
                          ),
                        ),
                      )
                    else
                      ...firm.verifiedReviews.map(
                        (review) => Card(
                          child: Padding(
                            padding: const EdgeInsets.all(AppTokens.space16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        review.author,
                                        style: AppTypography.primaryBody
                                            .copyWith(
                                              fontWeight: FontWeight.w600,
                                            ),
                                      ),
                                    ),
                                    Text(
                                      '★ ${review.rating.toStringAsFixed(1)}',
                                      style: AppTypography.badge.copyWith(
                                        color: AppColors.primaryDark,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${review.project} · ${review.date}',
                                  style: AppTypography.micro,
                                ),
                                const SizedBox(height: AppTokens.space8),
                                Text(
                                  review.comment,
                                  style: AppTypography.secondaryBody,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              SafeArea(
                top: false,
                child: Container(
                  padding: const EdgeInsets.all(AppTokens.space16),
                  decoration: const BoxDecoration(
                    color: AppColors.surface,
                    border: Border(
                      top: BorderSide(color: AppColors.cardBorder),
                    ),
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      key: const Key('profile_request_direct_quote_button'),
                      onPressed: () =>
                          _handleRequestDirectQuote(context, ref, firm),
                      icon: const Icon(Icons.request_quote_outlined, size: 18),
                      label: const Text('Request Direct Quotation'),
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

class _HeroProfileCard extends StatelessWidget {
  const _HeroProfileCard({required this.firm});

  final Contractor firm;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppTokens.space16),
      decoration: BoxDecoration(
        color: AppColors.navy,
        borderRadius: BorderRadius.circular(AppTokens.radiusCard),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: AppColors.primary,
                child: Text(
                  firm.cidaGrade.isNotEmpty ? firm.cidaGrade : 'BZ',
                  style: AppTypography.cardTitle.copyWith(
                    color: AppColors.textOnDark,
                  ),
                ),
              ),
              const SizedBox(width: AppTokens.space12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      firm.name,
                      style: AppTypography.cardTitle.copyWith(
                        color: AppColors.textOnDark,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${firm.location} · BRN ${firm.businessRegNo}',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.textMutedOnDark,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTokens.space16),
          Row(
            children: [
              _StatChip(label: 'CIDA', value: firm.cidaGrade),
              const SizedBox(width: AppTokens.space8),
              _StatChip(label: 'Experience', value: firm.experienceYears),
              const SizedBox(width: AppTokens.space8),
              _StatChip(
                label: 'On-Time',
                value: firm.onTimeRate.isEmpty ? 'N/A' : firm.onTimeRate,
              ),
              const SizedBox(width: AppTokens.space8),
              _StatChip(
                label: 'Rating',
                value: '${firm.rating.toStringAsFixed(1)}★',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(
          vertical: AppTokens.space8,
          horizontal: AppTokens.space4,
        ),
        decoration: BoxDecoration(
          color: AppColors.navyLight,
          borderRadius: BorderRadius.circular(AppTokens.radiusInput),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: AppTypography.primaryBody.copyWith(
                color: AppColors.textOnDark,
                fontWeight: FontWeight.w700,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              label,
              style: AppTypography.micro.copyWith(
                color: AppColors.textMutedOnDark,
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
