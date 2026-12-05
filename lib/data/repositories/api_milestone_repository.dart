import '../../core/network/api_client.dart';
import '../models/milestone.dart';
import 'milestone_repository.dart';

/// `.NET` ASP.NET Core API v2.4 implementation of [MilestoneRepository].
final class ApiMilestoneRepository implements MilestoneRepository {
  ApiMilestoneRepository(this._client);

  final ApiClient _client;

  @override
  Future<List<Milestone>> getMilestonesForProject(String projectId) {
    return _client.get<List<Milestone>>(
      '/owner/projects/$projectId/milestones',
      parser: (data) {
        final rawList = data is List
            ? data
            : (data as Map<String, dynamic>)['items'] as List<dynamic>? ??
                  const [];
        return rawList
            .whereType<Map<String, dynamic>>()
            .map(Milestone.fromJson)
            .toList(growable: false);
      },
    );
  }

  @override
  Future<Milestone?> getMilestoneById(String projectId, String milestoneId) {
    return _client.get<Milestone?>(
      '/owner/projects/$projectId/milestones/$milestoneId',
      parser: (data) =>
          data is Map<String, dynamic> ? Milestone.fromJson(data) : null,
    );
  }

  @override
  Future<List<MilestoneTask>> getPublishedTasksForMilestone(
    String projectId,
    String milestoneId,
  ) {
    return _client.get<List<MilestoneTask>>(
      '/owner/projects/$projectId/milestones/$milestoneId/tasks',
      parser: (data) {
        final rawList = data is List
            ? data
            : (data as Map<String, dynamic>)['items'] as List<dynamic>? ??
                  const [];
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
      data: {'expectedVersion': expectedVersion},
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
      data: {
        'issueNote': issueNote.trim(),
        'expectedVersion': expectedVersion,
      },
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
  }) {
    return _client.post<MilestoneTask>(
      '/owner/projects/$projectId/milestones/$milestoneId/tasks/$taskId/clarifications',
      data: {'message': message.trim()},
      parser: (data) => MilestoneTask.fromJson(data as Map<String, dynamic>),
    );
  }

  @override
  Future<Milestone> acceptMilestoneQuality({
    required String projectId,
    required String milestoneId,
    required int expectedVersion,
  }) {
    return _client.post<Milestone>(
      '/owner/projects/$projectId/milestones/$milestoneId/accept-quality',
      data: {'expectedVersion': expectedVersion},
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
      '/owner/projects/$projectId/milestones/$milestoneId/reject-quality',
      data: {
        'reason': reason.trim(),
        'expectedVersion': expectedVersion,
      },
      parser: (data) => Milestone.fromJson(data as Map<String, dynamic>),
    );
  }
}
