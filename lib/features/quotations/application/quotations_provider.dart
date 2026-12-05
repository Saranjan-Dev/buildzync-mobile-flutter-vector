import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/quotation.dart';
import '../../../data/repositories/quotation_repository.dart';
import '../../../data/repositories/repository_providers.dart';
import '../../dashboard/application/dashboard_provider.dart';
import '../../projects/application/projects_provider.dart';
import '../../tenders/application/tenders_provider.dart';

final projectQuotationsProvider =
    FutureProvider.family<List<Quotation>, String>((ref, projectId) {
      return ref
          .watch(quotationRepositoryProvider)
          .getQuotationsForProject(projectId);
    });

final quotationDetailProvider = FutureProvider.family<Quotation?, String>((
  ref,
  quotationId,
) {
  return ref.watch(quotationRepositoryProvider).getQuotationById(quotationId);
});

final quotationComparisonProvider =
    FutureProvider.family<QuotationComparisonSummary, String>((ref, projectId) {
      return ref
          .watch(quotationRepositoryProvider)
          .compareQuotations(projectId);
    });

final class QuotationActionsNotifier extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<Quotation> postClarification({
    required String projectId,
    required String quotationId,
    required String senderName,
    required String message,
    String? attachmentName,
  }) async {
    state = const AsyncLoading();
    try {
      final updated = await ref
          .read(quotationRepositoryProvider)
          .postClarification(
            quotationId: quotationId,
            senderName: senderName,
            message: message,
            attachmentName: attachmentName,
          );
      _invalidateScopes(projectId, quotationId);
      state = const AsyncData(null);
      return updated;
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    }
  }

  Future<Quotation> acceptQuotation({
    required String projectId,
    required String quotationId,
  }) async {
    state = const AsyncLoading();
    try {
      final updated = await ref
          .read(quotationRepositoryProvider)
          .acceptQuotation(projectId: projectId, quotationId: quotationId);
      _invalidateScopes(projectId, quotationId);
      state = const AsyncData(null);
      return updated;
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    }
  }

  Future<Quotation> requestRevision({
    required String projectId,
    required String quotationId,
    required String reason,
    required String ownerName,
  }) async {
    state = const AsyncLoading();
    try {
      final updated = await ref
          .read(quotationRepositoryProvider)
          .requestRevision(
            quotationId: quotationId,
            reason: reason,
            ownerName: ownerName,
          );
      _invalidateScopes(projectId, quotationId);
      state = const AsyncData(null);
      return updated;
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    }
  }

  Future<Quotation> rejectQuotation({
    required String projectId,
    required String quotationId,
    required String reason,
  }) async {
    state = const AsyncLoading();
    try {
      final updated = await ref
          .read(quotationRepositoryProvider)
          .rejectQuotation(
            projectId: projectId,
            quotationId: quotationId,
            reason: reason,
          );
      _invalidateScopes(projectId, quotationId);
      state = const AsyncData(null);
      return updated;
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    }
  }

  void _invalidateScopes(String projectId, String quotationId) {
    ref.invalidate(quotationDetailProvider(quotationId));
    ref.invalidate(projectQuotationsProvider(projectId));
    ref.invalidate(quotationComparisonProvider(projectId));
    ref.invalidate(projectInvitationsProvider(projectId));
    ref.invalidate(projectDetailProvider(projectId));
    ref.invalidate(projectsListProvider);
    ref.invalidate(dashboardProvider);
  }
}

final quotationActionsProvider =
    NotifierProvider<QuotationActionsNotifier, AsyncValue<void>>(
      QuotationActionsNotifier.new,
    );
