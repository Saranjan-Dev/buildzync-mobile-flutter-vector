import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app_routes.dart';
import '../../../data/models/enums.dart';
import '../../../data/models/project.dart';
import '../../../data/repositories/project_repository.dart';
import '../../../data/repositories/repository_providers.dart';
import '../../dashboard/application/dashboard_provider.dart';

/// Resolves the canonical Owner screen route for a given [ProjectStatus] (`OWN-UC-007`).
String resolveProjectRoute(Project project) {
  return switch (project.status) {
    ProjectStatus.draft || ProjectStatus.tenderReady =>
      AppRoutes.projectDraftReadinessPath(project.id),
    ProjectStatus.tendering || ProjectStatus.directRequest =>
      AppRoutes.tenderTrackingPath(project.id),
    ProjectStatus.awarded => '/project/${project.id}/agreement/direct',
    ProjectStatus.active ||
    ProjectStatus.onHold ||
    ProjectStatus.completed ||
    ProjectStatus.handedOver => AppRoutes.projectWorkspacePath(project.id),
  };
}

/// Manages Owner project portfolio list and mutations (`OWN-SCR-009`..`012`).
final class ProjectsListNotifier extends AsyncNotifier<List<Project>> {
  @override
  Future<List<Project>> build() {
    return ref.watch(projectRepositoryProvider).getOwnerProjects();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(projectRepositoryProvider).getOwnerProjects(),
    );
  }

  Future<Project> saveBasicDraft(ProjectBasicDraftInput input) async {
    final saved = await ref
        .read(projectRepositoryProvider)
        .saveProjectBasicDraft(input);
    _invalidateRelated(saved.id);
    return saved;
  }

  Future<Project> saveFinanceDraft(ProjectFinanceDraftInput input) async {
    final saved = await ref
        .read(projectRepositoryProvider)
        .saveProjectFinanceDraft(input);
    _invalidateRelated(saved.id);
    return saved;
  }

  Future<Project> markTenderReady(String projectId) async {
    final updated = await ref
        .read(projectRepositoryProvider)
        .markTenderReady(projectId);
    _invalidateRelated(projectId);
    return updated;
  }

  Future<Project> updateSharedAttachments(
    String projectId,
    Set<String> sharedAttachmentIds,
  ) async {
    final updated = await ref
        .read(projectRepositoryProvider)
        .updateSharedAttachments(projectId, sharedAttachmentIds);
    _invalidateRelated(projectId);
    return updated;
  }

  void _invalidateRelated(String projectId) {
    ref.invalidateSelf();
    ref.invalidate(projectDetailProvider(projectId));
    ref.invalidate(projectReadinessProvider(projectId));
    ref.invalidate(dashboardProvider);
  }
}

final projectsListProvider =
    AsyncNotifierProvider<ProjectsListNotifier, List<Project>>(
      ProjectsListNotifier.new,
    );

final projectDetailProvider = FutureProvider.family<Project?, String>((
  ref,
  projectId,
) {
  if (projectId.isEmpty || projectId == 'new') {
    return Future<Project?>.value(null);
  }
  return ref.watch(projectRepositoryProvider).getProjectById(projectId);
});

final projectReadinessProvider =
    FutureProvider.family<ProjectReadinessReport, String>((ref, projectId) {
      return ref.watch(projectRepositoryProvider).evaluateReadiness(projectId);
    });
