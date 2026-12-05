import '../models/contractor.dart';
import '../models/enums.dart';
import '../models/handover.dart';
import 'handover_repository.dart';
import 'in_memory_owner_store.dart';

/// Swappable in-memory [HandoverRepository] backed by [InMemoryOwnerStore].
final class InMemoryHandoverRepository implements HandoverRepository {
  InMemoryHandoverRepository(this._store);

  final InMemoryOwnerStore _store;

  @override
  Future<DigitalHandover?> getHandover(String projectId) async {
    await _store.delay();
    return _store.handovers
        .where((h) => h.projectId == projectId)
        .firstOrNull;
  }

  @override
  Future<DigitalHandover> acknowledgeHandover({
    required String projectId,
    required String handoverId,
    required int expectedVersion,
  }) async {
    await _store.delay();
    final idx = _store.handovers.indexWhere(
      (h) => h.projectId == projectId && h.id == handoverId,
    );
    if (idx < 0) {
      throw StateError('Handover package $handoverId not found.');
    }
    final current = _store.handovers[idx];
    if (current.rowVersion != expectedVersion) {
      throw StateError('Handover version conflict. Please refresh.');
    }
    final now = DateTime.now().toUtc();
    final updated = current.copyWith(
      status: HandoverStatus.acknowledged,
      acknowledgedAt: now,
      rowVersion: current.rowVersion + 1,
    );
    _store.handovers[idx] = updated;

    final pIdx = _store.projects.indexWhere((p) => p.id == projectId);
    if (pIdx >= 0) {
      _store.projects[pIdx] = _store.projects[pIdx].copyWith(
        status: ProjectStatus.completed,
        rowVersion: _store.projects[pIdx].rowVersion + 1,
        lastUpdated: now,
      );
    }
    return updated;
  }

  @override
  Future<DigitalHandover> returnHandoverForRectification({
    required String projectId,
    required String handoverId,
    required String reason,
    required int expectedVersion,
  }) async {
    await _store.delay();
    if (reason.trim().isEmpty) {
      throw ArgumentError('Return reason is required.');
    }
    final idx = _store.handovers.indexWhere(
      (h) => h.projectId == projectId && h.id == handoverId,
    );
    if (idx < 0) {
      throw StateError('Handover package $handoverId not found.');
    }
    final current = _store.handovers[idx];
    if (current.rowVersion != expectedVersion) {
      throw StateError('Handover version conflict. Please refresh.');
    }
    final updated = current.copyWith(
      status: HandoverStatus.returnedForCompletion,
      returnReason: reason.trim(),
      returnedAt: DateTime.now().toUtc(),
      rowVersion: current.rowVersion + 1,
    );
    _store.handovers[idx] = updated;
    return updated;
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
    await _store.delay();
    if (rating < 1 || rating > 5) {
      throw ArgumentError('Rating must be between 1 and 5.');
    }
    if (comment.trim().isEmpty) {
      throw ArgumentError('Please provide a review comment.');
    }
    final idx = _store.handovers.indexWhere(
      (h) => h.projectId == projectId && h.id == handoverId,
    );
    if (idx < 0) {
      throw StateError('Handover package $handoverId not found.');
    }
    final current = _store.handovers[idx];
    if (current.status != HandoverStatus.acknowledged) {
      throw StateError(
        'Verified review unlocks only after acknowledging handover.',
      );
    }
    final now = DateTime.now().toUtc();
    final updated = current.copyWith(
      ownerRating: rating,
      ownerReviewComment: comment.trim(),
      ownerReviewedAt: now,
      rowVersion: current.rowVersion + 1,
    );
    _store.handovers[idx] = updated;

    // Append verified review to the project's awarded contractor if present.
    final project = _store.projects.where((p) => p.id == projectId).firstOrNull;
    if (project?.awardedContractorId != null) {
      final cIdx = _store.contractors.indexWhere(
        (c) => c.id == project!.awardedContractorId,
      );
      if (cIdx >= 0) {
        final firm = _store.contractors[cIdx];
        final newReview = ContractorReview(
          id: 'rev_${now.millisecondsSinceEpoch}',
          projectId: projectId,
          projectType: project!.category,
          organisationId: firm.id,
          author: _store.ownerProfile.name,
          project: project.title,
          rating: rating,
          punctualityRating: punctualityRating,
          qualityRating: qualityRating,
          budgetRating: budgetRating,
          date: now.toIso8601String().split('T').first,
          comment: comment.trim(),
          isVerifiedOwner: true,
          createdAt: now,
        );
        final updatedReviews = [newReview, ...firm.verifiedReviews];
        final newCount = firm.reviewCount + 1;
        final newAvg =
            ((firm.rating * firm.reviewCount) + rating) / newCount;
        _store.contractors[cIdx] = firm.copyWith(
          rating: double.parse(newAvg.toStringAsFixed(1)),
          reviewCount: newCount,
          verifiedReviews: updatedReviews,
        );
      }
    }
    return updated;
  }
}
