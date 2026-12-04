import 'package:flutter/foundation.dart';

import 'enums.dart';

@immutable
final class DigitalHandover {
  const DigitalHandover({
    required this.id,
    required this.projectId,
    required this.version,
    required this.status,
    required this.submissionDate,
    this.checklistItems = const [],
    this.completedChecklist = const [],
    this.warrantyDocuments = const [],
    this.manualDocuments = const [],
    this.asBuiltDocuments = const [],
    this.outstandingDefects = const [],
    this.acknowledgedAt,
    this.returnReason,
    this.returnedAt,
    this.ownerRating,
    this.ownerReviewComment,
    this.ownerReviewedAt,
    this.rowVersion = 1,
  });

  final String id;
  final String projectId;
  final String version;
  final HandoverStatus status;
  final DateTime submissionDate;
  final List<String> checklistItems;
  final List<String> completedChecklist;
  final List<String> warrantyDocuments;
  final List<String> manualDocuments;
  final List<String> asBuiltDocuments;
  final List<String> outstandingDefects;
  final DateTime? acknowledgedAt;
  final String? returnReason;
  final DateTime? returnedAt;
  final double? ownerRating;
  final String? ownerReviewComment;
  final DateTime? ownerReviewedAt;
  final int rowVersion;

  factory DigitalHandover.fromJson(Map<String, dynamic> json) {
    return DigitalHandover(
      id: json['id'] as String? ?? '',
      projectId: json['projectId'] as String? ?? '',
      version: json['version'] as String? ?? '',
      status: HandoverStatus.fromJson(json['status']),
      submissionDate: parseDateTimeOrEpoch(json['submissionDate']),
      checklistItems: parseStringList(json['checklistItems']),
      completedChecklist: parseStringList(json['completedChecklist']),
      warrantyDocuments: parseStringList(json['warrantyDocuments']),
      manualDocuments: parseStringList(json['manualDocuments']),
      asBuiltDocuments: parseStringList(json['asBuiltDocuments']),
      outstandingDefects: parseStringList(json['outstandingDefects']),
      acknowledgedAt: tryParseDateTime(json['acknowledgedAt']),
      returnReason: json['returnReason'] as String?,
      returnedAt: tryParseDateTime(json['returnedAt']),
      ownerRating: (json['ownerRating'] as num?)?.toDouble(),
      ownerReviewComment: json['ownerReviewComment'] as String?,
      ownerReviewedAt: tryParseDateTime(json['ownerReviewedAt']),
      rowVersion: (json['rowVersion'] as num?)?.toInt() ?? 1,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'projectId': projectId,
    'version': version,
    'status': status.name,
    'submissionDate': submissionDate.toUtc().toIso8601String(),
    'checklistItems': checklistItems,
    'completedChecklist': completedChecklist,
    'warrantyDocuments': warrantyDocuments,
    'manualDocuments': manualDocuments,
    'asBuiltDocuments': asBuiltDocuments,
    'outstandingDefects': outstandingDefects,
    if (acknowledgedAt != null)
      'acknowledgedAt': acknowledgedAt!.toUtc().toIso8601String(),
    if (returnReason != null) 'returnReason': returnReason,
    if (returnedAt != null) 'returnedAt': returnedAt!.toUtc().toIso8601String(),
    if (ownerRating != null) 'ownerRating': ownerRating,
    if (ownerReviewComment != null) 'ownerReviewComment': ownerReviewComment,
    if (ownerReviewedAt != null)
      'ownerReviewedAt': ownerReviewedAt!.toUtc().toIso8601String(),
    'rowVersion': rowVersion,
  };

  DigitalHandover copyWith({
    HandoverStatus? status,
    DateTime? acknowledgedAt,
    String? returnReason,
    DateTime? returnedAt,
    double? ownerRating,
    String? ownerReviewComment,
    DateTime? ownerReviewedAt,
    int? rowVersion,
  }) {
    return DigitalHandover(
      id: id,
      projectId: projectId,
      version: version,
      status: status ?? this.status,
      submissionDate: submissionDate,
      checklistItems: checklistItems,
      completedChecklist: completedChecklist,
      warrantyDocuments: warrantyDocuments,
      manualDocuments: manualDocuments,
      asBuiltDocuments: asBuiltDocuments,
      outstandingDefects: outstandingDefects,
      acknowledgedAt: acknowledgedAt ?? this.acknowledgedAt,
      returnReason: returnReason ?? this.returnReason,
      returnedAt: returnedAt ?? this.returnedAt,
      ownerRating: ownerRating ?? this.ownerRating,
      ownerReviewComment: ownerReviewComment ?? this.ownerReviewComment,
      ownerReviewedAt: ownerReviewedAt ?? this.ownerReviewedAt,
      rowVersion: rowVersion ?? this.rowVersion,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DigitalHandover &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          projectId == other.projectId &&
          version == other.version &&
          status == other.status &&
          submissionDate == other.submissionDate &&
          listEquals(checklistItems, other.checklistItems) &&
          listEquals(completedChecklist, other.completedChecklist) &&
          listEquals(warrantyDocuments, other.warrantyDocuments) &&
          listEquals(manualDocuments, other.manualDocuments) &&
          listEquals(asBuiltDocuments, other.asBuiltDocuments) &&
          listEquals(outstandingDefects, other.outstandingDefects) &&
          acknowledgedAt == other.acknowledgedAt &&
          returnReason == other.returnReason &&
          returnedAt == other.returnedAt &&
          ownerRating == other.ownerRating &&
          ownerReviewComment == other.ownerReviewComment &&
          ownerReviewedAt == other.ownerReviewedAt &&
          rowVersion == other.rowVersion;

  @override
  int get hashCode => Object.hash(
    id,
    projectId,
    version,
    status,
    submissionDate,
    Object.hashAll(checklistItems),
    Object.hashAll(completedChecklist),
    Object.hashAll(warrantyDocuments),
    Object.hashAll(manualDocuments),
    Object.hashAll(asBuiltDocuments),
    Object.hashAll(outstandingDefects),
    acknowledgedAt,
    returnReason,
    returnedAt,
    ownerRating,
    ownerReviewComment,
    ownerReviewedAt,
    rowVersion,
  );
}
