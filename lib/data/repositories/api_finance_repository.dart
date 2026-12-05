import '../../core/money/money.dart';
import '../../core/network/api_client.dart';
import '../models/finance.dart';
import 'finance_repository.dart';

/// `.NET` ASP.NET Core API v2.4 implementation of [FinanceRepository].
final class ApiFinanceRepository implements FinanceRepository {
  ApiFinanceRepository(this._client);

  final ApiClient _client;

  @override
  Future<ProjectFinanceSummary> getFinanceSummary(String projectId) {
    return _client.get<ProjectFinanceSummary>(
      '/owner/projects/$projectId/finance/summary',
      parser: (data) {
        final json = data as Map<String, dynamic>;
        final rawClaims = json['claims'] as List<dynamic>? ?? const [];
        final rawPayments = json['payments'] as List<dynamic>? ?? const [];
        return ProjectFinanceSummary(
          projectId: projectId,
          approvedContract:
              Money.tryFromJson(json['approvedContractMinorUnits']) ??
              Money.zero(),
          verifiedPaidTotal:
              Money.tryFromJson(json['verifiedPaidTotalMinorUnits']) ??
              Money.zero(),
          pendingVerificationTotal:
              Money.tryFromJson(json['pendingVerificationTotalMinorUnits']) ??
              Money.zero(),
          remainingBalance:
              Money.tryFromJson(json['remainingBalanceMinorUnits']) ??
              Money.zero(),
          plannedCategoryTotal:
              Money.tryFromJson(json['plannedCategoryTotalMinorUnits']) ??
              Money.zero(),
          variationCategoryTotal:
              Money.tryFromJson(json['variationCategoryTotalMinorUnits']) ??
              Money.zero(),
          unforeseenCategoryTotal:
              Money.tryFromJson(json['unforeseenCategoryTotalMinorUnits']) ??
              Money.zero(),
          claims: rawClaims
              .whereType<Map<String, dynamic>>()
              .map(MilestoneClaim.fromJson)
              .toList(growable: false),
          payments: rawPayments
              .whereType<Map<String, dynamic>>()
              .map(ExternalPaymentRecord.fromJson)
              .toList(growable: false),
        );
      },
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
      '/owner/projects/$projectId/payment-events?claimId=$claimId',
      parser: (data) {
        final rawList = data is List
            ? data
            : (data as Map<String, dynamic>)['items'] as List<dynamic>? ??
                  const [];
        return rawList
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
      '/owner/projects/$projectId/claims/$claimId/approve',
      data: {'expectedVersion': expectedVersion},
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
    final action = isDispute ? 'dispute' : 'reject';
    return _client.post<MilestoneClaim>(
      '/owner/projects/$projectId/claims/$claimId/$action',
      data: {
        'reason': reason.trim(),
        'expectedVersion': expectedVersion,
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
    return _client.post<ExternalPaymentRecord>(
      '/owner/projects/$projectId/claims/$claimId/bank-remittance',
      data: {
        'amountSentMinorUnits': amountSent.toJson(),
        'paymentMethod': paymentMethod,
        'referenceNumber': referenceNumber.trim(),
        'dateSent': dateSent.toUtc().toIso8601String(),
        if (receiptDocumentName != null && receiptDocumentName.trim().isNotEmpty)
          'receiptDocumentName': receiptDocumentName.trim(),
      },
      parser: (data) =>
          ExternalPaymentRecord.fromJson(data as Map<String, dynamic>),
    );
  }
}
