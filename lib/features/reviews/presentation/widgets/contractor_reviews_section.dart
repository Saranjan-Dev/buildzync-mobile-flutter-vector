import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../data/models/contractor.dart';
import '../../../../shared/widgets/status_pill.dart';
import '../../application/reviews_provider.dart';

/// Displays live verified post-handover contractor reviews and rating summary
/// from `GET /api/v1/public/contractors/{organisationId}/reviews`.
class ContractorReviewsSection extends ConsumerWidget {
  const ContractorReviewsSection({
    super.key,
    required this.organisationId,
    required this.contractor,
  });

  final String organisationId;
  final Contractor contractor;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reviewsAsync = ref.watch(contractorReviewsProvider(organisationId));

    return reviewsAsync.when(
      loading: () => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Verified Owner Reviews (${contractor.reviewCount})',
            style: AppTypography.sectionHeading,
          ),
          const SizedBox(height: AppTokens.space8),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(AppTokens.space20),
              child: Row(
                children: [
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2.2),
                  ),
                  SizedBox(width: AppTokens.space12),
                  Expanded(
                    child: Text(
                      'Loading verified Owner reviews...',
                      style: AppTypography.secondaryBody,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      error: (err, _) {
        final message = err is ApiException ? err.message : err.toString();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Verified Owner Reviews',
              style: AppTypography.sectionHeading,
            ),
            const SizedBox(height: AppTokens.space8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppTokens.space16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(message, style: AppTypography.secondaryBody),
                    const SizedBox(height: AppTokens.space12),
                    OutlinedButton.icon(
                      onPressed: () => ref.invalidate(
                        contractorReviewsProvider(organisationId),
                      ),
                      icon: const Icon(Icons.refresh_rounded, size: 18),
                      label: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
      data: (summary) {
        final items = summary.reviews.items;
        final totalCount = summary.reviewCount;
        final avg = summary.ratingAvg;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Verified Owner Reviews ($totalCount)',
              style: AppTypography.sectionHeading,
            ),
            const SizedBox(height: AppTokens.space8),
            _ReviewsSummaryCard(
              ratingAvg: avg,
              reviewCount: totalCount,
            ),
            const SizedBox(height: AppTokens.space12),
            if (items.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(AppTokens.space16),
                  child: Row(
                    children: [
                      Icon(
                        Icons.rate_review_outlined,
                        color: AppColors.textMuted,
                      ),
                      SizedBox(width: AppTokens.space12),
                      Expanded(
                        child: Text(
                          'No verified Owner reviews published yet. Reviews unlock after digital handover acknowledgement.',
                          style: AppTypography.caption,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              ...items.map((review) => _ReviewCard(review: review)),
          ],
        );
      },
    );
  }
}

class _ReviewsSummaryCard extends StatelessWidget {
  const _ReviewsSummaryCard({
    required this.ratingAvg,
    required this.reviewCount,
  });

  final double? ratingAvg;
  final int reviewCount;

  @override
  Widget build(BuildContext context) {
    final hasReviews = reviewCount > 0 && ratingAvg != null;
    final formattedAvg = hasReviews ? ratingAvg!.toStringAsFixed(1) : '—';
    final filledStars = hasReviews ? ratingAvg!.round().clamp(0, 5) : 0;

    return Card(
      key: const Key('contractor_reviews_summary_card'),
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.space16),
        child: Row(
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(AppTokens.radiusInput),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    formattedAvg,
                    style: AppTypography.sectionHeading.copyWith(
                      color: AppColors.primaryDark,
                    ),
                  ),
                  Text(
                    '/ 5.0',
                    style: AppTypography.micro.copyWith(
                      color: AppColors.primaryDark,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppTokens.space16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: List.generate(5, (index) {
                      return Icon(
                        index < filledStars
                            ? Icons.star_rounded
                            : Icons.star_border_rounded,
                        size: 20,
                        color: AppColors.warning,
                      );
                    }),
                  ),
                  const SizedBox(height: AppTokens.space4),
                  Text(
                    reviewCount == 1
                        ? 'Based on 1 verified handover review'
                        : 'Based on $reviewCount verified handover reviews',
                    style: AppTypography.secondaryBody,
                  ),
                  const SizedBox(height: AppTokens.space8),
                  const StatusPill(
                    label: 'Verified by BuildZync',
                    foregroundColor: AppColors.successBadgeText,
                    backgroundColor: AppColors.successLight,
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

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.review});

  final ContractorReview review;

  @override
  Widget build(BuildContext context) {
    final subtitleParts = <String>[
      if (review.project.isNotEmpty) review.project,
      if (review.projectType.isNotEmpty) review.projectType,
      if (review.date.isNotEmpty) review.date,
    ];

    return Card(
      margin: const EdgeInsets.only(bottom: AppTokens.space12),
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
                        review.author.isNotEmpty
                            ? review.author
                            : 'Verified Project Owner',
                        style: AppTypography.primaryBody.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (subtitleParts.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          subtitleParts.join(' · '),
                          style: AppTypography.micro,
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: AppTokens.space8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '★ ${review.rating.toStringAsFixed(1)}',
                      style: AppTypography.badge.copyWith(
                        color: AppColors.primaryDark,
                      ),
                    ),
                    if (review.isVerifiedOwner) ...[
                      const SizedBox(height: AppTokens.space4),
                      const StatusPill(
                        label: 'Verified Owner',
                        foregroundColor: AppColors.successBadgeText,
                        backgroundColor: AppColors.successLight,
                      ),
                    ],
                  ],
                ),
              ],
            ),
            if (review.punctualityRating != null ||
                review.qualityRating != null ||
                review.budgetRating != null) ...[
              const SizedBox(height: AppTokens.space8),
              Wrap(
                spacing: AppTokens.space8,
                runSpacing: AppTokens.space4,
                children: [
                  if (review.punctualityRating != null)
                    _SubRatingChip(
                      label: 'Punctuality',
                      score: review.punctualityRating!,
                    ),
                  if (review.qualityRating != null)
                    _SubRatingChip(
                      label: 'Quality',
                      score: review.qualityRating!,
                    ),
                  if (review.budgetRating != null)
                    _SubRatingChip(
                      label: 'Budget',
                      score: review.budgetRating!,
                    ),
                ],
              ),
            ],
            if (review.comment.trim().isNotEmpty) ...[
              const SizedBox(height: AppTokens.space8),
              Text(review.comment, style: AppTypography.secondaryBody),
            ],
          ],
        ),
      ),
    );
  }
}

class _SubRatingChip extends StatelessWidget {
  const _SubRatingChip({required this.label, required this.score});

  final String label;
  final int score;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTokens.space8,
        vertical: 3,
      ),
      decoration: BoxDecoration(
        color: AppColors.neutralLight,
        borderRadius: BorderRadius.circular(AppTokens.radiusFull),
      ),
      child: Text(
        '$label: $score/5',
        style: AppTypography.micro.copyWith(
          color: AppColors.navy,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
