import 'package:flutter/foundation.dart';

import '../../core/network/api_envelope.dart';
import 'contractor.dart';

/// Request DTO for `POST /api/v1/owner/projects/{projectId}/review`.
@immutable
final class SubmitContractorReviewRequest {
  const SubmitContractorReviewRequest({
    required this.rating,
    this.punctualityRating,
    this.qualityRating,
    this.budgetRating,
    this.comment,
  });

  final int rating;
  final int? punctualityRating;
  final int? qualityRating;
  final int? budgetRating;
  final String? comment;

  Map<String, dynamic> toJson() => {
    'rating': rating,
    if (punctualityRating != null) 'punctualityRating': punctualityRating,
    if (qualityRating != null) 'qualityRating': qualityRating,
    if (budgetRating != null) 'budgetRating': budgetRating,
    if (comment != null && comment!.trim().isNotEmpty)
      'comment': comment!.trim(),
  };
}

/// Response DTO for `GET /api/v1/public/contractors/{organisationId}/reviews`.
@immutable
final class ContractorReviewsSummary {
  const ContractorReviewsSummary({
    required this.organisationId,
    required this.tradingName,
    required this.ratingAvg,
    required this.reviewCount,
    required this.reviews,
  });

  final String organisationId;
  final String tradingName;
  final double? ratingAvg;
  final int reviewCount;
  final ListEnvelope<ContractorReview> reviews;

  factory ContractorReviewsSummary.empty(
    String organisationId, {
    String tradingName = '',
  }) => ContractorReviewsSummary(
    organisationId: organisationId,
    tradingName: tradingName,
    ratingAvg: null,
    reviewCount: 0,
    reviews: const ListEnvelope<ContractorReview>(
      items: <ContractorReview>[],
      page: 1,
      pageSize: 20,
      hasMore: false,
      totalCount: 0,
    ),
  );

  factory ContractorReviewsSummary.fromJson(Map<String, dynamic> json) {
    final rawReviews = json['reviews'];
    final envelope = rawReviews is Map<String, dynamic>
        ? ListEnvelope<ContractorReview>.fromJson(
            rawReviews,
            ContractorReview.fromJson,
          )
        : const ListEnvelope<ContractorReview>(
            items: <ContractorReview>[],
            page: 1,
            pageSize: 20,
            hasMore: false,
            totalCount: 0,
          );

    return ContractorReviewsSummary(
      organisationId: json['organisationId'] as String? ?? '',
      tradingName: json['tradingName'] as String? ?? '',
      ratingAvg: (json['ratingAvg'] as num?)?.toDouble(),
      reviewCount: (json['reviewCount'] as num?)?.toInt() ?? 0,
      reviews: envelope,
    );
  }
}
