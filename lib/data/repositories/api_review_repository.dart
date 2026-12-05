import '../../core/network/api_client.dart';
import '../models/contractor.dart';
import '../models/review.dart';
import 'review_repository.dart';

/// Live `.NET 10` ASP.NET Core Web API implementation of [ReviewRepository].
final class ApiReviewRepository implements ReviewRepository {
  ApiReviewRepository(this._client);

  final ApiClient _client;

  @override
  Future<ContractorReviewsSummary> getContractorReviews(
    String organisationId, {
    int page = 1,
    int pageSize = 20,
  }) {
    return _client.get<ContractorReviewsSummary>(
      '/public/contractors/$organisationId/reviews',
      queryParameters: {'page': page, 'pageSize': pageSize},
      parser: (data) => data is Map<String, dynamic>
          ? ContractorReviewsSummary.fromJson(data)
          : ContractorReviewsSummary.empty(organisationId),
    );
  }

  @override
  Future<ContractorReview> submitProjectReview({
    required String projectId,
    required SubmitContractorReviewRequest request,
  }) {
    return _client.post<ContractorReview>(
      '/owner/projects/$projectId/review',
      data: request.toJson(),
      parser: (data) => ContractorReview.fromJson(
        data is Map<String, dynamic> ? data : const <String, dynamic>{},
      ),
    );
  }
}
