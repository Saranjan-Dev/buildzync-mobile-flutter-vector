import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/contractor.dart';
import '../../../data/models/review.dart';
import '../../../data/repositories/repository_providers.dart';
import '../../dashboard/application/dashboard_provider.dart';
import '../../discovery/application/contractors_provider.dart';
import '../../handover/application/handover_provider.dart';
import '../../projects/application/projects_provider.dart';
import '../../workspace/application/workspace_provider.dart';

typedef ProjectReviewQuery = ({String projectId, String? organisationId});

/// Loads paginated public verified reviews & rating summary for a contractor.
final contractorReviewsProvider =
    FutureProvider.family<ContractorReviewsSummary, String>((
      ref,
      organisationId,
    ) {
      return ref
          .watch(reviewRepositoryProvider)
          .getContractorReviews(organisationId);
    });

/// Resolves whether a verified review already exists for [projectId] under its
/// awarded contractor organisation, returning `null` safely if unavailable.
final projectSubmittedReviewProvider =
    FutureProvider.family<ContractorReview?, ProjectReviewQuery>((
      ref,
      query,
    ) async {
      final orgId = query.organisationId;
      if (orgId == null || orgId.trim().isEmpty) {
        return null;
      }
      try {
        final summary = await ref.watch(contractorReviewsProvider(orgId).future);
        for (final review in summary.reviews.items) {
          if (review.projectId == query.projectId) {
            return review;
          }
        }
        return null;
      } catch (_) {
        return null;
      }
    });

final class ReviewActionsNotifier extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<ContractorReview> submitReview({
    required String projectId,
    String? organisationId,
    required SubmitContractorReviewRequest request,
  }) async {
    state = const AsyncLoading();
    try {
      final created = await ref
          .read(reviewRepositoryProvider)
          .submitProjectReview(projectId: projectId, request: request);

      ref.invalidate(projectHandoverProvider(projectId));
      ref.invalidate(projectDetailProvider(projectId));
      ref.invalidate(workspaceSummaryProvider(projectId));
      ref.invalidate(projectsListProvider);
      ref.invalidate(dashboardProvider);
      ref.invalidate(contractorsListProvider);

      final effectiveOrgId = (organisationId != null && organisationId.isNotEmpty)
          ? organisationId
          : (created.organisationId.isNotEmpty ? created.organisationId : null);
      if (effectiveOrgId != null) {
        ref.invalidate(contractorReviewsProvider(effectiveOrgId));
        ref.invalidate(contractorDetailProvider(effectiveOrgId));
        ref.invalidate(
          projectSubmittedReviewProvider((
            projectId: projectId,
            organisationId: effectiveOrgId,
          )),
        );
      }

      state = const AsyncData(null);
      return created;
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    }
  }
}

final reviewActionsProvider =
    NotifierProvider<ReviewActionsNotifier, AsyncValue<void>>(
      ReviewActionsNotifier.new,
    );
