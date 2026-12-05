import '../../core/money/money.dart';
import '../models/variation.dart';

/// Contract for scope variation requests and approvals (`OWN-SCR-028`, `029`).
abstract interface class VariationRepository {
  Future<List<VariationRequest>> getVariations(String projectId);

  Future<VariationRequest?> getVariationById(
    String projectId,
    String variationId,
  );

  Future<VariationRequest> requestVariation({
    required String projectId,
    required String workItem,
    required String description,
    required String reason,
    Money? estimatedCost,
    int? estimatedDays,
  });

  /// Approves an assessed variation and applies contract adjustment once.
  Future<VariationRequest> approveVariation({
    required String projectId,
    required String variationId,
    required int expectedVersion,
  });

  Future<VariationRequest> rejectVariation({
    required String projectId,
    required String variationId,
    required String reason,
    required int expectedVersion,
  });

  Future<VariationRequest> requestClarification({
    required String projectId,
    required String variationId,
    required String note,
    required int expectedVersion,
  });

  Future<VariationRequest> withdrawVariation({
    required String projectId,
    required String variationId,
    required int expectedVersion,
  });
}
