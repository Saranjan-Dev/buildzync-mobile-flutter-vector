import '../models/milestone.dart';

/// Repository contract for Construction Progress & Milestone Verification
/// (`OWN-SCR-019`, `OWN-SCR-020`).
abstract interface class MilestoneRepository {
  Future<List<Milestone>> getMilestonesForProject(String projectId);

  Future<Milestone?> getMilestoneById(String projectId, String milestoneId);

  /// Returns only PM-published tasks (`publishedToOwner == true`) visible to the Owner.
  Future<List<MilestoneTask>> getPublishedTasksForMilestone(
    String projectId,
    String milestoneId,
  );

  /// Owner accepts a single PM-published task after reviewing its site photos.
  Future<MilestoneTask> acceptMilestoneTask({
    required String projectId,
    required String milestoneId,
    required String taskId,
    required int expectedVersion,
  });

  /// Owner flags a task-linked defect/issue (replaces removed standalone Snag List).
  Future<MilestoneTask> flagMilestoneTaskIssue({
    required String projectId,
    required String milestoneId,
    required String taskId,
    required String issueNote,
    required int expectedVersion,
  });

  /// Appends a clarification message to a task's Owner–Contractor thread.
  Future<MilestoneTask> addTaskClarification({
    required String projectId,
    required String milestoneId,
    required String taskId,
    required String senderName,
    required String message,
  });

  /// Signs off milestone quality. Enforces the strict 100%-published-tasks-accepted gate.
  Future<Milestone> acceptMilestoneQuality({
    required String projectId,
    required String milestoneId,
    required int expectedVersion,
  });

  /// Rejects milestone quality with a mandatory [reason].
  Future<Milestone> rejectMilestoneQuality({
    required String projectId,
    required String milestoneId,
    required String reason,
    required int expectedVersion,
  });

  /// Lists published daily site diary reports for [projectId].
  Future<List<DailySiteReport>> getDailyReports(String projectId);
}
