import '../../core/money/money.dart';
import '../models/enums.dart';
import '../models/project.dart';
import 'in_memory_owner_store.dart';
import 'project_repository.dart';

/// Swappable in-memory [ProjectRepository] implementation backed by [InMemoryOwnerStore].
final class InMemoryProjectRepository implements ProjectRepository {
  InMemoryProjectRepository(this._store);

  final InMemoryOwnerStore _store;

  @override
  Future<List<Project>> getOwnerProjects({
    ProjectStatus? statusFilter,
    String? query,
  }) async {
    await _store.delay();
    final normalizedQuery = query?.trim().toLowerCase() ?? '';
    final filtered = _store.projects.where((project) {
      if (statusFilter != null && project.status != statusFilter) {
        return false;
      }
      if (normalizedQuery.isNotEmpty) {
        final matchesTitle = project.title.toLowerCase().contains(
          normalizedQuery,
        );
        final matchesDistrict = project.district.toLowerCase().contains(
          normalizedQuery,
        );
        final matchesCategory = project.category.toLowerCase().contains(
          normalizedQuery,
        );
        if (!matchesTitle && !matchesDistrict && !matchesCategory) {
          return false;
        }
      }
      return true;
    }).toList();

    filtered.sort((a, b) => b.lastUpdated.compareTo(a.lastUpdated));
    return List<Project>.unmodifiable(filtered);
  }

  @override
  Future<Project?> getProjectById(String projectId) async {
    await _store.delay();
    for (final project in _store.projects) {
      if (project.id == projectId) return project;
    }
    return null;
  }

  @override
  Future<Project> saveProjectBasicDraft(ProjectBasicDraftInput input) async {
    await _store.delay();
    if (input.title.trim().isEmpty) {
      throw ArgumentError('Project title is required.');
    }
    if (input.district.trim().isEmpty) {
      throw ArgumentError('Project district is required.');
    }
    if (input.scopeSummary.trim().isEmpty) {
      throw ArgumentError('Project scope summary is required.');
    }

    final now = DateTime.now().toUtc();
    final existingId = input.projectId;
    if (existingId != null && existingId != 'new') {
      final index = _store.projects.indexWhere((p) => p.id == existingId);
      if (index != -1) {
        final existing = _store.projects[index];
        final updated = existing.copyWith(
          title: input.title.trim(),
          category: input.category.trim(),
          district: input.district.trim(),
          privateSiteAddress: input.privateSiteAddress.trim(),
          sizeDescription: input.sizeDescription.trim(),
          scopeSummary: input.scopeSummary.trim(),
          attachments: input.attachments,
          rowVersion: existing.rowVersion + 1,
          lastUpdated: now,
        );
        _store.projects[index] = updated;
        return updated;
      }
    }

    final created = Project(
      id: _store.nextId('proj'),
      title: input.title.trim(),
      category: input.category.trim(),
      district: input.district.trim(),
      privateSiteAddress: input.privateSiteAddress.trim(),
      sizeDescription: input.sizeDescription.trim(),
      scopeSummary: input.scopeSummary.trim(),
      ownerBudget: Money.zero(),
      isBudgetDisclosed: false,
      requestedStartDate: now.add(const Duration(days: 30)),
      status: ProjectStatus.draft,
      attachments: input.attachments,
      originalContract: Money.zero(),
      approvedContract: Money.zero(),
      scopeVersion: 1,
      rowVersion: 1,
      lastUpdated: now,
    );
    _store.projects.insert(0, created);
    return created;
  }

  @override
  Future<Project> saveProjectFinanceDraft(
    ProjectFinanceDraftInput input,
  ) async {
    await _store.delay();
    if (!input.ownerBudget.isPositive) {
      throw ArgumentError('Target budget must be greater than zero.');
    }
    if (input.requestedDurationMonths <= 0) {
      throw ArgumentError('Requested duration must be at least 1 month.');
    }

    final index = _store.projects.indexWhere((p) => p.id == input.projectId);
    if (index == -1) {
      throw StateError('Project ${input.projectId} not found.');
    }

    final existing = _store.projects[index];
    final computedCompletion =
        input.targetCompletionDate ??
        DateTime.utc(
          input.requestedStartDate.year,
          input.requestedStartDate.month + input.requestedDurationMonths,
          input.requestedStartDate.day,
        );

    final updated = existing.copyWith(
      ownerBudget: input.ownerBudget,
      isBudgetDisclosed: input.isBudgetDisclosed,
      requestedStartDate: input.requestedStartDate,
      requestedDurationMonths: input.requestedDurationMonths,
      targetCompletionDate: computedCompletion,
      rowVersion: existing.rowVersion + 1,
      lastUpdated: DateTime.now().toUtc(),
    );
    _store.projects[index] = updated;
    return updated;
  }

