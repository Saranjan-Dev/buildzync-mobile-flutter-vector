import 'package:flutter/foundation.dart';

import '../../core/money/money.dart';
import 'enums.dart';

@immutable
final class VariationRequest {
  const VariationRequest({
    required this.id,
    required this.projectId,
    required this.originRole,
    required this.workItem,
    this.workPackageId,
    required this.description,
    required this.reason,
    required this.status,
    this.assessmentVersion = 1,
    this.assessedCostImpact,
    this.assessedTimeImpactDays,
    this.contractorNotes,
    this.ownerClarificationNotes,
    this.appliedToContract = false,
    this.createdAt,
    this.assessedAt,
    this.rowVersion = 1,
  });

  final String id;
  final String projectId;
  final String originRole; // "Owner" | "ContractorPM"
  final String workItem;
  final String? workPackageId;
  final String description;
  final String reason;
  final VariationStatus status;
  final int assessmentVersion;
  final Money? assessedCostImpact;
  final int? assessedTimeImpactDays;
  final String? contractorNotes;
  final String? ownerClarificationNotes;
  final bool appliedToContract;
  final DateTime? createdAt;
  final DateTime? assessedAt;
  final int rowVersion;

  factory VariationRequest.fromJson(Map<String, dynamic> json) {
    final rawOrigin =
        json['originRole'] as String? ??
        json['initiatorRole'] as String? ??
        'Owner';
    final originRole = rawOrigin == 'ProjectOwner' ? 'Owner' : rawOrigin;
    final costImpact = Money.tryFromJson(
      json['assessedCostImpactMinorUnits'] ?? json['costImpactMinorUnits'],
    );
    final timeImpact =
        (json['assessedTimeImpactDays'] as num?)?.toInt() ??
        (json['timeImpactDays'] as num?)?.toInt();

    var status = VariationStatus.fromJson(json['status']);
    if (normalizeEnumToken(json['status']?.toString() ?? '') ==
            'pendingreview' &&
        originRole == 'Owner' &&
        (costImpact == null || costImpact.isZero) &&
        (timeImpact == null || timeImpact == 0)) {
      status = VariationStatus.assessmentPending;
    }

    return VariationRequest(
      id: json['id'] as String? ?? '',
      projectId: json['projectId'] as String? ?? '',
      originRole: originRole,
      workItem:
          json['workItem'] as String? ?? json['title'] as String? ?? '',
      workPackageId:
          json['workPackageId'] as String? ?? json['requestCode'] as String?,
      description: json['description'] as String? ?? '',
      reason:
          json['reason'] as String? ??
          json['rejectionReason'] as String? ??
          '',
      status: status,
      assessmentVersion: (json['assessmentVersion'] as num?)?.toInt() ?? 1,
      assessedCostImpact: costImpact,
      assessedTimeImpactDays: timeImpact,
      contractorNotes:
          json['contractorNotes'] as String? ??
          json['breakdownJson'] as String?,
      ownerClarificationNotes:
          json['ownerClarificationNotes'] as String? ??
          json['rejectionReason'] as String?,
      appliedToContract: json['appliedToContract'] as bool? ?? false,
      createdAt: tryParseDateTime(json['createdAt']),
      assessedAt: tryParseDateTime(
        json['assessedAt'] ?? json['approvedAt'] ?? json['updatedAt'],
      ),
      rowVersion: (json['rowVersion'] as num?)?.toInt() ?? 1,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'projectId': projectId,
    'originRole': originRole,
    'workItem': workItem,
    if (workPackageId != null) 'workPackageId': workPackageId,
    'description': description,
    'reason': reason,
    'status': status.name,
    'assessmentVersion': assessmentVersion,
    if (assessedCostImpact != null)
      'assessedCostImpactMinorUnits': assessedCostImpact!.toJson(),
    if (assessedTimeImpactDays != null)
      'assessedTimeImpactDays': assessedTimeImpactDays,
    if (contractorNotes != null) 'contractorNotes': contractorNotes,
    if (ownerClarificationNotes != null)
      'ownerClarificationNotes': ownerClarificationNotes,
    'appliedToContract': appliedToContract,
    if (createdAt != null) 'createdAt': createdAt!.toUtc().toIso8601String(),
    if (assessedAt != null) 'assessedAt': assessedAt!.toUtc().toIso8601String(),
    'rowVersion': rowVersion,
  };

  VariationRequest copyWith({
    VariationStatus? status,
    int? assessmentVersion,
    Money? assessedCostImpact,
    int? assessedTimeImpactDays,
    String? contractorNotes,
    String? ownerClarificationNotes,
    bool? appliedToContract,
    DateTime? assessedAt,
    int? rowVersion,
  }) {
    return VariationRequest(
      id: id,
      projectId: projectId,
      originRole: originRole,
      workItem: workItem,
      workPackageId: workPackageId,
      description: description,
      reason: reason,
      status: status ?? this.status,
      assessmentVersion: assessmentVersion ?? this.assessmentVersion,
      assessedCostImpact: assessedCostImpact ?? this.assessedCostImpact,
      assessedTimeImpactDays:
          assessedTimeImpactDays ?? this.assessedTimeImpactDays,
      contractorNotes: contractorNotes ?? this.contractorNotes,
      ownerClarificationNotes:
          ownerClarificationNotes ?? this.ownerClarificationNotes,
      appliedToContract: appliedToContract ?? this.appliedToContract,
      createdAt: createdAt,
      assessedAt: assessedAt ?? this.assessedAt,
      rowVersion: rowVersion ?? this.rowVersion,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is VariationRequest &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          projectId == other.projectId &&
          originRole == other.originRole &&
          workItem == other.workItem &&
          workPackageId == other.workPackageId &&
          description == other.description &&
          reason == other.reason &&
          status == other.status &&
          assessmentVersion == other.assessmentVersion &&
          assessedCostImpact == other.assessedCostImpact &&
          assessedTimeImpactDays == other.assessedTimeImpactDays &&
          contractorNotes == other.contractorNotes &&
          ownerClarificationNotes == other.ownerClarificationNotes &&
          appliedToContract == other.appliedToContract &&
          createdAt == other.createdAt &&
          assessedAt == other.assessedAt &&
          rowVersion == other.rowVersion;

  @override
  int get hashCode => Object.hash(
    id,
    projectId,
    originRole,
    workItem,
    workPackageId,
    description,
    reason,
    status,
    assessmentVersion,
    assessedCostImpact,
    assessedTimeImpactDays,
    contractorNotes,
    ownerClarificationNotes,
    appliedToContract,
    createdAt,
    assessedAt,
    rowVersion,
  );
}
