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
      version: (json['version'] as num?)?.toInt() ?? 1,
      note: json['note'] as String? ?? '',
      documentUrl: json['documentUrl'] as String?,
      issuedAt: parseDateTimeOrEpoch(json['issuedAt']),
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
      projectId: json['projectId'] as String? ?? '',
      contractorId: json['contractorId'] as String? ?? '',
      contractorName: json['contractorName'] as String? ?? '',
      contractorLocation: json['contractorLocation'] as String? ?? '',
      scopeVersion: (json['scopeVersion'] as num?)?.toInt() ?? 1,
      sentAt: parseDateTimeOrEpoch(json['sentAt']),
      expiresAt: parseDateTimeOrEpoch(json['expiresAt']),
      status: InvitationStatus.fromJson(json['status']),
      isDirectRequest: json['isDirectRequest'] as bool? ?? false,
      declineReason: json['declineReason'] as String?,
      cancellationReason: json['cancellationReason'] as String?,
      addenda: rawAddenda
          .whereType<Map<String, dynamic>>()
          .map(TenderAddendum.fromJson)
          .toList(growable: false),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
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
    InvitationStatus? status,
    String? declineReason,
    String? cancellationReason,
    List<TenderAddendum>? addenda,
  }) {
    return TenderInvitation(
      id: id,
      projectId: projectId,
      contractorId: contractorId,
      contractorName: contractorName,
      contractorLocation: contractorLocation,
      scopeVersion: scopeVersion,
      sentAt: sentAt,
      expiresAt: expiresAt,
      status: status ?? this.status,
      isDirectRequest: isDirectRequest,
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
