import 'package:flutter/foundation.dart';

import '../../core/money/money.dart';
import 'enums.dart';

@immutable
final class ProjectAttachment {
  const ProjectAttachment({
    required this.id,
    required this.name,
    required this.type,
    required this.path,
    required this.sizeBytes,
    this.isSharedWithContractors = false,
  });

  final String id;
  final String name;
  final String type; // "image" or "document"
  final String path;
  final int sizeBytes;
  final bool isSharedWithContractors;

  factory ProjectAttachment.fromJson(Map<String, dynamic> json) {
    return ProjectAttachment(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      type: json['type'] as String? ?? 'document',
      path: json['path'] as String? ?? '',
      sizeBytes: (json['sizeBytes'] as num?)?.toInt() ?? 0,
      isSharedWithContractors:
          json['isSharedWithContractors'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'type': type,
    'path': path,
    'sizeBytes': sizeBytes,
    'isSharedWithContractors': isSharedWithContractors,
  };

  ProjectAttachment copyWith({bool? isSharedWithContractors}) {
    return ProjectAttachment(
      id: id,
      name: name,
      type: type,
      path: path,
      sizeBytes: sizeBytes,
      isSharedWithContractors:
          isSharedWithContractors ?? this.isSharedWithContractors,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProjectAttachment &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          type == other.type &&
          path == other.path &&
          sizeBytes == other.sizeBytes &&
          isSharedWithContractors == other.isSharedWithContractors;

  @override
  int get hashCode =>
      Object.hash(id, name, type, path, sizeBytes, isSharedWithContractors);
}

@immutable
final class Project {
  const Project({
    required this.id,
    required this.title,
    required this.category,
    required this.district,
    required this.privateSiteAddress,
    required this.sizeDescription,
    required this.scopeSummary,
    required this.ownerBudget,
    required this.isBudgetDisclosed,
    required this.requestedStartDate,
    this.requestedDurationMonths,
    this.targetCompletionDate,
    required this.status,
    this.projectImage,
    this.attachments = const [],
    this.reportedProgressPercent = 0,
    this.acceptedProgressPercent = 0,
    this.awardedContractorId,
    this.awardedContractorName,
    required this.originalContract,
    required this.approvedContract,
    this.scopeVersion = 1,
    this.rowVersion = 1,
    required this.lastUpdated,
  });

  final String id;
  final String title;
  final String category; // "Residential", "Renovation", "Commercial"
  final String district;
  final String privateSiteAddress;
  final String sizeDescription;
  final String scopeSummary;
  final Money ownerBudget;
  final bool isBudgetDisclosed;
  final DateTime requestedStartDate;
  final int? requestedDurationMonths;
  final DateTime? targetCompletionDate;
  final ProjectStatus status;
  final String? projectImage;
  final List<ProjectAttachment> attachments;
  final int reportedProgressPercent;
  final int acceptedProgressPercent;
  final String? awardedContractorId;
  final String? awardedContractorName;
  final Money originalContract;
  final Money approvedContract;
  final int scopeVersion;
  final int rowVersion;
  final DateTime lastUpdated;

  Money get baselineContract =>
      originalContract.isPositive ? originalContract : approvedContract;

  bool get isConfirmed =>
      status == ProjectStatus.awarded ||
      status == ProjectStatus.active ||
      status == ProjectStatus.onHold ||
      status == ProjectStatus.completed ||
      status == ProjectStatus.handedOver;

  factory Project.fromJson(Map<String, dynamic> json) {
    final rawAttachments = json['attachments'] as List<dynamic>? ?? const [];
    final rawCategory =
        json['category'] as String? ?? json['projectType'] as String? ?? '';
    final normalizedCategory =
        rawCategory == 'Villa' ? 'Eco Villa' : rawCategory;

    final ownerBudget =
        Money.tryFromJson(
          json['ownerBudgetMinorUnits'] ?? json['baselineBudgetMinorUnits'],
        ) ??
        Money.zero();
    final approvedContract =
        Money.tryFromJson(json['approvedContractMinorUnits']) ?? Money.zero();
    final originalContract =
        Money.tryFromJson(
          json['originalContractMinorUnits'] ??
              json['approvedContractMinorUnits'] ??
              json['baselineBudgetMinorUnits'],
        ) ??
        Money.zero();

    return Project(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      category: normalizedCategory,
      district: json['district'] as String? ?? '',
      privateSiteAddress:
          json['privateSiteAddress'] as String? ??
          json['location'] as String? ??
          '',
      sizeDescription: json['sizeDescription'] as String? ?? '',
      scopeSummary: json['scopeSummary'] as String? ?? '',
      ownerBudget: ownerBudget,
      isBudgetDisclosed: json['isBudgetDisclosed'] as bool? ?? false,
      requestedStartDate: parseDateTimeOrEpoch(
        json['requestedStartDate'] ?? json['startDate'] ?? json['createdAt'],
      ),
      requestedDurationMonths:
          (json['requestedDurationMonths'] as num?)?.toInt() ??
          (json['requestedHandoverMonths'] as num?)?.toInt(),
      targetCompletionDate: tryParseDateTime(
        json['targetCompletionDate'] ?? json['expectedCompletionDate'],
      ),
      status: ProjectStatus.fromJson(json['status']),
      projectImage: json['projectImage'] as String?,
      attachments: rawAttachments
          .whereType<Map<String, dynamic>>()
          .map(ProjectAttachment.fromJson)
          .toList(growable: false),
      reportedProgressPercent:
          (json['reportedProgressPercent'] as num?)?.toInt() ?? 0,
      acceptedProgressPercent:
          (json['acceptedProgressPercent'] as num?)?.toInt() ?? 0,
      awardedContractorId:
          json['awardedContractorId'] as String? ??
          json['awardedContractorOrgId'] as String?,
      awardedContractorName: json['awardedContractorName'] as String?,
      originalContract: originalContract,
      approvedContract: approvedContract,
      scopeVersion: (json['scopeVersion'] as num?)?.toInt() ?? 1,
      rowVersion: (json['rowVersion'] as num?)?.toInt() ?? 1,
      lastUpdated: parseDateTimeOrEpoch(
        json['lastUpdated'] ?? json['updatedAt'] ?? json['createdAt'],
      ),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'category': category,
    'district': district,
    'privateSiteAddress': privateSiteAddress,
    'sizeDescription': sizeDescription,
    'scopeSummary': scopeSummary,
    'ownerBudgetMinorUnits': ownerBudget.toJson(),
    'isBudgetDisclosed': isBudgetDisclosed,
    'requestedStartDate': requestedStartDate.toUtc().toIso8601String(),
    if (requestedDurationMonths != null)
      'requestedDurationMonths': requestedDurationMonths,
    if (targetCompletionDate != null)
      'targetCompletionDate': targetCompletionDate!.toUtc().toIso8601String(),
    'status': status.name,
    if (projectImage != null) 'projectImage': projectImage,
    'attachments': attachments.map((a) => a.toJson()).toList(),
    'reportedProgressPercent': reportedProgressPercent,
    'acceptedProgressPercent': acceptedProgressPercent,
    if (awardedContractorId != null) 'awardedContractorId': awardedContractorId,
    if (awardedContractorName != null)
      'awardedContractorName': awardedContractorName,
    'originalContractMinorUnits': originalContract.toJson(),
    'approvedContractMinorUnits': approvedContract.toJson(),
    'scopeVersion': scopeVersion,
    'rowVersion': rowVersion,
    'lastUpdated': lastUpdated.toUtc().toIso8601String(),
  };

  Project copyWith({
    String? title,
    String? category,
    String? district,
    String? privateSiteAddress,
    String? sizeDescription,
    String? scopeSummary,
    Money? ownerBudget,
    bool? isBudgetDisclosed,
    DateTime? requestedStartDate,
    int? requestedDurationMonths,
    DateTime? targetCompletionDate,
    ProjectStatus? status,
    String? projectImage,
    List<ProjectAttachment>? attachments,
    int? reportedProgressPercent,
    int? acceptedProgressPercent,
    String? awardedContractorId,
    String? awardedContractorName,
    Money? originalContract,
    Money? approvedContract,
    int? scopeVersion,
    int? rowVersion,
    DateTime? lastUpdated,
  }) {
    return Project(
      id: id,
      title: title ?? this.title,
      category: category ?? this.category,
      district: district ?? this.district,
      privateSiteAddress: privateSiteAddress ?? this.privateSiteAddress,
      sizeDescription: sizeDescription ?? this.sizeDescription,
      scopeSummary: scopeSummary ?? this.scopeSummary,
      ownerBudget: ownerBudget ?? this.ownerBudget,
      isBudgetDisclosed: isBudgetDisclosed ?? this.isBudgetDisclosed,
      requestedStartDate: requestedStartDate ?? this.requestedStartDate,
      requestedDurationMonths:
          requestedDurationMonths ?? this.requestedDurationMonths,
      targetCompletionDate: targetCompletionDate ?? this.targetCompletionDate,
      status: status ?? this.status,
      projectImage: projectImage ?? this.projectImage,
      attachments: attachments ?? this.attachments,
      reportedProgressPercent:
          reportedProgressPercent ?? this.reportedProgressPercent,
      acceptedProgressPercent:
          acceptedProgressPercent ?? this.acceptedProgressPercent,
      awardedContractorId: awardedContractorId ?? this.awardedContractorId,
      awardedContractorName:
          awardedContractorName ?? this.awardedContractorName,
      originalContract: originalContract ?? this.originalContract,
      approvedContract: approvedContract ?? this.approvedContract,
      scopeVersion: scopeVersion ?? this.scopeVersion,
      rowVersion: rowVersion ?? this.rowVersion,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Project &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          title == other.title &&
          category == other.category &&
          district == other.district &&
          privateSiteAddress == other.privateSiteAddress &&
          sizeDescription == other.sizeDescription &&
          scopeSummary == other.scopeSummary &&
          ownerBudget == other.ownerBudget &&
          isBudgetDisclosed == other.isBudgetDisclosed &&
          requestedStartDate == other.requestedStartDate &&
          requestedDurationMonths == other.requestedDurationMonths &&
          targetCompletionDate == other.targetCompletionDate &&
          status == other.status &&
          projectImage == other.projectImage &&
          listEquals(attachments, other.attachments) &&
          reportedProgressPercent == other.reportedProgressPercent &&
          acceptedProgressPercent == other.acceptedProgressPercent &&
          awardedContractorId == other.awardedContractorId &&
          awardedContractorName == other.awardedContractorName &&
          originalContract == other.originalContract &&
          approvedContract == other.approvedContract &&
          scopeVersion == other.scopeVersion &&
          rowVersion == other.rowVersion &&
          lastUpdated == other.lastUpdated;

  @override
  int get hashCode => Object.hashAll([
    id,
    title,
    category,
    district,
    privateSiteAddress,
    sizeDescription,
    scopeSummary,
    ownerBudget,
    isBudgetDisclosed,
    requestedStartDate,
    requestedDurationMonths,
    targetCompletionDate,
    status,
    projectImage,
    Object.hashAll(attachments),
    reportedProgressPercent,
    acceptedProgressPercent,
    awardedContractorId,
    awardedContractorName,
    originalContract,
    approvedContract,
    scopeVersion,
    rowVersion,
    lastUpdated,
  ]);
}

@immutable
final class ProjectStatusHistoryItem {
  const ProjectStatusHistoryItem({
    required this.id,
    required this.projectId,
    this.fromStatus,
    required this.toStatus,
    required this.changedByUserId,
    required this.changedByRole,
    this.note,
    required this.occurredAt,
  });

  final String id;
  final String projectId;
  final ProjectStatus? fromStatus;
  final ProjectStatus toStatus;
  final String changedByUserId;
  final String changedByRole;
  final String? note;
  final DateTime occurredAt;

  factory ProjectStatusHistoryItem.fromJson(Map<String, dynamic> json) {
    return ProjectStatusHistoryItem(
      id: json['id'] as String? ?? '',
      projectId: json['projectId'] as String? ?? '',
      fromStatus: json['fromStatus'] != null
          ? ProjectStatus.fromJson(json['fromStatus'])
          : null,
      toStatus: ProjectStatus.fromJson(json['toStatus']),
      changedByUserId: json['changedByUserId'] as String? ?? '',
      changedByRole: json['changedByRole'] as String? ?? '',
      note: json['note'] as String?,
      occurredAt: parseDateTimeOrEpoch(json['occurredAt']),
    );
  }
}
