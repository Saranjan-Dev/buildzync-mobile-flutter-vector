import '../../core/network/api_client.dart';
import '../models/milestone.dart';
import 'milestone_repository.dart';

/// Live `.NET` ASP.NET Core Web API implementation of [MilestoneRepository].
final class ApiMilestoneRepository implements MilestoneRepository {
  ApiMilestoneRepository(this._client);

  final ApiClient _client;

  @override
  Future<List<Milestone>> getMilestonesForProject(String projectId) {
    return _client.get<List<Milestone>>(
      '/projects/$projectId/milestones',
      parser: (data) {
        final rawList = data is List
            ? data
            : (data is Map<String, dynamic>
                  ? data['items'] as List<dynamic>? ?? const []
                  : const []);
        return rawList
            .whereType<Map<String, dynamic>>()
            .map(Milestone.fromJson)
            .toList(growable: false);
      },
    );
  }

  @override
  Future<Milestone?> getMilestoneById(
    String projectId,
    String milestoneId,
  ) async {
    final milestones = await getMilestonesForProject(projectId);
    for (final ms in milestones) {
      if (ms.id == milestoneId) return ms;
    }
    return null;
  }

  @override
  Future<List<MilestoneTask>> getPublishedTasksForMilestone(
    String projectId,
    String milestoneId,
  ) {
    return _client.get<List<MilestoneTask>>(
      '/projects/$projectId/milestones/$milestoneId/tasks',
      parser: (data) {
        final rawList = data is List
            ? data
            : (data is Map<String, dynamic>
                  ? data['items'] as List<dynamic>? ?? const []
                  : const []);
        return rawList
            .whereType<Map<String, dynamic>>()
            .map(MilestoneTask.fromJson)
            .where((t) => t.publishedToOwner)
            .toList(growable: false);
      },
    );
  }

  @override
  Future<MilestoneTask> acceptMilestoneTask({
    required String projectId,
    required String milestoneId,
    required String taskId,
    required int expectedVersion,
  }) {
    return _client.post<MilestoneTask>(
      '/owner/projects/$projectId/milestones/$milestoneId/tasks/$taskId/accept',
      parser: (data) => MilestoneTask.fromJson(data as Map<String, dynamic>),
    );
  }

  @override
  Future<MilestoneTask> flagMilestoneTaskIssue({
    required String projectId,
    required String milestoneId,
    required String taskId,
    required String issueNote,
    required int expectedVersion,
  }) {
    return _client.post<MilestoneTask>(
      '/owner/projects/$projectId/milestones/$milestoneId/tasks/$taskId/flag-defect',
      data: {'issueNote': issueNote.trim()},
      parser: (data) => MilestoneTask.fromJson(data as Map<String, dynamic>),
    );
  }

  @override
  Future<MilestoneTask> addTaskClarification({
    required String projectId,
    required String milestoneId,
    required String taskId,
    required String senderName,
    required String message,
  }) async {
    await _client.post<void>(
      '/projects/$projectId/messages',
      data: {'text': '[Task Clarification] ${message.trim()}'},
      parser: (_) {},
    );
    final tasks = await getPublishedTasksForMilestone(projectId, milestoneId);
    return tasks.firstWhere(
      (t) => t.id == taskId,
      orElse: () => throw StateError('Task $taskId not found.'),
    );
  }

  @override
  Future<Milestone> acceptMilestoneQuality({
    required String projectId,
    required String milestoneId,
    required int expectedVersion,
  }) {
    return _client.post<Milestone>(
      '/owner/projects/$projectId/milestones/$milestoneId/accept',
      data: {'expectedRowVersion': expectedVersion},
      parser: (data) => Milestone.fromJson(data as Map<String, dynamic>),
    );
  }

  @override
  Future<Milestone> rejectMilestoneQuality({
    required String projectId,
    required String milestoneId,
    required String reason,
    required int expectedVersion,
  }) {
    return _client.post<Milestone>(
      '/owner/projects/$projectId/milestones/$milestoneId/reject',
      data: {
        'reason': reason.trim(),
        'expectedRowVersion': expectedVersion,
      },
      parser: (data) => Milestone.fromJson(data as Map<String, dynamic>),
    );
  }

  @override
  Future<List<DailySiteReport>> getDailyReports(String projectId) {
    return _client.get<List<DailySiteReport>>(
      '/projects/$projectId/daily-reports',
      parser: (data) {
        final rawList = data is List
            ? data
            : (data is Map<String, dynamic>
                  ? data['items'] as List<dynamic>? ?? const []
                  : const []);
        return rawList
            .whereType<Map<String, dynamic>>()
            .map(DailySiteReport.fromJson)
            .toList(growable: false);
      },
    );
  }
}
