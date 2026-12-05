import 'package:flutter/foundation.dart';

import '../../core/money/money.dart';
import '../models/enums.dart';
import '../models/project.dart';

/// Input payload for Step 1 of Project Intake (`OWN-SCR-010`).
@immutable
final class ProjectBasicDraftInput {
  const ProjectBasicDraftInput({
    this.projectId,
    required this.title,
    required this.category,
    required this.district,
    required this.privateSiteAddress,
    required this.sizeDescription,
    required this.scopeSummary,
    this.attachments = const [],
  });

  final String? projectId;
  final String title;
  final String category;
  final String district;
  final String privateSiteAddress;
  final String sizeDescription;
  final String scopeSummary;
  final List<ProjectAttachment> attachments;

  Map<String, dynamic> toJson() => {
    if (projectId != null && projectId != 'new') 'projectId': projectId,
    'title': title,
    'category': category,
    'district': district,
    'privateSiteAddress': privateSiteAddress,
    'sizeDescription': sizeDescription,
    'scopeSummary': scopeSummary,
    'attachments': attachments.map((a) => a.toJson()).toList(),
  };
}

/// Input payload for Step 2 of Project Intake (`OWN-SCR-011`).
@immutable
final class ProjectFinanceDraftInput {
  const ProjectFinanceDraftInput({
    required this.projectId,
    required this.ownerBudget,
    required this.isBudgetDisclosed,
    required this.requestedStartDate,
    required this.requestedDurationMonths,
    this.targetCompletionDate,
  });

  final String projectId;
  final Money ownerBudget;
  final bool isBudgetDisclosed;
  final DateTime requestedStartDate;
  final int requestedDurationMonths;
  final DateTime? targetCompletionDate;

  Map<String, dynamic> toJson() => {
    'ownerBudgetMinorUnits': ownerBudget.toJson(),
    'isBudgetDisclosed': isBudgetDisclosed,
    'requestedStartDate': requestedStartDate.toUtc().toIso8601String(),
    'requestedDurationMonths': requestedDurationMonths,
    if (targetCompletionDate != null)
      'targetCompletionDate': targetCompletionDate!.toUtc().toIso8601String(),
  };
}

/// Single readiness verification check evaluated on `OWN-SCR-012`.
@immutable
final class ReadinessChecklistItem {
  const ReadinessChecklistItem({
    required this.id,
    required this.label,
    required this.detail,
    required this.isComplete,
    this.isRequired = true,
  });

  final String id;
  final String label;
  final String detail;
  final bool isComplete;
  final bool isRequired;
}

/// Complete project readiness evaluation returned by `ProjectRepository`.
@immutable
final class ProjectReadinessReport {
  const ProjectReadinessReport({
    required this.project,
    required this.items,
    required this.readinessPercent,
    required this.canProceedToTender,
  });

  final Project project;
  final List<ReadinessChecklistItem> items;
  final int readinessPercent;
  final bool canProceedToTender;
}

/// Contract for Owner project lifecycle operations (`OWN-SCR-005`, `009`..`012`).
abstract interface class ProjectRepository {
  Future<List<Project>> getOwnerProjects({
    ProjectStatus? statusFilter,
    String? query,
  });

  Future<Project?> getProjectById(String projectId);

  Future<Project> saveProjectBasicDraft(ProjectBasicDraftInput input);

  Future<Project> saveProjectFinanceDraft(ProjectFinanceDraftInput input);

  Future<ProjectReadinessReport> evaluateReadiness(String projectId);

  Future<Project> markTenderReady(String projectId);

  Future<void> deleteProject(String projectId);

  Future<List<ProjectStatusHistoryItem>> getProjectStatusHistory(
    String projectId,
  );

  Future<Project> updateSharedAttachments(
    String projectId,
    Set<String> sharedAttachmentIds,
  );

  Future<Project> updateProjectStatus(
    String projectId,
    ProjectStatus status, {
    String? awardedContractorId,
    String? awardedContractorName,
    Money? contractAmount,
  });
}
