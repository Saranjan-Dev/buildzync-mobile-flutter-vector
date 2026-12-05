import '../../core/money/money.dart';
import '../models/enums.dart';
import '../models/finance.dart';
import 'finance_repository.dart';
import 'in_memory_owner_store.dart';

/// Swappable in-memory [FinanceRepository] backed by [InMemoryOwnerStore].
final class InMemoryFinanceRepository implements FinanceRepository {
  InMemoryFinanceRepository(this._store);

  final InMemoryOwnerStore _store;

  @override
  Future<ProjectFinanceSummary> getFinanceSummary(String projectId) async {
    await _store.delay();
    final project = _store.projects.where((p) => p.id == projectId).firstOrNull;
    final approvedContract = project != null && project.approvedContract.isPositive
        ? project.approvedContract
        : (project?.ownerBudget ?? Money.zero());

    final claims = _store.milestoneClaims
        .where((c) => c.projectId == projectId)
        .toList()
      ..sort((a, b) => b.submittedAt.compareTo(a.submittedAt));

    final payments = _store.externalPayments
        .where((p) => p.projectId == projectId)
        .toList()
      ..sort((a, b) => b.dateSent.compareTo(a.dateSent));

    var verifiedPaid = Money.zero();
    var pendingVerification = Money.zero();
    for (final payment in payments) {
      if (payment.contractorAcknowledged) {
        verifiedPaid =
            verifiedPaid + (payment.amountAcknowledged ?? payment.amountSent);
      } else {
        pendingVerification = pendingVerification + payment.amountSent;
      }
    }

    var plannedTotal = Money.zero();
    var variationTotal = Money.zero();
    var unforeseenTotal = Money.zero();
    for (final claim in claims) {
      if (claim.status == ClaimStatus.rejected) continue;
      plannedTotal = plannedTotal + claim.plannedBaseCost;
      variationTotal = variationTotal + claim.variationExtraCost;
      unforeseenTotal = unforeseenTotal + claim.unforeseenExtraCost;
    }

    final remaining = approvedContract - verifiedPaid;
    return ProjectFinanceSummary(
      projectId: projectId,
      approvedContract: approvedContract,
      verifiedPaidTotal: verifiedPaid,
      pendingVerificationTotal: pendingVerification,
      remainingBalance: remaining.isNegative ? Money.zero() : remaining,
      plannedCategoryTotal: plannedTotal,
      variationCategoryTotal: variationTotal,
      unforeseenCategoryTotal: unforeseenTotal,
      claims: List<MilestoneClaim>.unmodifiable(claims),
      payments: List<ExternalPaymentRecord>.unmodifiable(payments),
    );
  }

  @override
  Future<MilestoneClaim?> getClaimById(String projectId, String claimId) async {
    await _store.delay();
    return _store.milestoneClaims
        .where((c) => c.projectId == projectId && c.id == claimId)
        .firstOrNull;
  }

  @override
  Future<List<ExternalPaymentRecord>> getPaymentsForClaim(
    String projectId,
    String claimId,
  ) async {
    await _store.delay();
    final list = _store.externalPayments
        .where((p) => p.projectId == projectId && p.claimId == claimId)
        .toList()
      ..sort((a, b) => b.dateSent.compareTo(a.dateSent));
    return List<ExternalPaymentRecord>.unmodifiable(list);
  }

  @override
  Future<MilestoneClaim> approveClaim({
    required String projectId,
    required String claimId,
    required int expectedVersion,
  }) async {
    await _store.delay();
    final idx = _store.milestoneClaims.indexWhere(
      (c) => c.id == claimId && c.projectId == projectId,
    );
    if (idx < 0) {
      throw StateError('Milestone claim $claimId not found.');
    }
    final current = _store.milestoneClaims[idx];
    if (current.rowVersion != expectedVersion) {
      throw StateError('Claim was updated concurrently. Please refresh.');
    }
    if (current.status != ClaimStatus.submitted &&
        current.status != ClaimStatus.clarificationRequested) {
      throw StateError(
        'Only submitted claims can be approved (current: ${current.status.name}).',
      );
    }

    final updated = current.copyWith(
      status: ClaimStatus.approved,
      approvedAt: DateTime.now().toUtc(),
      rowVersion: current.rowVersion + 1,
    );
    _store.milestoneClaims[idx] = updated;
    return updated;
  }

  @override
  Future<MilestoneClaim> rejectOrDisputeClaim({
    required String projectId,
    required String claimId,
    required String reason,
    required bool isDispute,
    required int expectedVersion,
  }) async {
    await _store.delay();
    final trimmed = reason.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('A reason is required to reject or dispute a claim.');
    }
    final idx = _store.milestoneClaims.indexWhere(
      (c) => c.id == claimId && c.projectId == projectId,
    );
    if (idx < 0) {
      throw StateError('Milestone claim $claimId not found.');
    }
    final current = _store.milestoneClaims[idx];
    if (current.rowVersion != expectedVersion) {
      throw StateError('Claim was updated concurrently. Please refresh.');
    }

    final updated = current.copyWith(
      status: isDispute ? ClaimStatus.disputed : ClaimStatus.rejected,
      rejectionReason: trimmed,
      rowVersion: current.rowVersion + 1,
    );
    _store.milestoneClaims[idx] = updated;
    return updated;
  }

  @override
  Future<ExternalPaymentRecord> recordExternalPaymentSent({
    required String projectId,
    required String claimId,
    required Money amountSent,
    required String paymentMethod,
    required String referenceNumber,
    required DateTime dateSent,
    String? receiptDocumentName,
  }) async {
    await _store.delay();
    if (!amountSent.isPositive) {
      throw ArgumentError('Payment amount must be greater than zero.');
    }
    final trimmedRef = referenceNumber.trim();
    if (trimmedRef.isEmpty) {
      throw ArgumentError('Bank reference number is required.');
    }

    final idx = _store.milestoneClaims.indexWhere(
      (c) => c.id == claimId && c.projectId == projectId,
    );
    if (idx < 0) {
      throw StateError('Milestone claim $claimId not found.');
    }
    final claim = _store.milestoneClaims[idx];
    if (claim.status != ClaimStatus.approved &&
        claim.status != ClaimStatus.paidSent) {
      throw StateError(
        'Approve the claim before recording an external bank payment.',
      );
    }

    final payment = ExternalPaymentRecord(
      id: _store.nextId('pay'),
      projectId: projectId,
      claimId: claimId,
      amountSent: amountSent,
      dateSent: dateSent.toUtc(),
      paymentMethod: paymentMethod,
      referenceNumber: trimmedRef,
      receiptDocumentName: receiptDocumentName?.trim().isNotEmpty == true
          ? receiptDocumentName!.trim()
          : null,
      contractorAcknowledged: false,
    );
    _store.externalPayments.insert(0, payment);

    _store.milestoneClaims[idx] = claim.copyWith(
      status: ClaimStatus.paidSent,
      rowVersion: claim.rowVersion + 1,
    );
    return payment;
  }
}
