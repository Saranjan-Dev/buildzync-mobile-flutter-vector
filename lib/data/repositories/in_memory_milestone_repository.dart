import '../models/enums.dart';
import '../models/milestone.dart';
import 'in_memory_owner_store.dart';
import 'milestone_repository.dart';

/// Swappable in-memory [MilestoneRepository] backed by [InMemoryOwnerStore].
final class InMemoryMilestoneRepository implements MilestoneRepository {
  InMemoryMilestoneRepository(this._store);

  final InMemoryOwnerStore _store;

  @override
  Future<List<Milestone>> getMilestonesForProject(String projectId) async {
    await _store.delay();
    return List<Milestone>.unmodifiable(
      _store.milestones.where((m) => m.projectId == projectId),
    );
  }

  @override
  Future<Milestone?> getMilestoneById(
    String projectId,
    String milestoneId,
  ) async {
    await _store.delay();
    return _store.milestones
        .where((m) => m.projectId == projectId && m.id == milestoneId)
        .firstOrNull;
  }

  @override
  Future<List<MilestoneTask>> getPublishedTasksForMilestone(
    String projectId,
    String milestoneId,
  ) async {
    await _store.delay();
    return List<MilestoneTask>.unmodifiable(
      _store.milestoneTasks.where(
        (t) =>
            t.projectId == projectId &&
            t.milestoneId == milestoneId &&
            t.publishedToOwner,
      ),
    );
  }

  @override
  Future<MilestoneTask> acceptMilestoneTask({
    required String projectId,
    required String milestoneId,
    required String taskId,
    required int expectedVersion,
  }) async {
    await _store.delay();
    final idx = _store.milestoneTasks.indexWhere(
      (t) =>
          t.id == taskId &&
          t.milestoneId == milestoneId &&
          t.projectId == projectId &&
          t.publishedToOwner,
    );
    if (idx < 0) {
      throw StateError('Published task $taskId not found.');
    }
    final current = _store.milestoneTasks[idx];
    if (current.rowVersion != expectedVersion) {
      throw StateError('Task was updated concurrently. Please refresh.');
    }

    final updated = current.copyWith(
      ownerAccepted: true,
      ownerAcceptedAt: DateTime.now().toUtc(),
      ownerIssueStatus: current.ownerIssueNote != null ? 'Resolved' : null,
      rowVersion: current.rowVersion + 1,
    );
    _store.milestoneTasks[idx] = updated;
    _recomputeMilestoneAcceptedPercent(projectId, milestoneId);
    return updated;
  }

  @override
  Future<MilestoneTask> flagMilestoneTaskIssue({
    required String projectId,
    required String milestoneId,
    required String taskId,
    required String issueNote,
    required int expectedVersion,
  }) async {
    await _store.delay();
    final trimmed = issueNote.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('Issue description is required.');
    }
    final idx = _store.milestoneTasks.indexWhere(
      (t) =>
          t.id == taskId &&
          t.milestoneId == milestoneId &&
          t.projectId == projectId &&
          t.publishedToOwner,
    );
    if (idx < 0) {
      throw StateError('Published task $taskId not found.');
    }
    final current = _store.milestoneTasks[idx];
    if (current.rowVersion != expectedVersion) {
      throw StateError('Task was updated concurrently. Please refresh.');
    }

