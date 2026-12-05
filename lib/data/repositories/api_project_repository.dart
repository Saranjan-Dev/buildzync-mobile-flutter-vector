import '../../core/money/money.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_envelope.dart';
import '../models/enums.dart';
import '../models/project.dart';
import 'project_repository.dart';

/// Live `.NET` ASP.NET Core Web API implementation of [ProjectRepository].
final class ApiProjectRepository implements ProjectRepository {
  ApiProjectRepository(this._client);

  final ApiClient _client;

  @override
  Future<List<Project>> getOwnerProjects({
    ProjectStatus? statusFilter,
    String? query,
  }) {
    return _client.get<List<Project>>(
      '/owner/projects',
      queryParameters: {
        if (statusFilter != null) 'status': statusFilter.toBackendApiString(),
        if (query != null && query.trim().isNotEmpty) 'search': query.trim(),
      },
      parser: (data) {
        if (data is List) {
          return data
              .whereType<Map<String, dynamic>>()
              .map(Project.fromJson)
              .toList(growable: false);
        }
        if (data is Map<String, dynamic>) {
          return ListEnvelope<Project>.fromJson(
            data,
            Project.fromJson,
          ).items;
        }
        return const <Project>[];
      },
    );
  }

  @override
  Future<Project?> getProjectById(String projectId) {
    return _client.get<Project?>(
      '/owner/projects/$projectId',
      parser: (data) =>
          data is Map<String, dynamic> ? Project.fromJson(data) : null,
    );
  }

  @override
  Future<Project> saveProjectBasicDraft(ProjectBasicDraftInput input) {
    final isNew = input.projectId == null || input.projectId == 'new';
    final projectType = switch (input.category.trim()) {
      'Eco Villa' || 'Villa' => 'Villa',
      'Commercial' => 'Commercial',
      'Industrial' => 'Industrial',
      'Renovation' => 'Renovation',
      _ => 'Residential',
    };

    if (isNew) {
      return _client.post<Project>(
        '/owner/projects',
        data: {
          'title': input.title.trim(),
          'projectType': projectType,
          'location': input.privateSiteAddress.trim(),
          'district': input.district.trim(),
          'sizeDescription': input.sizeDescription.trim(),
          'scopeSummary': input.scopeSummary.trim(),
          'requestedHandoverMonths': 12,
        },
        parser: (data) => Project.fromJson(data as Map<String, dynamic>),
      );
    }

    return _client.patch<Project>(
      '/owner/projects/${input.projectId}',
      data: {
        'title': input.title.trim(),
        'projectType': projectType,
        'location': input.privateSiteAddress.trim(),
        'district': input.district.trim(),
        'sizeDescription': input.sizeDescription.trim(),
        'scopeSummary': input.scopeSummary.trim(),
      },
      parser: (data) => Project.fromJson(data as Map<String, dynamic>),
    );
  }

  @override
  Future<Project> saveProjectFinanceDraft(ProjectFinanceDraftInput input) {
    final start = input.requestedStartDate.toUtc();
    final startDateOnly =
        '${start.year.toString().padLeft(4, '0')}-'
        '${start.month.toString().padLeft(2, '0')}-'
        '${start.day.toString().padLeft(2, '0')}';
    return _client.patch<Project>(
      '/owner/projects/${input.projectId}',
      data: {
        'baselineBudgetMinorUnits': input.ownerBudget.toJson(),
        'isBudgetDisclosed': input.isBudgetDisclosed,
        'requestedHandoverMonths': input.requestedDurationMonths,
        'startDate': startDateOnly,
      },
      parser: (data) => Project.fromJson(data as Map<String, dynamic>),
    );
  }

  @override
  Future<ProjectReadinessReport> evaluateReadiness(String projectId) async {
    final results = await Future.wait<dynamic>([
      getProjectById(projectId),
      _client.get<Map<String, dynamic>>(
        '/owner/projects/$projectId/readiness',
        parser: (data) =>
            data is Map<String, dynamic> ? data : const <String, dynamic>{},
      ),
    ]);

    final project = results[0] as Project?;
    if (project == null) {
      throw StateError('Project $projectId not found.');
    }
    final readinessJson = results[1] as Map<String, dynamic>;
    final rawChecks = readinessJson['checks'] as List<dynamic>? ?? const [];

    final items = rawChecks
        .whereType<Map<String, dynamic>>()
        .map(
          (check) => ReadinessChecklistItem(
            id: check['key'] as String? ?? '',
            label: check['label'] as String? ?? '',
            detail: check['message'] as String? ?? '',
            isComplete: check['passed'] as bool? ?? false,
          ),
        )
        .toList(growable: false);

    return ProjectReadinessReport(
      project: project,
      items: items,
      readinessPercent:
          (readinessJson['readinessPct'] as num?)?.toInt() ?? 0,
      canProceedToTender: readinessJson['isReadyForTender'] as bool? ?? false,
    );
  }

  @override
  Future<Project> markTenderReady(String projectId) async {
    await _client.post<void>(
      '/owner/projects/$projectId/mark-tender-ready',
      parser: (_) {},
    );
    final updated = await getProjectById(projectId);
    if (updated == null) {
      throw StateError('Project $projectId not found after mark-tender-ready.');
    }
    return updated;
  }

  @override
  Future<void> deleteProject(String projectId) {
    return _client.delete<void>(
      '/owner/projects/$projectId',
      parser: (_) {},
    );
  }

  @override
  Future<List<ProjectStatusHistoryItem>> getProjectStatusHistory(
    String projectId,
  ) {
    return _client.get<List<ProjectStatusHistoryItem>>(
      '/projects/$projectId/status-history',
      parser: (data) {
        final rawList = data is List
            ? data
            : (data is Map<String, dynamic>
                  ? data['items'] as List<dynamic>? ?? const []
                  : const []);
        return rawList
            .whereType<Map<String, dynamic>>()
            .map(ProjectStatusHistoryItem.fromJson)
            .toList(growable: false);
      },
    );
  }

  @override
  Future<Project> updateSharedAttachments(
    String projectId,
    Set<String> sharedAttachmentIds,
  ) async {
    // Sharing selection is transmitted per-contractor at tender creation time.
    final project = await getProjectById(projectId);
    if (project == null) {
      throw StateError('Project $projectId not found.');
    }
    final updatedAttachments = project.attachments
        .map(
          (a) => a.copyWith(
            isSharedWithContractors: sharedAttachmentIds.contains(a.id),
          ),
        )
        .toList(growable: false);
    return project.copyWith(attachments: updatedAttachments);
  }

  @override
  Future<Project> updateProjectStatus(
    String projectId,
    ProjectStatus status, {
    String? awardedContractorId,
    String? awardedContractorName,
    Money? contractAmount,
  }) async {
    // Domain transitions occur via mark-tender-ready / tender / award / sign endpoints.
    final project = await getProjectById(projectId);
    if (project == null) {
      throw StateError('Project $projectId not found.');
    }
    return project;
  }
}