  @override
  Future<ProjectReadinessReport> evaluateReadiness(String projectId) async {
    await _store.delay();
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
        detail: hasBasicScope
            ? '${project.category} scope defined (${project.sizeDescription.isEmpty ? 'scale noted' : project.sizeDescription})'
            : 'Complete project title and structured construction scope.',
        isComplete: hasBasicScope,
      ),
      ReadinessChecklistItem(
        id: 'location',
        label: 'District & Private Site Address',
        detail: hasLocation
            ? '${project.district} (exact address kept private until award)'
            : 'Provide district and private site address.',
        isComplete: hasLocation,
      ),
      ReadinessChecklistItem(
        id: 'budget',
        label: 'Target Budget & Disclosure Mode',
        detail: hasBudget
            ? (project.isBudgetDisclosed
                  ? 'Budget set & visible to invited firms'
                  : 'Budget set (Blind Tender — undisclosed to bidders)')
            : 'Enter a positive LKR target budget.',
        isComplete: hasBudget,
      ),
      ReadinessChecklistItem(
        id: 'duration',
        label: 'Start Date & Target Duration',
        detail: hasDuration
            ? '${project.requestedDurationMonths} months requested'
            : 'Set a positive construction duration in months.',
        isComplete: hasDuration,
      ),
      ReadinessChecklistItem(
        id: 'docs',
        label: 'Drawings & Supporting Media (Recommended)',
        detail: hasDocs
            ? '${project.attachments.length} file(s) attached for selective sharing'
            : 'Attach plans or site photos to help contractors price accurately.',
        isComplete: hasDocs,
        isRequired: false,
      ),
    ];

    final completedCount = items.where((item) => item.isComplete).length;
    final readinessPercent = ((completedCount / items.length) * 100).round();
    final canProceedToTender =
        hasBasicScope && hasLocation && hasBudget && hasDuration;

    return ProjectReadinessReport(
      project: project,
      items: items,
      readinessPercent: readinessPercent,
      canProceedToTender: canProceedToTender,
    );
  }

  @override
  Future<Project> markTenderReady(String projectId) async {
    await _store.delay();
    final report = await evaluateReadiness(projectId);
    if (!report.canProceedToTender) {
      throw StateError(
        'Project is not ready for tendering. Complete required scope, location, budget, and duration fields.',
      );
    }

    final index = _store.projects.indexWhere((p) => p.id == projectId);
    final current = _store.projects[index];
    if (current.status != ProjectStatus.draft &&
        current.status != ProjectStatus.tenderReady) {
      return current;
    }

    final updated = current.copyWith(
      status: ProjectStatus.tenderReady,
      rowVersion: current.rowVersion + 1,
      lastUpdated: DateTime.now().toUtc(),
    );
    _store.projects[index] = updated;
    return updated;
  }

  @override
  Future<void> deleteProject(String projectId) async {
    await _store.delay();
    _store.projects.removeWhere((p) => p.id == projectId);
  }

  @override
  Future<List<ProjectStatusHistoryItem>> getProjectStatusHistory(
    String projectId,
  ) async {
    await _store.delay();
    final project = await getProjectById(projectId);
    if (project == null) return const [];
    return [
      ProjectStatusHistoryItem(
        id: 'hist_${project.id}_1',
        projectId: project.id,
        fromStatus: null,
        toStatus: project.status,
        changedByUserId: _store.ownerProfile.id,
        changedByRole: 'ProjectOwner',
        note: 'Current status',
        occurredAt: project.lastUpdated,
      ),
    ];
  }

  @override
  Future<Project> updateSharedAttachments(
    String projectId,
    Set<String> sharedAttachmentIds,
  ) async {
    await _store.delay();
    final index = _store.projects.indexWhere((p) => p.id == projectId);
    if (index == -1) {
      throw StateError('Project $projectId not found.');
    }

    final existing = _store.projects[index];
    final updatedAttachments = existing.attachments
        .map(
          (attachment) => attachment.copyWith(
            isSharedWithContractors: sharedAttachmentIds.contains(attachment.id),
          ),
        )
        .toList(growable: false);

    final updated = existing.copyWith(
      attachments: updatedAttachments,
      rowVersion: existing.rowVersion + 1,
      lastUpdated: DateTime.now().toUtc(),
    );
    _store.projects[index] = updated;
    return updated;
  }

  @override
  Future<Project> updateProjectStatus(
    String projectId,
    ProjectStatus status, {
    String? awardedContractorId,
    String? awardedContractorName,
    Money? contractAmount,
  }) async {
    await _store.delay();
    final index = _store.projects.indexWhere((p) => p.id == projectId);
    if (index == -1) {
      throw StateError('Project $projectId not found.');
    }

    final existing = _store.projects[index];
    final updated = existing.copyWith(
      status: status,
      awardedContractorId: awardedContractorId ?? existing.awardedContractorId,
      awardedContractorName:
          awardedContractorName ?? existing.awardedContractorName,
      originalContract: contractAmount ?? existing.originalContract,
      approvedContract: contractAmount ?? existing.approvedContract,
      rowVersion: existing.rowVersion + 1,
      lastUpdated: DateTime.now().toUtc(),
    );
    _store.projects[index] = updated;
    return updated;
  }
}
