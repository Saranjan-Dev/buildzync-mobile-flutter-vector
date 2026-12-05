import '../models/contractor.dart';
import '../models/review.dart';

/// Contract for public contractor reviews and post-handover Owner review submission.
abstract interface class ReviewRepository {
  Future<ContractorReviewsSummary> getContractorReviews(
    String organisationId, {
    int page = 1,
    int pageSize = 20,
  });

  Future<ContractorReview> submitProjectReview({
    required String projectId,
    required SubmitContractorReviewRequest request,
  });
}
