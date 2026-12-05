import '../models/handover.dart';

/// Contract for Digital Handover review and Contractor Rating (`OWN-SCR-031`).
abstract interface class HandoverRepository {
  Future<DigitalHandover?> getHandover(String projectId);

  Future<DigitalHandover> acknowledgeHandover({
    required String projectId,
    required String handoverId,
    required int expectedVersion,
  });

  Future<DigitalHandover> returnHandoverForRectification({
    required String projectId,
    required String handoverId,
    required String reason,
    required int expectedVersion,
  });

  Future<DigitalHandover> submitContractorReview({
    required String projectId,
    required String handoverId,
    required double rating,
    required String comment,
    int? punctualityRating,
    int? qualityRating,
    int? budgetRating,
  });
}
