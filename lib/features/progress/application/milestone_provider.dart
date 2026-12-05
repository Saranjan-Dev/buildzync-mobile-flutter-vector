import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/milestone.dart';
import '../../../data/repositories/repository_providers.dart';
import '../../dashboard/application/dashboard_provider.dart';
import '../../projects/application/projects_provider.dart';
import '../../workspace/application/workspace_provider.dart';

typedef MilestoneQuery = ({String projectId, String milestoneId});

final milestoneDetailProvider = FutureProvider.family<Milestone?, MilestoneQuery>(
  (ref, query) {
    return ref
        .watch(milestoneRepositoryProvider)
        .getMilestoneById(query.projectId, query.milestoneId);
  },
);

final milestonePublishedTasksProvider =
    FutureProvider.family<List<MilestoneTask>, MilestoneQuery>((ref, query) {
      return ref
          .watch(milestoneRepositoryProvider)
          .getPublishedTasksForMilestone(query.projectId, query.milestoneId);
    });

final class MilestoneActionsNotifier extends Notifier<void> {
  @override
  void build() {}

  Future<MilestoneTask> acceptTask({
    required String projectId,
    required String milestoneId,
    required String taskId,
    required int expectedVersion,
  }) async {
    final updated = await ref
        .read(milestoneRepositoryProvider)
        .acceptMilestoneTask(
          projectId: projectId,
          milestoneId: milestoneId,
          taskId: taskId,
          expectedVersion: expectedVersion,
        );
    _invalidate(projectId, milestoneId);
    return updated;
  }

  Future<MilestoneTask> flagTaskIssue({
    required String projectId,
    required String milestoneId,
    required String taskId,
    required String issueNote,
    required int expectedVersion,
  }) async {
    final updated = await ref
        .read(milestoneRepositoryProvider)
        .flagMilestoneTaskIssue(
          projectId: projectId,
          milestoneId: milestoneId,
          taskId: taskId,
          issueNote: issueNote,
          expectedVersion: expectedVersion,
        );
    _invalidate(projectId, milestoneId);
    return updated;
  }

  Future<MilestoneTask> addTaskClarification({
    required String projectId,
    required String milestoneId,
    required String taskId,
    required String senderName,
    required String message,
  }) async {
    final updated = await ref
        .read(milestoneRepositoryProvider)
        .addTaskClarification(
          projectId: projectId,
          milestoneId: milestoneId,
          taskId: taskId,
          senderName: senderName,
          message: message,
        );
    _invalidate(projectId, milestoneId);
    return updated;
  }

  Future<Milestone> acceptMilestoneQuality({
    required String projectId,
    required String milestoneId,
    required int expectedVersion,
  }) async {
    final updated = await ref
        .read(milestoneRepositoryProvider)
        .acceptMilestoneQuality(
          projectId: projectId,
          milestoneId: milestoneId,
          expectedVersion: expectedVersion,
        );
    _invalidate(projectId, milestoneId);
    return updated;
  }

  Future<Milestone> rejectMilestoneQuality({
    required String projectId,
    required String milestoneId,
    required String reason,
    required int expectedVersion,
  }) async {
    final updated = await ref
        .read(milestoneRepositoryProvider)
        .rejectMilestoneQuality(
          projectId: projectId,
          milestoneId: milestoneId,
          reason: reason,
          expectedVersion: expectedVersion,
        );
    _invalidate(projectId, milestoneId);
    return updated;
  }

  void _invalidate(String projectId, String milestoneId) {
    final q = (projectId: projectId, milestoneId: milestoneId);
    ref.invalidate(milestoneDetailProvider(q));
    ref.invalidate(milestonePublishedTasksProvider(q));
    ref.invalidate(projectMilestonesProvider(projectId));
    ref.invalidate(workspaceSummaryProvider(projectId));
    ref.invalidate(projectsListProvider);
    ref.invalidate(projectDetailProvider(projectId));
    ref.invalidate(dashboardProvider);
  }
}

final milestoneActionsProvider =
    NotifierProvider<MilestoneActionsNotifier, void>(
      MilestoneActionsNotifier.new,
    );