    final updated = current.copyWith(
      ownerAccepted: false,
      ownerIssueNote: trimmed,
      ownerIssueStatus: 'Open',
      clarificationThread: [
        ...current.clarificationThread,
        'Owner (Issue Flagged): $trimmed',
      ],
      rowVersion: current.rowVersion + 1,
    );
    _store.milestoneTasks[idx] = updated;
    _recomputeMilestoneAcceptedPercent(projectId, milestoneId);
    return updated;
  }

  @override
  Future<MilestoneTask> addTaskClarification({
    required String projectId,
    required String milestoneId,
    required String taskId,
    required String senderName,
    required String message,
  }) async {
    await _store.delay();
    final trimmed = message.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('Clarification message cannot be empty.');
    }
    final idx = _store.milestoneTasks.indexWhere(
      (t) =>
          t.id == taskId &&
          t.milestoneId == milestoneId &&
          t.projectId == projectId &&
          t.publishedToOwner,
    );
    if (idx < 0) {
      throw StateError('Published task $taskId not found.');
    }
    final current = _store.milestoneTasks[idx];
    final updated = current.copyWith(
      clarificationThread: [
        ...current.clarificationThread,
        '$senderName: $trimmed',
      ],
      rowVersion: current.rowVersion + 1,
    );
    _store.milestoneTasks[idx] = updated;
    return updated;
  }

  @override
  Future<Milestone> acceptMilestoneQuality({
    required String projectId,
    required String milestoneId,
    required int expectedVersion,
  }) async {
    await _store.delay();
    final msIdx = _store.milestones.indexWhere(
      (m) => m.id == milestoneId && m.projectId == projectId,
    );
    if (msIdx < 0) {
      throw StateError('Milestone $milestoneId not found.');
    }
    final current = _store.milestones[msIdx];
    if (current.rowVersion != expectedVersion) {
      throw StateError('Milestone was updated concurrently. Please refresh.');
    }

    final publishedTasks = _store.milestoneTasks
        .where(
          (t) =>
              t.projectId == projectId &&
              t.milestoneId == milestoneId &&
              t.publishedToOwner,
        )
        .toList();
    if (publishedTasks.isEmpty || publishedTasks.any((t) => !t.ownerAccepted)) {
      throw StateError(
        'All PM-published tasks must be accepted by the Owner before signing off milestone quality.',
      );
    }

    final updated = current.copyWith(
      status: MilestoneStatus.accepted,
      acceptedPercentComplete: 100,
      rowVersion: current.rowVersion + 1,
    );
    _store.milestones[msIdx] = updated;
    _recomputeProjectProgress(projectId);
    return updated;
  }

  @override
  Future<Milestone> rejectMilestoneQuality({
    required String projectId,
    required String milestoneId,
    required String reason,
    required int expectedVersion,
  }) async {
    await _store.delay();
    final trimmed = reason.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('Rejection reason is required.');
    }
    final msIdx = _store.milestones.indexWhere(
      (m) => m.id == milestoneId && m.projectId == projectId,
    );
    if (msIdx < 0) {
      throw StateError('Milestone $milestoneId not found.');
    }
    final current = _store.milestones[msIdx];
    if (current.rowVersion != expectedVersion) {
      throw StateError('Milestone was updated concurrently. Please refresh.');
    }

    final updated = current.copyWith(
      status: MilestoneStatus.rejected,
      progressNotes: 'Owner rejected: $trimmed',
      rowVersion: current.rowVersion + 1,
    );
    _store.milestones[msIdx] = updated;
    _recomputeProjectProgress(projectId);
    return updated;
  }

  void _recomputeMilestoneAcceptedPercent(String projectId, String milestoneId) {
    final msIdx = _store.milestones.indexWhere(
      (m) => m.id == milestoneId && m.projectId == projectId,
    );
    if (msIdx < 0) return;

    final publishedTasks = _store.milestoneTasks
        .where(
          (t) =>
              t.projectId == projectId &&
              t.milestoneId == milestoneId &&
              t.publishedToOwner,
        )
        .toList();
    if (publishedTasks.isEmpty) return;

    final acceptedCount = publishedTasks.where((t) => t.ownerAccepted).length;
    final pct = ((acceptedCount / publishedTasks.length) * 100).round();
    final current = _store.milestones[msIdx];
    _store.milestones[msIdx] = current.copyWith(
      acceptedPercentComplete: pct,
      status: current.status == MilestoneStatus.accepted && pct < 100
          ? MilestoneStatus.inspected
          : current.status,
    );
    _recomputeProjectProgress(projectId);
  }

  void _recomputeProjectProgress(String projectId) {
    final pIdx = _store.projects.indexWhere((p) => p.id == projectId);
    if (pIdx < 0) return;
    final projectMilestones = _store.milestones
        .where((m) => m.projectId == projectId)
        .toList();
    if (projectMilestones.isEmpty) return;

    var totalWeight = 0.0;
    var weightedReported = 0.0;
    var weightedAccepted = 0.0;
    for (final ms in projectMilestones) {
      totalWeight += ms.weightPercentage;
      weightedReported += ms.reportedPercentComplete * ms.weightPercentage;
      weightedAccepted += ms.acceptedPercentComplete * ms.weightPercentage;
    }
    if (totalWeight <= 0) return;

    final project = _store.projects[pIdx];
    _store.projects[pIdx] = project.copyWith(
      reportedProgressPercent: (weightedReported / totalWeight).round().clamp(0, 100),
      acceptedProgressPercent: (weightedAccepted / totalWeight).round().clamp(0, 100),
      lastUpdated: DateTime.now().toUtc(),
    );
  }

  @override
  Future<List<DailySiteReport>> getDailyReports(String projectId) async {
    await _store.delay();
    return const [];
  }
}
