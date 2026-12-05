import '../../core/network/api_client.dart';
import '../../core/network/api_exception.dart';
import '../models/contractor.dart';
import '../models/enums.dart';
import '../models/handover.dart';
import '../models/review.dart';
import 'handover_repository.dart';

/// Live `.NET` ASP.NET Core Web API implementation of [HandoverRepository].
final class ApiHandoverRepository implements HandoverRepository {
  ApiHandoverRepository(this._client);

  final ApiClient _client;

  @override
  Future<DigitalHandover?> getHandover(String projectId) async {
    try {
      return await _client.get<DigitalHandover?>(
        '/projects/$projectId/handover',
        parser: (data) => data is Map<String, dynamic>
            ? DigitalHandover.fromJson(data)
            : null,
      );
    } on NotFoundException {
      return null;
    }
  }

  @override
  Future<DigitalHandover> acknowledgeHandover({
    required String projectId,
    required String handoverId,
    required int expectedVersion,
  }) {
    return _client.post<DigitalHandover>(
      '/owner/projects/$projectId/handover/accept',
      data: {'expectedRowVersion': expectedVersion},
      parser: (data) => DigitalHandover.fromJson(data as Map<String, dynamic>),
    );
  }

  @override
  Future<DigitalHandover> returnHandoverForRectification({
    required String projectId,
    required String handoverId,
    required String reason,
    required int expectedVersion,
  }) {
    return _client.post<DigitalHandover>(
      '/owner/projects/$projectId/handover/return',
      data: {
        'returnReason': reason.trim(),
        'expectedRowVersion': expectedVersion,
      },
      parser: (data) => DigitalHandover.fromJson(data as Map<String, dynamic>),
    );
  }

  @override
  Future<DigitalHandover> submitContractorReview({
    required String projectId,
    required String handoverId,
    required double rating,
    required String comment,
    int? punctualityRating,
    int? qualityRating,
    int? budgetRating,
  }) async {
    final payload = SubmitContractorReviewRequest(
      rating: rating.round().clamp(1, 5),
      punctualityRating: punctualityRating,
      qualityRating: qualityRating,
      budgetRating: budgetRating,
      comment: comment,
    );
    final created = await _client.post<ContractorReview>(
      '/owner/projects/$projectId/review',
      data: payload.toJson(),
      parser: (data) => ContractorReview.fromJson(
        data is Map<String, dynamic> ? data : const <String, dynamic>{},
      ),
    );
    final current = await getHandover(projectId);
    final base =
        current ??
        DigitalHandover(
          id: handoverId,
          projectId: projectId,
          version: 'v1',
          status: HandoverStatus.acknowledged,
          submissionDate: created.createdAt ?? DateTime.now().toUtc(),
        );
    return base.copyWith(
      ownerRating: created.rating > 0 ? created.rating : rating,
      ownerReviewComment:
          created.comment.isNotEmpty ? created.comment : comment.trim(),
      ownerReviewedAt: created.createdAt ?? DateTime.now().toUtc(),
    );
  }
}
