import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/tender.dart';
import '../../../data/repositories/repository_providers.dart';
import '../../../data/repositories/tender_repository.dart';
import '../../dashboard/application/dashboard_provider.dart';
import '../../projects/application/projects_provider.dart';

final projectInvitationsProvider =
    FutureProvider.family<List<TenderInvitation>, String>((ref, projectId) {
      return ref
          .watch(tenderRepositoryProvider)
          .getInvitationsForProject(projectId);
    });

final class TenderActionsNotifier extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<List<TenderInvitation>> dispatchCompetitiveTender(
    DispatchTenderRequest request,
  ) async {
    state = const AsyncLoading();
    try {
      final created = await ref
          .read(tenderRepositoryProvider)
          .dispatchCompetitiveTender(request);
      _invalidateProjectScopes(request.projectId);
      state = const AsyncData(null);
      return created;
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    }
  }

  Future<TenderInvitation> dispatchDirectRequest({
    required String projectId,
    required String contractorId,
    required Set<String> sharedAttachmentIds,
  }) async {
    state = const AsyncLoading();
    try {
      final created = await ref
          .read(tenderRepositoryProvider)
          .dispatchDirectRequest(
            projectId: projectId,
            contractorId: contractorId,
            sharedAttachmentIds: sharedAttachmentIds,
          );
      _invalidateProjectScopes(projectId);
      state = const AsyncData(null);
      return created;
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    }
  }

  Future<List<TenderInvitation>> issueScopeAddendum({
    required String projectId,
    required String note,
    String? documentUrl,
  }) async {
    state = const AsyncLoading();
    try {
      final updated = await ref
          .read(tenderRepositoryProvider)
          .issueScopeAddendum(
            projectId: projectId,
            note: note,
            documentUrl: documentUrl,
          );
      _invalidateProjectScopes(projectId);
      state = const AsyncData(null);
      return updated;
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    }
  }

  Future<TenderInvitation> cancelInvitation({
    required String projectId,
    required String invitationId,
    required String reason,
  }) async {
    state = const AsyncLoading();
    try {
      final cancelled = await ref
          .read(tenderRepositoryProvider)
          .cancelInvitation(
            invitationId: invitationId,
            reason: reason,
            projectId: projectId,
          );
      _invalidateProjectScopes(projectId);
      state = const AsyncData(null);
      return cancelled;
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    }
  }

  void _invalidateProjectScopes(String projectId) {
    ref.invalidate(projectInvitationsProvider(projectId));
    ref.invalidate(projectDetailProvider(projectId));
    ref.invalidate(projectsListProvider);
    ref.invalidate(dashboardProvider);
  }
}

final tenderActionsProvider =
    NotifierProvider<TenderActionsNotifier, AsyncValue<void>>(
      TenderActionsNotifier.new,
    );
