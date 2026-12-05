import '../../core/network/api_envelope.dart';
import '../../core/network/api_exception.dart';
import '../models/contractor.dart';
import '../models/enums.dart';
import '../models/review.dart';
import 'in_memory_owner_store.dart';
import 'review_repository.dart';

/// Swappable in-memory [ReviewRepository] backed by [InMemoryOwnerStore].
final class InMemoryReviewRepository implements ReviewRepository {
  InMemoryReviewRepository(this._store);

  final InMemoryOwnerStore _store;

  @override
  Future<ContractorReviewsSummary> getContractorReviews(
    String organisationId, {
    int page = 1,
    int pageSize = 20,
  }) async {
    await _store.delay();
    final contractor = _store.contractors
        .where((c) => c.id == organisationId)
        .firstOrNull;
    if (contractor == null) {
      throw NotFoundException(
        message: "Contractor organisation '$organisationId' was not found.",
      );
    }

    final safePage = page < 1 ? 1 : page;
    final safePageSize = pageSize < 1 || pageSize > 100 ? 20 : pageSize;
    final all = contractor.verifiedReviews;
    final start = (safePage - 1) * safePageSize;
    final items = start >= all.length
        ? const <ContractorReview>[]
        : all.skip(start).take(safePageSize).toList(growable: false);
    final hasMore = start + items.length < all.length;

    return ContractorReviewsSummary(
      organisationId: contractor.id,
      tradingName: contractor.name,
      ratingAvg: all.isEmpty && contractor.reviewCount == 0
          ? null
          : contractor.rating,
      reviewCount: contractor.reviewCount,
      reviews: ListEnvelope<ContractorReview>(
        items: items,
        page: safePage,
        pageSize: safePageSize,
        totalCount: all.length,
        hasMore: hasMore,
      ),
    );
  }

  @override
  Future<ContractorReview> submitProjectReview({
    required String projectId,
    required SubmitContractorReviewRequest request,
  }) async {
    await _store.delay();
    if (request.rating < 1 || request.rating > 5) {
      throw const ValidationException(
        message: 'Overall rating must be between 1 and 5.',
      );
    }

    final project = _store.projects.where((p) => p.id == projectId).firstOrNull;
    if (project == null) {
      throw NotFoundException(message: "Project '$projectId' was not found.");
    }

    final orgId = project.awardedContractorId;
    if (orgId == null || orgId.trim().isEmpty) {
      throw const ValidationException(
        message:
            'This project does not have an awarded contractor organisation to review.',
      );
    }

    final handoverIdx = _store.handovers.indexWhere(
      (h) => h.projectId == projectId,
    );
    final handover = handoverIdx >= 0 ? _store.handovers[handoverIdx] : null;
    final isCompletedOrAcknowledged =
        project.status == ProjectStatus.completed ||
        project.status == ProjectStatus.handedOver ||
        handover?.status == HandoverStatus.acknowledged;

    if (!isCompletedOrAcknowledged) {
      throw const ValidationException(
        message:
            'A verified contractor review can only be submitted after digital handover acknowledgement or project completion.',
      );
    }

    final contractorIdx = _store.contractors.indexWhere((c) => c.id == orgId);
    final alreadyInContractor =
        contractorIdx >= 0 &&
        _store.contractors[contractorIdx].verifiedReviews.any(
          (r) => r.projectId == projectId,
        );
    if (handover?.ownerRating != null || alreadyInContractor) {
      throw const ConflictException(
        message: 'A verified review has already been submitted for this project.',
      );
    }

    final now = DateTime.now().toUtc();
    final trimmedComment = request.comment?.trim() ?? '';
    final newReview = ContractorReview(
      id: 'rev_${now.millisecondsSinceEpoch}',
      projectId: projectId,
      projectType: project.category,
      organisationId: orgId,
      author: _store.ownerProfile.name,
      project: project.title,
      rating: request.rating.toDouble(),
      punctualityRating: request.punctualityRating,
      qualityRating: request.qualityRating,
      budgetRating: request.budgetRating,
      date: now.toIso8601String().split('T').first,
      comment: trimmedComment,
      isVerifiedOwner: true,
      createdAt: now,
    );

    if (handoverIdx >= 0) {
      final current = _store.handovers[handoverIdx];
      _store.handovers[handoverIdx] = current.copyWith(
        ownerRating: request.rating.toDouble(),
        ownerReviewComment: trimmedComment,
        ownerReviewedAt: now,
        rowVersion: current.rowVersion + 1,
      );
    }

    if (contractorIdx >= 0) {
      final firm = _store.contractors[contractorIdx];
      final updatedReviews = [newReview, ...firm.verifiedReviews];
      final newCount = firm.reviewCount + 1;
      final newAvg =
          ((firm.rating * firm.reviewCount) + request.rating) / newCount;
      _store.contractors[contractorIdx] = firm.copyWith(
        rating: double.parse(newAvg.toStringAsFixed(2)),
        reviewCount: newCount,
        verifiedReviews: updatedReviews,
      );
    }

    return newReview;
  }
}
