import '../../core/money/money.dart';
import '../models/decision.dart';
import '../models/enums.dart';
import 'approval_repository.dart';
import 'in_memory_owner_store.dart';

/// Swappable in-memory [ApprovalRepository] backed by [InMemoryOwnerStore].
final class InMemoryApprovalRepository implements ApprovalRepository {
  InMemoryApprovalRepository(this._store);

  final InMemoryOwnerStore _store;

  @override
  Future<List<OwnerDecisionItem>> getDecisions(String projectId) async {
    await _store.delay();
    return _store.decisions
        .where((d) => d.projectId == projectId)
        .toList(growable: false);
  }

  @override
  Future<OwnerDecisionItem?> getDecisionById(
    String projectId,
    String decisionId,
  ) async {
    await _store.delay();
    return _store.decisions
        .where((d) => d.projectId == projectId && d.id == decisionId)
        .firstOrNull;
  }

  @override
  Future<OwnerDecisionItem> selectFinishOption({
    required String projectId,
    required String decisionId,
    required String optionId,
    String? ownerNotes,
    required int expectedVersion,
  }) async {
    await _store.delay();
    final idx = _store.decisions.indexWhere(
      (d) => d.projectId == projectId && d.id == decisionId,
    );
    if (idx < 0) {
      throw StateError('Decision $decisionId not found.');
    }
    final current = _store.decisions[idx];
    if (current.version != expectedVersion) {
      throw StateError('Decision version conflict. Please refresh.');
    }
    final selected = current.options
        .where((o) => o.id == optionId)
        .firstOrNull;
    if (selected == null) {
      throw ArgumentError('Selected option $optionId does not exist.');
    }

    final updated = current.copyWith(
      isDecided: true,
      selectedOptionId: selected.id,
      selectedOptionName: selected.name,
      decisionResult: DecisionResult.approved,
      ownerNotes: ownerNotes?.trim().isNotEmpty == true
          ? ownerNotes!.trim()
          : current.ownerNotes,
      version: current.version + 1,
    );
    _store.decisions[idx] = updated;
    return updated;
  }

  @override
  Future<OwnerDecisionItem> rejectDecisionOptions({
    required String projectId,
    required String decisionId,
    required String reason,
    required int expectedVersion,
  }) async {
    await _store.delay();
    if (reason.trim().isEmpty) {
      throw ArgumentError('Rejection rationale is required.');
    }
    final idx = _store.decisions.indexWhere(
      (d) => d.projectId == projectId && d.id == decisionId,
    );
    if (idx < 0) {
      throw StateError('Decision $decisionId not found.');
    }
    final current = _store.decisions[idx];
    if (current.version != expectedVersion) {
      throw StateError('Decision version conflict. Please refresh.');
    }
    final updated = current.copyWith(
      isDecided: true,
      decisionResult: DecisionResult.rejected,
      ownerNotes: reason.trim(),
      version: current.version + 1,
    );
    _store.decisions[idx] = updated;
    return updated;
  }

  @override
  Future<OwnerDecisionItem> decideStandardMaterial({
    required String projectId,
    required String decisionId,
    required bool approve,
    String? notes,
    required int expectedVersion,
  }) async {
    await _store.delay();
    if (!approve && (notes == null || notes.trim().isEmpty)) {
      throw ArgumentError('Please provide a reason when rejecting a spec.');
    }
    final idx = _store.decisions.indexWhere(
      (d) => d.projectId == projectId && d.id == decisionId,
    );
    if (idx < 0) {
      throw StateError('Decision $decisionId not found.');
    }
    final current = _store.decisions[idx];
    if (current.version != expectedVersion) {
      throw StateError('Decision version conflict. Please refresh.');
    }
    final updated = current.copyWith(
      isDecided: true,
      decisionResult:
          approve ? DecisionResult.approved : DecisionResult.rejected,
      ownerNotes: notes?.trim().isNotEmpty == true
          ? notes!.trim()
          : current.ownerNotes,
      version: current.version + 1,
    );
    _store.decisions[idx] = updated;
    return updated;
  }

  @override
  Future<OwnerDecisionItem> recordMaterialAdvancePayment({
    required String projectId,
    required String decisionId,
    required String bankName,
    required String referenceNumber,
    required Money amount,
    required DateTime sentDate,
  }) async {
    await _store.delay();
    if (bankName.trim().isEmpty ||
        referenceNumber.trim().isEmpty ||
        !amount.isPositive) {
      throw ArgumentError(
        'Bank name, reference number, and positive amount are required.',
      );
    }
    final idx = _store.decisions.indexWhere(
      (d) => d.projectId == projectId && d.id == decisionId,
    );
    if (idx < 0) {
      throw StateError('Decision $decisionId not found.');
    }
    final current = _store.decisions[idx];
    final updated = current.copyWith(
      claimStatus: DecisionClaimStatus.paymentSent,
      claimedAmount: amount,
      paymentBankName: bankName.trim(),
      paymentReferenceNumber: referenceNumber.trim(),
      paymentSentDate: sentDate,
      version: current.version + 1,
    );
    _store.decisions[idx] = updated;
    return updated;
  }
}
