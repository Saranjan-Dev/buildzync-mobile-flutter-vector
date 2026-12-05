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
    final rawVersion = json['version'] ?? json['versionNo'];
    final versionStr = switch (rawVersion) {
      int v => 'v$v',
      num v => 'v${v.toInt()}',
      String s => s,
      _ => 'v1',
    };

    final rawChecklist = json['checklistItems'];
    final checklistTitles = <String>[];
    final completedChecklist = parseStringList(json['completedChecklist']).toList();
    final outstandingDefects = parseStringList(json['outstandingDefects']).toList();

    if (rawChecklist is List) {
      for (final item in rawChecklist) {
        if (item is String) {
          checklistTitles.add(item);
        } else if (item is Map<String, dynamic>) {
          final title = item['title'] as String? ?? '';
          if (title.isEmpty) continue;
          checklistTitles.add(title);
          final resolved = item['isResolved'] as bool? ?? false;
          final ownerVerified = item['ownerVerified'] as bool? ?? false;
          if (resolved || ownerVerified) {
            if (!completedChecklist.contains(title)) {
              completedChecklist.add(title);
            }
          } else if (!outstandingDefects.contains(title)) {
            outstandingDefects.add(title);
          }
        }
      }
    }

    final warrantyDocs = parseStringList(json['warrantyDocuments']).toList();
    final warrantyPackUrl = json['warrantyPackUrl'] as String?;
    if (warrantyPackUrl != null &&
        warrantyPackUrl.isNotEmpty &&
        !warrantyDocs.contains(warrantyPackUrl)) {
      warrantyDocs.add(warrantyPackUrl);
    }

    final manualDocs = parseStringList(json['manualDocuments']).toList();
    final completionCertUrl = json['completionCertificateUrl'] as String?;
    if (completionCertUrl != null &&
        completionCertUrl.isNotEmpty &&
        !manualDocs.contains(completionCertUrl)) {
      manualDocs.add(completionCertUrl);
    }

    return DigitalHandover(
      id: json['id'] as String? ?? '',
      projectId: json['projectId'] as String? ?? '',
      version: versionStr,
      status: HandoverStatus.fromJson(json['status']),
      submissionDate: parseDateTimeOrEpoch(
        json['submissionDate'] ?? json['publishedAt'] ?? json['createdAt'],
      ),
      checklistItems: List<String>.unmodifiable(checklistTitles),
      completedChecklist: List<String>.unmodifiable(completedChecklist),
      warrantyDocuments: List<String>.unmodifiable(warrantyDocs),
      manualDocuments: List<String>.unmodifiable(manualDocs),
      asBuiltDocuments: parseStringList(json['asBuiltDocuments']),
      outstandingDefects: List<String>.unmodifiable(outstandingDefects),
      acknowledgedAt: tryParseDateTime(json['acknowledgedAt']),
      returnReason: json['returnReason'] as String?,
      returnedAt: tryParseDateTime(json['returnedAt']),
      ownerRating: (json['ownerRating'] as num?)?.toDouble(),
      ownerReviewComment:
          json['ownerReviewComment'] as String? ??
          json['ownerResponseNotes'] as String?,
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
