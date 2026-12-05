import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/money/money.dart';
import '../../../data/models/decision.dart';
import '../../../data/repositories/repository_providers.dart';
import '../../workspace/application/workspace_provider.dart';

typedef DecisionQuery = ({String projectId, String decisionId});

final projectDecisionsProvider =
    FutureProvider.family<List<OwnerDecisionItem>, String>((ref, projectId) {
      return ref.watch(approvalRepositoryProvider).getDecisions(projectId);
    });

final decisionDetailProvider =
    FutureProvider.family<OwnerDecisionItem?, DecisionQuery>((ref, query) {
      return ref
          .watch(approvalRepositoryProvider)
          .getDecisionById(query.projectId, query.decisionId);
    });

final class ApprovalActionsNotifier extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<OwnerDecisionItem> selectFinishOption({
    required String projectId,
    required String decisionId,
    required String optionId,
    String? ownerNotes,
    required int expectedVersion,
  }) async {
    state = const AsyncLoading();
    try {
      final updated = await ref
          .read(approvalRepositoryProvider)
          .selectFinishOption(
            projectId: projectId,
            decisionId: decisionId,
            optionId: optionId,
            ownerNotes: ownerNotes,
            expectedVersion: expectedVersion,
          );
      _invalidate(projectId, decisionId);
      state = const AsyncData(null);
      return updated;
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    }
  }

  Future<OwnerDecisionItem> rejectDecisionOptions({
    required String projectId,
    required String decisionId,
    required String reason,
    required int expectedVersion,
  }) async {
    state = const AsyncLoading();
    try {
      final updated = await ref
          .read(approvalRepositoryProvider)
          .rejectDecisionOptions(
            projectId: projectId,
            decisionId: decisionId,
            reason: reason,
            expectedVersion: expectedVersion,
          );
      _invalidate(projectId, decisionId);
      state = const AsyncData(null);
      return updated;
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    }
  }

  Future<OwnerDecisionItem> decideStandardMaterial({
    required String projectId,
    required String decisionId,
    required bool approve,
    String? notes,
    required int expectedVersion,
  }) async {
    state = const AsyncLoading();
    try {
      final updated = await ref
          .read(approvalRepositoryProvider)
          .decideStandardMaterial(
            projectId: projectId,
            decisionId: decisionId,
            approve: approve,
            notes: notes,
            expectedVersion: expectedVersion,
          );
      _invalidate(projectId, decisionId);
      state = const AsyncData(null);
      return updated;
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    }
  }

  Future<OwnerDecisionItem> recordMaterialAdvancePayment({
    required String projectId,
    required String decisionId,
    required String bankName,
    required String referenceNumber,
    required Money amount,
    required DateTime sentDate,
  }) async {
    state = const AsyncLoading();
    try {
      final updated = await ref
          .read(approvalRepositoryProvider)
          .recordMaterialAdvancePayment(
            projectId: projectId,
            decisionId: decisionId,
            bankName: bankName,
            referenceNumber: referenceNumber,
            amount: amount,
            sentDate: sentDate,
          );
      _invalidate(projectId, decisionId);
      state = const AsyncData(null);
      return updated;
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    }
  }

  void _invalidate(String projectId, String decisionId) {
    ref.invalidate(projectDecisionsProvider(projectId));
    ref.invalidate(
      decisionDetailProvider((projectId: projectId, decisionId: decisionId)),
    );
    ref.invalidate(workspaceSummaryProvider(projectId));
  }
}

final approvalActionsProvider =
    NotifierProvider<ApprovalActionsNotifier, AsyncValue<void>>(
      ApprovalActionsNotifier.new,
    );
