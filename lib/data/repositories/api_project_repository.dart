import '../../core/money/money.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_envelope.dart';
import '../models/enums.dart';
import '../models/project.dart';
import 'project_repository.dart';

/// `.NET` ASP.NET Core API v2.4 implementation of [ProjectRepository].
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
        if (statusFilter != null) 'status': statusFilter.name,
        if (query != null && query.trim().isNotEmpty) 'query': query.trim(),
      },
      parser: (data) {
        if (data is List) {
          return data
              .whereType<Map<String, dynamic>>()
              .map(Project.fromJson)
              .toList(growable: false);
        }
        return ListEnvelope<Project>.fromJson(
          data as Map<String, dynamic>,
          Project.fromJson,
        ).items;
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
    if (isNew) {
      return _client.post<Project>(
        '/owner/projects',
        data: input.toJson(),
        parser: (data) => Project.fromJson(data as Map<String, dynamic>),
      );
    }
    return _client.put<Project>(
      '/owner/projects/${input.projectId}',
      data: input.toJson(),
      parser: (data) => Project.fromJson(data as Map<String, dynamic>),
    );
  }

  @override
  Future<Project> saveProjectFinanceDraft(ProjectFinanceDraftInput input) {
    return _client.patch<Project>(
      '/owner/projects/${input.projectId}/finance-draft',
      data: input.toJson(),
      parser: (data) => Project.fromJson(data as Map<String, dynamic>),
    );
  }

  @override
  Future<ProjectReadinessReport> evaluateReadiness(String projectId) async {
    final project = await getProjectById(projectId);
    if (project == null) {
      throw StateError('Project $projectId not found.');
    }
    final hasBasicScope =
        project.title.trim().isNotEmpty &&
        project.scopeSummary.trim().length >= 12;
    final hasLocation =
        project.district.trim().isNotEmpty &&
        project.privateSiteAddress.trim().isNotEmpty;
    final hasBudget = project.ownerBudget.isPositive;
    final hasDuration = (project.requestedDurationMonths ?? 0) > 0;
    final hasDocs = project.attachments.isNotEmpty;

    final items = [
      ReadinessChecklistItem(
        id: 'scope',
        label: 'Project Title & Scope Brief',
        detail: '${project.category} · ${project.sizeDescription}',
        isComplete: hasBasicScope,
      ),
      ReadinessChecklistItem(
        id: 'location',
        label: 'District & Private Site Address',
        detail: project.district,
        isComplete: hasLocation,
      ),
      ReadinessChecklistItem(
        id: 'budget',
        label: 'Target Budget & Disclosure Mode',
        detail: project.isBudgetDisclosed ? 'Disclosed' : 'Blind Tender',
        isComplete: hasBudget,
      ),
      ReadinessChecklistItem(
        id: 'duration',
        label: 'Start Date & Target Duration',
        detail: '${project.requestedDurationMonths ?? 0} months',
        isComplete: hasDuration,
      ),
      ReadinessChecklistItem(
        id: 'docs',
        label: 'Drawings & Supporting Media',
        detail: '${project.attachments.length} file(s)',
        isComplete: hasDocs,
        isRequired: false,
      ),
    ];

    final completed = items.where((i) => i.isComplete).length;
    return ProjectReadinessReport(
      project: project,
      items: items,
      readinessPercent: ((completed / items.length) * 100).round(),
      canProceedToTender:
          hasBasicScope && hasLocation && hasBudget && hasDuration,
    );
  }

  @override
  Future<Project> markTenderReady(String projectId) {
    return _client.post<Project>(
      '/owner/projects/$projectId/mark-tender-ready',
      parser: (data) => Project.fromJson(data as Map<String, dynamic>),
    );
  }

  @override
  Future<Project> updateSharedAttachments(
    String projectId,
    Set<String> sharedAttachmentIds,
  ) {
    return _client.patch<Project>(
      '/owner/projects/$projectId/attachments/sharing',
      data: {'sharedAttachmentIds': sharedAttachmentIds.toList()},
      parser: (data) => Project.fromJson(data as Map<String, dynamic>),
    );
  }

  @override
  Future<Project> updateProjectStatus(
    String projectId,
    ProjectStatus status, {
    String? awardedContractorId,
    String? awardedContractorName,
    Money? contractAmount,
  }) {
    return _client.patch<Project>(
      '/owner/projects/$projectId/status',
      data: {
        'status': status.name,
        'awardedContractorId': ?awardedContractorId,
        'awardedContractorName': ?awardedContractorName,
        if (contractAmount != null)
          'contractAmountMinorUnits': contractAmount.toJson(),
      },
      parser: (data) => Project.fromJson(data as Map<String, dynamic>),
    );
  }
}
