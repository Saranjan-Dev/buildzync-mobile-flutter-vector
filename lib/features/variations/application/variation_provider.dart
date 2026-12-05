import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/money/money.dart';
import '../../../data/models/variation.dart';
import '../../../data/repositories/repository_providers.dart';
import '../../dashboard/application/dashboard_provider.dart';
import '../../projects/application/projects_provider.dart';
import '../../workspace/application/workspace_provider.dart';

typedef VariationQuery = ({String projectId, String variationId});

final projectVariationsProvider =
    FutureProvider.family<List<VariationRequest>, String>((ref, projectId) {
      return ref.watch(variationRepositoryProvider).getVariations(projectId);
    });

final variationDetailProvider =
    FutureProvider.family<VariationRequest?, VariationQuery>((ref, query) {
      return ref
          .watch(variationRepositoryProvider)
          .getVariationById(query.projectId, query.variationId);
    });

final class VariationActionsNotifier extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<VariationRequest> requestVariation({
    required String projectId,
    required String workItem,
    required String description,
    required String reason,
    Money? estimatedCost,
    int? estimatedDays,
  }) async {
    state = const AsyncLoading();
    try {
      final created = await ref
          .read(variationRepositoryProvider)
          .requestVariation(
            projectId: projectId,
            workItem: workItem,
            description: description,
            reason: reason,
            estimatedCost: estimatedCost,
            estimatedDays: estimatedDays,
          );
      _invalidate(projectId, created.id);
      state = const AsyncData(null);
      return created;
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    }
  }

  Future<VariationRequest> approveVariation({
    required String projectId,
    required String variationId,
    required int expectedVersion,
  }) async {
    state = const AsyncLoading();
    try {
      final updated = await ref
          .read(variationRepositoryProvider)
          .approveVariation(
            projectId: projectId,
            variationId: variationId,
            expectedVersion: expectedVersion,
          );
      _invalidate(projectId, variationId);
      state = const AsyncData(null);
      return updated;
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    }
  }

  Future<VariationRequest> rejectVariation({
    required String projectId,
    required String variationId,
    required String reason,
    required int expectedVersion,
  }) async {
    state = const AsyncLoading();
    try {
      final updated = await ref
          .read(variationRepositoryProvider)
          .rejectVariation(
            projectId: projectId,
            variationId: variationId,
            reason: reason,
            expectedVersion: expectedVersion,
          );
      _invalidate(projectId, variationId);
      state = const AsyncData(null);
      return updated;
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    }
  }

  Future<VariationRequest> requestClarification({
    required String projectId,
    required String variationId,
    required String note,
    required int expectedVersion,
  }) async {
    state = const AsyncLoading();
    try {
      final updated = await ref
          .read(variationRepositoryProvider)
          .requestClarification(
            projectId: projectId,
            variationId: variationId,
            note: note,
            expectedVersion: expectedVersion,
          );
      _invalidate(projectId, variationId);
      state = const AsyncData(null);
      return updated;
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    }
  }

  Future<VariationRequest> withdrawVariation({
    required String projectId,
    required String variationId,
    required int expectedVersion,
  }) async {
    state = const AsyncLoading();
    try {
      final updated = await ref
          .read(variationRepositoryProvider)
          .withdrawVariation(
            projectId: projectId,
            variationId: variationId,
            expectedVersion: expectedVersion,
          );
      _invalidate(projectId, variationId);
      state = const AsyncData(null);
      return updated;
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    }
  }

  void _invalidate(String projectId, String variationId) {
    ref.invalidate(projectVariationsProvider(projectId));
    ref.invalidate(
      variationDetailProvider((projectId: projectId, variationId: variationId)),
    );
    ref.invalidate(workspaceSummaryProvider(projectId));
    ref.invalidate(projectDetailProvider(projectId));
    ref.invalidate(projectsListProvider);
    ref.invalidate(dashboardProvider);
  }
}

final variationActionsProvider =
    NotifierProvider<VariationActionsNotifier, AsyncValue<void>>(
      VariationActionsNotifier.new,
    );
