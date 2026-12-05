import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/handover.dart';
import '../../../data/repositories/repository_providers.dart';
import '../../dashboard/application/dashboard_provider.dart';
import '../../discovery/application/contractors_provider.dart';
import '../../projects/application/projects_provider.dart';
import '../../workspace/application/workspace_provider.dart';

final projectHandoverProvider = FutureProvider.family<DigitalHandover?, String>(
  (ref, projectId) {
    return ref.watch(handoverRepositoryProvider).getHandover(projectId);
  },
);

final class HandoverActionsNotifier extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<DigitalHandover> acknowledgeHandover({
    required String projectId,
    required String handoverId,
    required int expectedVersion,
  }) async {
    state = const AsyncLoading();
    try {
      final updated = await ref
          .read(handoverRepositoryProvider)
          .acknowledgeHandover(
            projectId: projectId,
            handoverId: handoverId,
            expectedVersion: expectedVersion,
          );
      _invalidate(projectId);
      state = const AsyncData(null);
      return updated;
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    }
  }

  Future<DigitalHandover> returnForRectification({
    required String projectId,
    required String handoverId,
    required String reason,
    required int expectedVersion,
  }) async {
    state = const AsyncLoading();
    try {
      final updated = await ref
          .read(handoverRepositoryProvider)
          .returnHandoverForRectification(
            projectId: projectId,
            handoverId: handoverId,
            reason: reason,
            expectedVersion: expectedVersion,
          );
      _invalidate(projectId);
      state = const AsyncData(null);
      return updated;
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    }
  }

  Future<DigitalHandover> submitContractorReview({
    required String projectId,
    required String handoverId,
    required double rating,
    required String comment,
    int? punctualityRating,
    int? qualityRating,
    int? budgetRating,
  }) async {
    state = const AsyncLoading();
    try {
      final updated = await ref
          .read(handoverRepositoryProvider)
          .submitContractorReview(
            projectId: projectId,
            handoverId: handoverId,
            rating: rating,
            comment: comment,
            punctualityRating: punctualityRating,
            qualityRating: qualityRating,
            budgetRating: budgetRating,
          );
      _invalidate(projectId);
      ref.invalidate(contractorsListProvider);
      state = const AsyncData(null);
      return updated;
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    }
  }

  void _invalidate(String projectId) {
    ref.invalidate(projectHandoverProvider(projectId));
    ref.invalidate(workspaceSummaryProvider(projectId));
    ref.invalidate(projectDetailProvider(projectId));
    ref.invalidate(projectsListProvider);
    ref.invalidate(dashboardProvider);
  }
}

final handoverActionsProvider =
    NotifierProvider<HandoverActionsNotifier, AsyncValue<void>>(
      HandoverActionsNotifier.new,
    );
