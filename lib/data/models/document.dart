import 'package:flutter/foundation.dart';

import 'enums.dart';

@immutable
final class DocumentRevision {
  const DocumentRevision({
    required this.id,
    required this.revision,
    required this.fileName,
    required this.fileUrl,
    required this.uploadedByName,
    required this.uploadedAt,
    this.techReviewerName,
    this.techReviewDate,
    this.techReviewOutcome,
    this.isPublishedToOwner = false,
    this.isSuperseded = false,
    this.isWithdrawn = false,
    this.requiresAcknowledgement = false,
    this.isAcknowledgedByOwner = false,
    this.acknowledgedAt,
  });

  final String id;
  final String revision;
  final String fileName;
  final String fileUrl;
  final String uploadedByName;
  final DateTime uploadedAt;
  final String? techReviewerName;
  final DateTime? techReviewDate;
  final String? techReviewOutcome;
  final bool isPublishedToOwner;
  final bool isSuperseded;
  final bool isWithdrawn;
  final bool requiresAcknowledgement;
  final bool isAcknowledgedByOwner;
  final DateTime? acknowledgedAt;

  factory DocumentRevision.fromJson(Map<String, dynamic> json) {
    return DocumentRevision(
      id: json['id'] as String? ?? '',
      revision:
          json['revision'] as String? ??
          json['revisionLabel'] as String? ??
          '',
      fileName: json['fileName'] as String? ?? '',
      fileUrl: json['fileUrl'] as String? ?? '',
      uploadedByName:
          json['uploadedByName'] as String? ??
          json['uploadedByUserId'] as String? ??
          'Contractor PM',
      uploadedAt: parseDateTimeOrEpoch(
        json['uploadedAt'] ?? json['createdAt'],
      ),
      techReviewerName: json['techReviewerName'] as String?,
      techReviewDate: tryParseDateTime(json['techReviewDate']),
      techReviewOutcome:
          json['techReviewOutcome'] as String? ??
          json['changeSummary'] as String?,
      isPublishedToOwner: json['isPublishedToOwner'] as bool? ?? false,
      isSuperseded: json['isSuperseded'] as bool? ?? false,
      isWithdrawn: json['isWithdrawn'] as bool? ?? false,
      requiresAcknowledgement:
          json['requiresAcknowledgement'] as bool? ?? false,
      isAcknowledgedByOwner: json['isAcknowledgedByOwner'] as bool? ?? false,
      acknowledgedAt: tryParseDateTime(json['acknowledgedAt']),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'revision': revision,
    'fileName': fileName,
    'fileUrl': fileUrl,
    'uploadedByName': uploadedByName,
    'uploadedAt': uploadedAt.toUtc().toIso8601String(),
    if (techReviewerName != null) 'techReviewerName': techReviewerName,
    if (techReviewDate != null)
      'techReviewDate': techReviewDate!.toUtc().toIso8601String(),
    if (techReviewOutcome != null) 'techReviewOutcome': techReviewOutcome,
    'isPublishedToOwner': isPublishedToOwner,
    'isSuperseded': isSuperseded,
    'isWithdrawn': isWithdrawn,
    'requiresAcknowledgement': requiresAcknowledgement,
    'isAcknowledgedByOwner': isAcknowledgedByOwner,
    if (acknowledgedAt != null)
      'acknowledgedAt': acknowledgedAt!.toUtc().toIso8601String(),
  };

  DocumentRevision copyWith({
    bool? isAcknowledgedByOwner,
    DateTime? acknowledgedAt,
  }) {
    return DocumentRevision(
      id: id,
      revision: revision,
      fileName: fileName,
      fileUrl: fileUrl,
      uploadedByName: uploadedByName,
      uploadedAt: uploadedAt,
      techReviewerName: techReviewerName,
      techReviewDate: techReviewDate,
      techReviewOutcome: techReviewOutcome,
      isPublishedToOwner: isPublishedToOwner,
      isSuperseded: isSuperseded,
      isWithdrawn: isWithdrawn,
      requiresAcknowledgement: requiresAcknowledgement,
      isAcknowledgedByOwner:
          isAcknowledgedByOwner ?? this.isAcknowledgedByOwner,
      acknowledgedAt: acknowledgedAt ?? this.acknowledgedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DocumentRevision &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          revision == other.revision &&
          fileName == other.fileName &&
          fileUrl == other.fileUrl &&
          uploadedByName == other.uploadedByName &&
          uploadedAt == other.uploadedAt &&
          techReviewerName == other.techReviewerName &&
          techReviewDate == other.techReviewDate &&
          techReviewOutcome == other.techReviewOutcome &&
          isPublishedToOwner == other.isPublishedToOwner &&
          isSuperseded == other.isSuperseded &&
          isWithdrawn == other.isWithdrawn &&
          requiresAcknowledgement == other.requiresAcknowledgement &&
          isAcknowledgedByOwner == other.isAcknowledgedByOwner &&
          acknowledgedAt == other.acknowledgedAt;

  @override
  int get hashCode => Object.hash(
    id,
    revision,
    fileName,
    fileUrl,
    uploadedByName,
    uploadedAt,
    techReviewerName,
    techReviewDate,
    techReviewOutcome,
    isPublishedToOwner,
    isSuperseded,
    isWithdrawn,
    requiresAcknowledgement,
    isAcknowledgedByOwner,
    acknowledgedAt,
  );
}

@immutable
final class DocumentComment {
  const DocumentComment({
    required this.id,
    required this.authorRole,
    required this.authorName,
    required this.text,
    required this.revision,
    required this.timestamp,
  });

  final String id;
  final String authorRole;
  final String authorName;
  final String text;
  final String revision;
  final DateTime timestamp;

  factory DocumentComment.fromJson(Map<String, dynamic> json) {
    final role = json['authorRole']?.toString() ?? '';
    return DocumentComment(
      id: json['id'] as String? ?? '',
      authorRole: role,
      authorName:
          json['authorName'] as String? ??
          (role.isNotEmpty ? role : json['authorUserId'] as String? ?? ''),
      text:
          json['text'] as String? ?? json['commentText'] as String? ?? '',
      revision: json['revision'] as String? ?? '',
      timestamp: parseDateTimeOrEpoch(json['timestamp'] ?? json['createdAt']),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'authorRole': authorRole,
    'authorName': authorName,
    'text': text,
    'revision': revision,
    'timestamp': timestamp.toUtc().toIso8601String(),
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DocumentComment &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          authorRole == other.authorRole &&
          authorName == other.authorName &&
          text == other.text &&
          revision == other.revision &&
          timestamp == other.timestamp;

  @override
  int get hashCode =>
      Object.hash(id, authorRole, authorName, text, revision, timestamp);
}

@immutable
final class ProjectDocument {
  const ProjectDocument({
    required this.id,
    required this.projectId,
    required this.title,
    required this.category,
    this.revisions = const [],
    this.comments = const [],
  });

  final String id;
  final String projectId;
  final String title;
  final DocumentCategory category;
  final List<DocumentRevision> revisions;
  final List<DocumentComment> comments;

  factory ProjectDocument.fromJson(Map<String, dynamic> json) {
    final rawRevisions = json['revisions'] as List<dynamic>? ?? const [];
    final rawComments = json['comments'] as List<dynamic>? ?? const [];
    final requiresAck = json['requiresOwnerAcknowledgement'] as bool? ?? false;
    final ackAt = tryParseDateTime(json['acknowledgedByOwnerAt']);
    final currentRevision = json['currentRevision'] as String? ?? '';

    var revisions = rawRevisions
        .whereType<Map<String, dynamic>>()
        .map(DocumentRevision.fromJson)
        .map((rev) {
          final isCurrent =
              currentRevision.isNotEmpty
                  ? rev.revision == currentRevision
                  : !rev.isSuperseded;
          if (!isCurrent) return rev;
          return DocumentRevision(
            id: rev.id,
            revision: rev.revision,
            fileName: rev.fileName,
            fileUrl: rev.fileUrl,
            uploadedByName: rev.uploadedByName,
            uploadedAt: rev.uploadedAt,
            techReviewerName: rev.techReviewerName,
            techReviewDate: rev.techReviewDate,
            techReviewOutcome: rev.techReviewOutcome,
            isPublishedToOwner:
                rev.isPublishedToOwner ||
                (json['isPublishedToOwner'] as bool? ?? false),
            isSuperseded: rev.isSuperseded,
            isWithdrawn: rev.isWithdrawn,
            requiresAcknowledgement:
                rev.requiresAcknowledgement || requiresAck,
            isAcknowledgedByOwner:
                rev.isAcknowledgedByOwner || ackAt != null,
            acknowledgedAt: rev.acknowledgedAt ?? ackAt,
          );
        })
        .toList(growable: false);

    if (revisions.isEmpty &&
        (currentRevision.isNotEmpty || json['fileUrl'] != null)) {
      revisions = [
        DocumentRevision(
          id: '${json['id'] ?? 'doc'}_rev',
          revision: currentRevision.isNotEmpty ? currentRevision : 'Rev-01',
          fileName: json['title'] as String? ?? 'Document',
          fileUrl: json['fileUrl'] as String? ?? '',
          uploadedByName: 'Contractor PM',
          uploadedAt: parseDateTimeOrEpoch(
            json['publishedToOwnerAt'] ?? json['updatedAt'] ?? json['createdAt'],
          ),
          isPublishedToOwner: json['isPublishedToOwner'] as bool? ?? true,
          requiresAcknowledgement: requiresAck,
          isAcknowledgedByOwner: ackAt != null,
          acknowledgedAt: ackAt,
        ),
      ];
    }

    return ProjectDocument(
      id: json['id'] as String? ?? '',
      projectId: json['projectId'] as String? ?? '',
      title: json['title'] as String? ?? '',
      category: DocumentCategory.fromJson(json['category']),
      revisions: revisions,
      comments: rawComments
          .whereType<Map<String, dynamic>>()
          .map(DocumentComment.fromJson)
          .toList(growable: false),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'projectId': projectId,
    'title': title,
    'category': category.name,
    'revisions': revisions.map((r) => r.toJson()).toList(),
    'comments': comments.map((c) => c.toJson()).toList(),
  };

  ProjectDocument copyWith({
    List<DocumentRevision>? revisions,
    List<DocumentComment>? comments,
  }) {
    return ProjectDocument(
      id: id,
      projectId: projectId,
      title: title,
      category: category,
      revisions: revisions ?? this.revisions,
      comments: comments ?? this.comments,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProjectDocument &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          projectId == other.projectId &&
          title == other.title &&
          category == other.category &&
          listEquals(revisions, other.revisions) &&
          listEquals(comments, other.comments);

  @override
  int get hashCode => Object.hash(
    id,
    projectId,
    title,
    category,
    Object.hashAll(revisions),
    Object.hashAll(comments),
  );
}
