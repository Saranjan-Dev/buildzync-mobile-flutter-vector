import 'package:flutter/foundation.dart';

import '../../core/money/money.dart';
import 'enums.dart';

@immutable
final class MilestoneSnapshot {
  const MilestoneSnapshot({
    required this.id,
    required this.version,
    required this.percentComplete,
    required this.notes,
    this.delayReason,
    this.photoUrls = const [],
    required this.publishedBy,
    required this.publishedAt,
  });

  final String id;
  final int version;
  final int percentComplete;
  final String notes;
  final String? delayReason;
  final List<String> photoUrls;
  final String publishedBy;
  final DateTime publishedAt;

  factory MilestoneSnapshot.fromJson(Map<String, dynamic> json) {
    return MilestoneSnapshot(
      id: json['id'] as String? ?? '',
      version: (json['version'] as num?)?.toInt() ?? 1,
      percentComplete: (json['percentComplete'] as num?)?.toInt() ?? 0,
      notes: json['notes'] as String? ?? '',
      delayReason: json['delayReason'] as String?,
      photoUrls: parseStringList(json['photoUrls']),
      publishedBy: json['publishedBy'] as String? ?? '',
      publishedAt: parseDateTimeOrEpoch(json['publishedAt']),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'version': version,
    'percentComplete': percentComplete,
    'notes': notes,
    if (delayReason != null) 'delayReason': delayReason,
    'photoUrls': photoUrls,
    'publishedBy': publishedBy,
    'publishedAt': publishedAt.toUtc().toIso8601String(),
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MilestoneSnapshot &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          version == other.version &&
          percentComplete == other.percentComplete &&
          notes == other.notes &&
          delayReason == other.delayReason &&
          listEquals(photoUrls, other.photoUrls) &&
          publishedBy == other.publishedBy &&
          publishedAt == other.publishedAt;

  @override
  int get hashCode => Object.hash(
    id,
    version,
    percentComplete,
    notes,
    delayReason,
    Object.hashAll(photoUrls),
    publishedBy,
    publishedAt,
  );
}

@immutable
final class MilestoneTask {
  const MilestoneTask({
    required this.id,
    required this.milestoneId,
    required this.projectId,
    required this.title,
    required this.assigneeName,
    required this.status,
    this.progressPercent = 0,
    required this.dueDate,
    this.completedAt,
    this.instructionNote,
    this.completionNote,
    this.verificationPhotos = const [],
    this.publishedToOwner = false,
    this.ownerAccepted = false,
    this.ownerAcceptedAt,
    this.ownerIssueNote,
    this.ownerIssueStatus,
    this.parentTaskId,
    this.clarificationThread = const [],
    this.rowVersion = 1,
  });

  final String id;
  final String milestoneId;
  final String projectId;
  final String title;
  final String assigneeName;
  final WorkTaskStatus status;
  final int progressPercent;
  final DateTime dueDate;
  final DateTime? completedAt;
  final String? instructionNote;
  final String? completionNote;
  final List<String> verificationPhotos;
  final bool publishedToOwner;
  final bool ownerAccepted;
  final DateTime? ownerAcceptedAt;

  /// Task-linked defect note (replaces removed standalone Snag List).
  final String? ownerIssueNote;

  /// 'Open', 'RectificationAssigned', 'Resolved'
  final String? ownerIssueStatus;
  final String? parentTaskId;
  final List<String> clarificationThread;
  final int rowVersion;

  factory MilestoneTask.fromJson(Map<String, dynamic> json) {
    final rawStatus = json['status']?.toString() ?? '';
    final normalizedStatus = normalizeEnumToken(rawStatus);
    final derivedIssueStatus = switch (normalizedStatus) {
      'defectflagged' => 'Open',
      'rectifying' => 'RectificationAssigned',
      _ => null,
    };
    return MilestoneTask(
      id: json['id'] as String? ?? '',
      milestoneId: json['milestoneId'] as String? ?? '',
      projectId: json['projectId'] as String? ?? '',
      title: json['title'] as String? ?? '',
      assigneeName:
          json['assigneeName'] as String? ??
          json['assignedToUserId'] as String? ??
          'Site Team',
      status: WorkTaskStatus.fromJson(json['status']),
      progressPercent:
          (json['progressPercent'] as num?)?.toInt() ??
          (json['progressPercentage'] as num?)?.toInt() ??
          0,
      dueDate: parseDateTimeOrEpoch(
        json['dueDate'] ?? json['plannedEndDate'] ?? json['updatedAt'],
      ),
      completedAt: tryParseDateTime(json['completedAt']),
      instructionNote:
          json['instructionNote'] as String? ?? json['description'] as String?,
      completionNote:
          json['completionNote'] as String? ??
          json['rectificationNotes'] as String?,
      verificationPhotos: parseStringList(
        json['verificationPhotos'] ?? json['evidencePhotos'],
      ),
      publishedToOwner:
          json['publishedToOwner'] as bool? ??
          json['isPublishedToOwner'] as bool? ??
          false,
      ownerAccepted: json['ownerAccepted'] as bool? ?? false,
      ownerAcceptedAt: tryParseDateTime(json['ownerAcceptedAt']),
      ownerIssueNote:
          json['ownerIssueNote'] as String? ?? json['defectNote'] as String?,
      ownerIssueStatus:
          json['ownerIssueStatus'] as String? ?? derivedIssueStatus,
      parentTaskId: json['parentTaskId'] as String?,
      clarificationThread: parseStringList(json['clarificationThread']),
      rowVersion: (json['rowVersion'] as num?)?.toInt() ?? 1,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'milestoneId': milestoneId,
    'projectId': projectId,
    'title': title,
    'assigneeName': assigneeName,
    'status': status.name,
    'progressPercent': progressPercent,
    'dueDate': dueDate.toUtc().toIso8601String(),
    if (completedAt != null)
      'completedAt': completedAt!.toUtc().toIso8601String(),
    if (instructionNote != null) 'instructionNote': instructionNote,
    if (completionNote != null) 'completionNote': completionNote,
    'verificationPhotos': verificationPhotos,
    'publishedToOwner': publishedToOwner,
    'ownerAccepted': ownerAccepted,
    if (ownerAcceptedAt != null)
      'ownerAcceptedAt': ownerAcceptedAt!.toUtc().toIso8601String(),
    if (ownerIssueNote != null) 'ownerIssueNote': ownerIssueNote,
    if (ownerIssueStatus != null) 'ownerIssueStatus': ownerIssueStatus,
    if (parentTaskId != null) 'parentTaskId': parentTaskId,
    'clarificationThread': clarificationThread,
    'rowVersion': rowVersion,
  };

  MilestoneTask copyWith({
    WorkTaskStatus? status,
    int? progressPercent,
    DateTime? completedAt,
    String? completionNote,
    List<String>? verificationPhotos,
    bool? publishedToOwner,
    bool? ownerAccepted,
    DateTime? ownerAcceptedAt,
    String? ownerIssueNote,
    String? ownerIssueStatus,
    List<String>? clarificationThread,
    int? rowVersion,
  }) {
    return MilestoneTask(
      id: id,
      milestoneId: milestoneId,
      projectId: projectId,
      title: title,
      assigneeName: assigneeName,
      status: status ?? this.status,
      progressPercent: progressPercent ?? this.progressPercent,
      dueDate: dueDate,
      completedAt: completedAt ?? this.completedAt,
      instructionNote: instructionNote,
      completionNote: completionNote ?? this.completionNote,
      verificationPhotos: verificationPhotos ?? this.verificationPhotos,
      publishedToOwner: publishedToOwner ?? this.publishedToOwner,
      ownerAccepted: ownerAccepted ?? this.ownerAccepted,
      ownerAcceptedAt: ownerAcceptedAt ?? this.ownerAcceptedAt,
      ownerIssueNote: ownerIssueNote ?? this.ownerIssueNote,
      ownerIssueStatus: ownerIssueStatus ?? this.ownerIssueStatus,
      parentTaskId: parentTaskId,
      clarificationThread: clarificationThread ?? this.clarificationThread,
      rowVersion: rowVersion ?? this.rowVersion,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MilestoneTask &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          milestoneId == other.milestoneId &&
          projectId == other.projectId &&
          title == other.title &&
          assigneeName == other.assigneeName &&
          status == other.status &&
          progressPercent == other.progressPercent &&
          dueDate == other.dueDate &&
          completedAt == other.completedAt &&
          instructionNote == other.instructionNote &&
          completionNote == other.completionNote &&
          listEquals(verificationPhotos, other.verificationPhotos) &&
          publishedToOwner == other.publishedToOwner &&
          ownerAccepted == other.ownerAccepted &&
          ownerAcceptedAt == other.ownerAcceptedAt &&
          ownerIssueNote == other.ownerIssueNote &&
          ownerIssueStatus == other.ownerIssueStatus &&
          parentTaskId == other.parentTaskId &&
          listEquals(clarificationThread, other.clarificationThread) &&
          rowVersion == other.rowVersion;

  @override
  int get hashCode => Object.hashAll([
    id,
    milestoneId,
    projectId,
    title,
    assigneeName,
    status,
    progressPercent,
    dueDate,
    completedAt,
    instructionNote,
    completionNote,
    Object.hashAll(verificationPhotos),
    publishedToOwner,
    ownerAccepted,
    ownerAcceptedAt,
    ownerIssueNote,
    ownerIssueStatus,
    parentTaskId,
    Object.hashAll(clarificationThread),
    rowVersion,
  ]);
}

@immutable
final class Milestone {
  const Milestone({
    required this.id,
    required this.projectId,
    this.workPackageId,
    required this.title,
    this.description = '',
    required this.targetDate,
    required this.weightPercentage,
    required this.plannedValue,
    required this.status,
    this.reportedPercentComplete = 0,
    this.acceptedPercentComplete = 0,
    this.progressNotes = '',
    this.snapshots = const [],
    this.rowVersion = 1,
  });

  final String id;
  final String projectId;
  final String? workPackageId;
  final String title;
  final String description;
  final DateTime targetDate;
  final double weightPercentage;
  final Money plannedValue;
  final MilestoneStatus status;
  final int reportedPercentComplete;
  final int acceptedPercentComplete;
  final String progressNotes;
  final List<MilestoneSnapshot> snapshots;
  final int rowVersion;

  factory Milestone.fromJson(Map<String, dynamic> json) {
    final rawSnapshots = json['snapshots'] as List<dynamic>? ?? const [];
    final status = MilestoneStatus.fromJson(json['status']);
    final reportedPct =
        (json['reportedPercentComplete'] as num?)?.toInt() ??
        (json['progressPercentage'] as num?)?.toInt() ??
        0;
    final acceptedPct =
        (json['acceptedPercentComplete'] as num?)?.toInt() ??
        (status == MilestoneStatus.accepted ? 100 : 0);
    return Milestone(
      id: json['id'] as String? ?? '',
      projectId: json['projectId'] as String? ?? '',
      workPackageId:
          json['workPackageId'] as String? ??
          (json['sequenceOrder'] != null
              ? 'Stage ${json['sequenceOrder']}'
              : null),
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      targetDate: parseDateTimeOrEpoch(
        json['targetDate'] ?? json['revisedTargetDate'],
      ),
      weightPercentage: (json['weightPercentage'] as num?)?.toDouble() ?? 0.0,
      plannedValue:
          Money.tryFromJson(
            json['plannedValueMinorUnits'] ?? json['plannedAmountMinorUnits'],
          ) ??
          Money.zero(),
      status: status,
      reportedPercentComplete: reportedPct,
      acceptedPercentComplete: acceptedPct,
      progressNotes:
          json['progressNotes'] as String? ??
          json['rejectionReason'] as String? ??
          '',
      snapshots: rawSnapshots
          .whereType<Map<String, dynamic>>()
          .map(MilestoneSnapshot.fromJson)
          .toList(growable: false),
      rowVersion: (json['rowVersion'] as num?)?.toInt() ?? 1,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'projectId': projectId,
    if (workPackageId != null) 'workPackageId': workPackageId,
    'title': title,
    'description': description,
    'targetDate': targetDate.toUtc().toIso8601String(),
    'weightPercentage': weightPercentage,
    'plannedValueMinorUnits': plannedValue.toJson(),
    'status': status.name,
    'reportedPercentComplete': reportedPercentComplete,
    'acceptedPercentComplete': acceptedPercentComplete,
    'progressNotes': progressNotes,
    'snapshots': snapshots.map((s) => s.toJson()).toList(),
    'rowVersion': rowVersion,
  };

  Milestone copyWith({
    MilestoneStatus? status,
    int? reportedPercentComplete,
    int? acceptedPercentComplete,
    String? progressNotes,
    List<MilestoneSnapshot>? snapshots,
    int? rowVersion,
  }) {
    return Milestone(
      id: id,
      projectId: projectId,
      workPackageId: workPackageId,
      title: title,
      description: description,
      targetDate: targetDate,
      weightPercentage: weightPercentage,
      plannedValue: plannedValue,
      status: status ?? this.status,
      reportedPercentComplete:
          reportedPercentComplete ?? this.reportedPercentComplete,
      acceptedPercentComplete:
          acceptedPercentComplete ?? this.acceptedPercentComplete,
      progressNotes: progressNotes ?? this.progressNotes,
      snapshots: snapshots ?? this.snapshots,
      rowVersion: rowVersion ?? this.rowVersion,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Milestone &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          projectId == other.projectId &&
          workPackageId == other.workPackageId &&
          title == other.title &&
          description == other.description &&
          targetDate == other.targetDate &&
          weightPercentage == other.weightPercentage &&
          plannedValue == other.plannedValue &&
          status == other.status &&
          reportedPercentComplete == other.reportedPercentComplete &&
          acceptedPercentComplete == other.acceptedPercentComplete &&
          progressNotes == other.progressNotes &&
          listEquals(snapshots, other.snapshots) &&
          rowVersion == other.rowVersion;

  @override
  int get hashCode => Object.hash(
    id,
    projectId,
    workPackageId,
    title,
    description,
    targetDate,
    weightPercentage,
    plannedValue,
    status,
    reportedPercentComplete,
    acceptedPercentComplete,
    progressNotes,
    Object.hashAll(snapshots),
    rowVersion,
  );
}

@immutable
final class DailySiteReport {
  const DailySiteReport({
    required this.id,
    required this.projectId,
    required this.reportDate,
    required this.weatherSummary,
    required this.workSummary,
    this.crewCount = 0,
    this.materialUsageNotes,
    this.delayNotes,
    this.safetyNotes,
    this.evidencePhotos = const [],
    this.status = 'PublishedToOwner',
    this.pmReviewNotes,
    this.publishedAt,
  });

  final String id;
  final String projectId;
  final DateTime reportDate;
  final String weatherSummary;
  final String workSummary;
  final int crewCount;
  final String? materialUsageNotes;
  final String? delayNotes;
  final String? safetyNotes;
  final List<String> evidencePhotos;
  final String status;
  final String? pmReviewNotes;
  final DateTime? publishedAt;

  factory DailySiteReport.fromJson(Map<String, dynamic> json) {
    return DailySiteReport(
      id: json['id'] as String? ?? '',
      projectId: json['projectId'] as String? ?? '',
      reportDate: parseDateTimeOrEpoch(json['reportDate'] ?? json['createdAt']),
      weatherSummary: json['weatherSummary'] as String? ?? '',
      workSummary: json['workSummary'] as String? ?? '',
      crewCount: (json['crewCount'] as num?)?.toInt() ?? 0,
      materialUsageNotes: json['materialUsageNotes'] as String?,
      delayNotes: json['delayNotes'] as String?,
      safetyNotes: json['safetyNotes'] as String?,
      evidencePhotos: parseStringList(json['evidencePhotos']),
      status: json['status']?.toString() ?? 'PublishedToOwner',
      pmReviewNotes: json['pmReviewNotes'] as String?,
      publishedAt: tryParseDateTime(json['publishedAt']),
    );
  }
}
