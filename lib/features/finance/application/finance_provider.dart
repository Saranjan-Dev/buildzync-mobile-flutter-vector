import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/money/money.dart';
import '../../../data/models/finance.dart';
import '../../../data/repositories/repository_providers.dart';
import '../../workspace/application/workspace_provider.dart';

typedef ClaimQuery = ({String projectId, String claimId});

final claimDetailProvider = FutureProvider.family<MilestoneClaim?, ClaimQuery>(
  (ref, query) {
    return ref
        .watch(financeRepositoryProvider)
        .getClaimById(query.projectId, query.claimId);
  },
);

final claimPaymentsProvider =
    FutureProvider.family<List<ExternalPaymentRecord>, ClaimQuery>((
      ref,
      query,
    ) {
      return ref
          .watch(financeRepositoryProvider)
          .getPaymentsForClaim(query.projectId, query.claimId);
    });

final class FinanceActionsNotifier extends Notifier<void> {
  @override
  void build() {}

  Future<MilestoneClaim> approveClaim({
    required String projectId,
    required String claimId,
    required int expectedVersion,
  }) async {
    final updated = await ref
        .read(financeRepositoryProvider)
        .approveClaim(
          projectId: projectId,
          claimId: claimId,
          expectedVersion: expectedVersion,
        );
    _invalidate(projectId, claimId);
    return updated;
  }

  Future<MilestoneClaim> rejectOrDisputeClaim({
    required String projectId,
    required String claimId,
    required String reason,
    required bool isDispute,
    required int expectedVersion,
  }) async {
    final updated = await ref
        .read(financeRepositoryProvider)
        .rejectOrDisputeClaim(
          projectId: projectId,
          claimId: claimId,
          reason: reason,
          isDispute: isDispute,
          expectedVersion: expectedVersion,
        );
    _invalidate(projectId, claimId);
    return updated;
  }

  Future<ExternalPaymentRecord> recordExternalPaymentSent({
    required String projectId,
    required String claimId,
    required Money amountSent,
    required String paymentMethod,
    required String referenceNumber,
    required DateTime dateSent,
    String? receiptDocumentName,
  }) async {
    final payment = await ref
        .read(financeRepositoryProvider)
        .recordExternalPaymentSent(
          projectId: projectId,
          claimId: claimId,
          amountSent: amountSent,
          paymentMethod: paymentMethod,
          referenceNumber: referenceNumber,
          dateSent: dateSent,
          receiptDocumentName: receiptDocumentName,
        );
    _invalidate(projectId, claimId);
    return payment;
  }

  void _invalidate(String projectId, String claimId) {
    final q = (projectId: projectId, claimId: claimId);
    ref.invalidate(claimDetailProvider(q));
    ref.invalidate(claimPaymentsProvider(q));
    ref.invalidate(projectFinanceSummaryProvider(projectId));
    ref.invalidate(workspaceSummaryProvider(projectId));
  }
}

final financeActionsProvider = NotifierProvider<FinanceActionsNotifier, void>(
  FinanceActionsNotifier.new,
);
