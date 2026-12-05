import '../../core/money/money.dart';
import '../../core/network/api_client.dart';
import '../models/finance.dart';
import 'finance_repository.dart';

/// Live `.NET` ASP.NET Core Web API implementation of [FinanceRepository].
final class ApiFinanceRepository implements FinanceRepository {
  ApiFinanceRepository(this._client);

  final ApiClient _client;

  @override
  Future<ProjectFinanceSummary> getFinanceSummary(String projectId) async {
    final results = await Future.wait<dynamic>([
      _client.get<Map<String, dynamic>>(
        '/owner/projects/$projectId/finance/summary',
        parser: (data) =>
            data is Map<String, dynamic> ? data : const <String, dynamic>{},
      ),
      _client.get<List<Map<String, dynamic>>>(
        '/projects/$projectId/claims',
        parser: (data) {
          final rawList = data is List
              ? data
              : (data is Map<String, dynamic>
                    ? data['items'] as List<dynamic>? ?? const []
                    : const []);
          return rawList
              .whereType<Map<String, dynamic>>()
              .toList(growable: false);
        },
      ),
    ]);

    final summaryJson = results[0] as Map<String, dynamic>;
    final rawClaims = results[1] as List<Map<String, dynamic>>;

    final claims = rawClaims
        .map(MilestoneClaim.fromJson)
        .toList(growable: false);

    final payments = <ExternalPaymentRecord>[];
    for (final claimMap in rawClaims) {
      final rawEvents = claimMap['paymentEvents'] as List<dynamic>? ?? const [];
      for (final ev in rawEvents.whereType<Map<String, dynamic>>()) {
        payments.add(ExternalPaymentRecord.fromJson(ev));
      }
    }

    var pendingVerificationTotal = Money.zero();
    for (final payment in payments) {
      if (!payment.contractorAcknowledged && !payment.isDiscrepancy) {
        pendingVerificationTotal =
            pendingVerificationTotal + payment.amountSent;
      }
    }

    var plannedCategoryTotal = Money.zero();
    var variationCategoryTotal = Money.zero();
    var unforeseenCategoryTotal = Money.zero();
    for (final claim in claims) {
      plannedCategoryTotal = plannedCategoryTotal + claim.plannedBaseCost;
      variationCategoryTotal =
          variationCategoryTotal + claim.variationExtraCost;
      unforeseenCategoryTotal =
          unforeseenCategoryTotal + claim.unforeseenExtraCost;
    }

    if (claims.isEmpty) {
      plannedCategoryTotal =
          Money.tryFromJson(summaryJson['baselineAgreementMinorUnits']) ??
          Money.zero();
      variationCategoryTotal =
          Money.tryFromJson(summaryJson['approvedVariationsNetMinorUnits']) ??
          Money.zero();
    }

    return ProjectFinanceSummary(
      projectId: projectId,
      approvedContract:
          Money.tryFromJson(summaryJson['approvedContractMinorUnits']) ??
          Money.zero(),
      verifiedPaidTotal:
          Money.tryFromJson(
            summaryJson['totalVerifiedPaidMinorUnits'] ??
                summaryJson['verifiedPaidTotalMinorUnits'],
          ) ??
          Money.zero(),
      pendingVerificationTotal:
          Money.tryFromJson(summaryJson['pendingVerificationTotalMinorUnits']) ??
          pendingVerificationTotal,
      remainingBalance:
          Money.tryFromJson(
            summaryJson['remainingContractBalanceMinorUnits'] ??
                summaryJson['remainingBalanceMinorUnits'],
          ) ??
          Money.zero(),
      plannedCategoryTotal: plannedCategoryTotal,
      variationCategoryTotal: variationCategoryTotal,
      unforeseenCategoryTotal: unforeseenCategoryTotal,
      claims: claims,
      payments: List<ExternalPaymentRecord>.unmodifiable(payments),
    );
  }

  @override
  Future<MilestoneClaim?> getClaimById(String projectId, String claimId) {
    return _client.get<MilestoneClaim?>(
      '/owner/projects/$projectId/claims/$claimId',
      parser: (data) =>
          data is Map<String, dynamic> ? MilestoneClaim.fromJson(data) : null,
    );
  }

  @override
  Future<List<ExternalPaymentRecord>> getPaymentsForClaim(
    String projectId,
    String claimId,
  ) {
    return _client.get<List<ExternalPaymentRecord>>(
      '/owner/projects/$projectId/claims/$claimId',
      parser: (data) {
        if (data is! Map<String, dynamic>) return const [];
        final rawEvents = data['paymentEvents'] as List<dynamic>? ?? const [];
        return rawEvents
            .whereType<Map<String, dynamic>>()
            .map(ExternalPaymentRecord.fromJson)
            .toList(growable: false);
      },
    );
  }

  @override
  Future<MilestoneClaim> approveClaim({
    required String projectId,
    required String claimId,
    required int expectedVersion,
  }) {
    return _client.post<MilestoneClaim>(
      '/owner/projects/$projectId/claims/$claimId/decision',
      data: {
        'decision': 'Approve',
        'expectedRowVersion': expectedVersion,
      },
      parser: (data) => MilestoneClaim.fromJson(data as Map<String, dynamic>),
    );
  }

  @override
  Future<MilestoneClaim> rejectOrDisputeClaim({
    required String projectId,
    required String claimId,
    required String reason,
    required bool isDispute,
    required int expectedVersion,
  }) {
    return _client.post<MilestoneClaim>(
      '/owner/projects/$projectId/claims/$claimId/decision',
      data: {
        'decision': isDispute ? 'Dispute' : 'Reject',
        'reason': reason.trim(),
        'expectedRowVersion': expectedVersion,
      },
      parser: (data) => MilestoneClaim.fromJson(data as Map<String, dynamic>),
    );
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
  }) {
    final normalizedMethod = paymentMethod.replaceAll(' ', '');
    final idempotencyKey =
        'remit_${claimId}_${referenceNumber.trim()}_${amountSent.toJson()}';
    return _client.post<ExternalPaymentRecord>(
      '/owner/projects/$projectId/claims/$claimId/bank-remittance',
      idempotencyKey: idempotencyKey,
      data: {
        'amountMinorUnits': amountSent.toJson(),
        'paymentReference': referenceNumber.trim(),
        'paymentMethod':
            normalizedMethod.isEmpty ? 'BankTransfer' : normalizedMethod,
        'transferredAt': dateSent.toUtc().toIso8601String(),
        if (receiptDocumentName != null && receiptDocumentName.trim().isNotEmpty)
          'slipFileUrl': receiptDocumentName.trim(),
        'idempotencyKey': idempotencyKey,
      },
      parser: (data) =>
          ExternalPaymentRecord.fromJson(data as Map<String, dynamic>),
    );
  }
}
