import '../../core/money/money.dart';
import '../models/decision.dart';

/// Contract for Owner curated finish & standard material approvals (`OWN-SCR-026`, `027`).
abstract interface class ApprovalRepository {
  Future<List<OwnerDecisionItem>> getDecisions(String projectId);

  Future<OwnerDecisionItem?> getDecisionById(
    String projectId,
    String decisionId,
  );

  Future<OwnerDecisionItem> selectFinishOption({
    required String projectId,
    required String decisionId,
    required String optionId,
    String? ownerNotes,
    required int expectedVersion,
  });

  Future<OwnerDecisionItem> rejectDecisionOptions({
    required String projectId,
    required String decisionId,
    required String reason,
    required int expectedVersion,
  });

  Future<OwnerDecisionItem> decideStandardMaterial({
    required String projectId,
    required String decisionId,
    required bool approve,
    String? notes,
    required int expectedVersion,
  });

  /// Records an external bank remittance for an approved finish/material advance.
  Future<OwnerDecisionItem> recordMaterialAdvancePayment({
    required String projectId,
    required String decisionId,
    required String bankName,
    required String referenceNumber,
    required Money amount,
    required DateTime sentDate,
  });
}
