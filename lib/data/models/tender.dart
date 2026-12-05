import 'package:flutter/foundation.dart';

import 'enums.dart';

@immutable
final class TenderAddendum {
  const TenderAddendum({
    required this.id,
    required this.version,
    required this.note,
    this.documentUrl,
    required this.issuedAt,
  });

  final String id;
  final int version;
  final String note;
  final String? documentUrl;
  final DateTime issuedAt;

  factory TenderAddendum.fromJson(Map<String, dynamic> json) {
    return TenderAddendum(
      id: json['id'] as String? ?? '',
      version:
          (json['version'] as num?)?.toInt() ??
          (json['versionNo'] as num?)?.toInt() ??
          1,
      note: json['note'] as String? ?? json['noteText'] as String? ?? '',
      documentUrl:
          json['documentUrl'] as String? ?? json['attachmentUrl'] as String?,
      issuedAt: parseDateTimeOrEpoch(json['issuedAt'] ?? json['createdAt']),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'version': version,
    'note': note,
    if (documentUrl != null) 'documentUrl': documentUrl,
    'issuedAt': issuedAt.toUtc().toIso8601String(),
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TenderAddendum &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          version == other.version &&
          note == other.note &&
          documentUrl == other.documentUrl &&
          issuedAt == other.issuedAt;

  @override
  int get hashCode => Object.hash(id, version, note, documentUrl, issuedAt);
}

@immutable
final class TenderInvitation {
  const TenderInvitation({
    required this.id,
    this.tenderRoundId = '',
    required this.projectId,
    required this.contractorId,
    required this.contractorName,
    required this.contractorLocation,
    required this.scopeVersion,
    required this.sentAt,
    required this.expiresAt,
    required this.status,
    this.isDirectRequest = false,
    this.declineReason,
    this.cancellationReason,
    this.addenda = const [],
  });

  final String id;
  final String tenderRoundId;
  final String projectId;
  final String contractorId;
  final String contractorName;
  final String contractorLocation;
  final int scopeVersion;
  final DateTime sentAt;
  final DateTime expiresAt;
  final InvitationStatus status;
  final bool isDirectRequest;
  final String? declineReason;
  final String? cancellationReason;
  final List<TenderAddendum> addenda;

  factory TenderInvitation.fromJson(Map<String, dynamic> json) {
    final rawAddenda = json['addenda'] as List<dynamic>? ?? const [];
    return TenderInvitation(
      id: json['id'] as String? ?? '',
      tenderRoundId: json['tenderRoundId'] as String? ?? '',
      projectId: json['projectId'] as String? ?? '',
      contractorId:
          json['contractorId'] as String? ?? json['orgId'] as String? ?? '',
      contractorName:
          json['contractorName'] as String? ??
          json['contractorTradingName'] as String? ??
          '',
      contractorLocation:
          json['contractorLocation'] as String? ??
          json['contractorCidaGrade'] as String? ??
          '',
      scopeVersion: (json['scopeVersion'] as num?)?.toInt() ?? 1,
      sentAt: parseDateTimeOrEpoch(json['sentAt'] ?? json['createdAt']),
      expiresAt: parseDateTimeOrEpoch(
        json['expiresAt'] ?? json['submissionDeadline'],
      ),
      status: InvitationStatus.fromJson(json['status']),
      isDirectRequest: json['isDirectRequest'] as bool? ?? false,
      declineReason:
          json['declineReason'] as String? ??
          json['declinedReason'] as String? ??
          json['declineReasonCode'] as String?,
      cancellationReason:
          json['cancellationReason'] as String? ??
          json['withdrawalReason'] as String?,
      addenda: rawAddenda
          .whereType<Map<String, dynamic>>()
          .map(TenderAddendum.fromJson)
          .toList(growable: false),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    if (tenderRoundId.isNotEmpty) 'tenderRoundId': tenderRoundId,
    'projectId': projectId,
    'contractorId': contractorId,
    'contractorName': contractorName,
    'contractorLocation': contractorLocation,
    'scopeVersion': scopeVersion,
    'sentAt': sentAt.toUtc().toIso8601String(),
    'expiresAt': expiresAt.toUtc().toIso8601String(),
    'status': status.name,
    'isDirectRequest': isDirectRequest,
    if (declineReason != null) 'declineReason': declineReason,
    if (cancellationReason != null) 'cancellationReason': cancellationReason,
    'addenda': addenda.map((a) => a.toJson()).toList(),
  };

  TenderInvitation copyWith({
    String? tenderRoundId,
    String? projectId,
    int? scopeVersion,
    bool? isDirectRequest,
    InvitationStatus? status,
    String? declineReason,
    String? cancellationReason,
    List<TenderAddendum>? addenda,
  }) {
    return TenderInvitation(
      id: id,
      tenderRoundId: tenderRoundId ?? this.tenderRoundId,
      projectId: projectId ?? this.projectId,
      contractorId: contractorId,
      contractorName: contractorName,
      contractorLocation: contractorLocation,
      scopeVersion: scopeVersion ?? this.scopeVersion,
      sentAt: sentAt,
      expiresAt: expiresAt,
      status: status ?? this.status,
      isDirectRequest: isDirectRequest ?? this.isDirectRequest,
      declineReason: declineReason ?? this.declineReason,
      cancellationReason: cancellationReason ?? this.cancellationReason,
      addenda: addenda ?? this.addenda,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TenderInvitation &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          projectId == other.projectId &&
          contractorId == other.contractorId &&
          contractorName == other.contractorName &&
          contractorLocation == other.contractorLocation &&
          scopeVersion == other.scopeVersion &&
          sentAt == other.sentAt &&
          expiresAt == other.expiresAt &&
          status == other.status &&
          isDirectRequest == other.isDirectRequest &&
          declineReason == other.declineReason &&
          cancellationReason == other.cancellationReason &&
          listEquals(addenda, other.addenda);

  @override
  int get hashCode => Object.hash(
    id,
    projectId,
    contractorId,
    contractorName,
    contractorLocation,
    scopeVersion,
    sentAt,
    expiresAt,
    status,
    isDirectRequest,
    declineReason,
    cancellationReason,
    Object.hashAll(addenda),
  );
}
