import 'package:flutter/foundation.dart';

import '../../core/money/money.dart';
import '../models/finance.dart';

/// Aggregated financial summary for `FinanceTabView` (`OWN-SCR-023`).
@immutable
final class ProjectFinanceSummary {
  const ProjectFinanceSummary({
    required this.projectId,
    required this.approvedContract,
    required this.verifiedPaidTotal,
    required this.pendingVerificationTotal,
    required this.remainingBalance,
    required this.plannedCategoryTotal,
    required this.variationCategoryTotal,
    required this.unforeseenCategoryTotal,
    required this.claims,
    required this.payments,
  });

  final String projectId;
  final Money approvedContract;
  final Money verifiedPaidTotal;
  final Money pendingVerificationTotal;
  final Money remainingBalance;
  final Money plannedCategoryTotal;
  final Money variationCategoryTotal;
  final Money unforeseenCategoryTotal;
  final List<MilestoneClaim> claims;
  final List<ExternalPaymentRecord> payments;
}

/// Repository contract for Finance, Milestone Claims & External Payment Proof
/// (`OWN-SCR-023`, `OWN-SCR-024`).
abstract interface class FinanceRepository {
  Future<ProjectFinanceSummary> getFinanceSummary(String projectId);

  Future<MilestoneClaim?> getClaimById(String projectId, String claimId);

  Future<List<ExternalPaymentRecord>> getPaymentsForClaim(
    String projectId,
    String claimId,
  );

  Future<MilestoneClaim> approveClaim({
    required String projectId,
    required String claimId,
    required int expectedVersion,
  });

  Future<MilestoneClaim> rejectOrDisputeClaim({
    required String projectId,
    required String claimId,
    required String reason,
    required bool isDispute,
    required int expectedVersion,
  });

  /// Records an external bank payment made outside BuildZync (`PAY-XAPP-01`),
  /// transitioning the claim to `paidSent` pending contractor bank verification.
  Future<ExternalPaymentRecord> recordExternalPaymentSent({
    required String projectId,
    required String claimId,
    required Money amountSent,
    required String paymentMethod,
    required String referenceNumber,
    required DateTime dateSent,
    String? receiptDocumentName,
  });
}
