import 'package:flutter/foundation.dart';

import '../../core/money/money.dart';
import 'enums.dart';

@immutable
final class Agreement {
  const Agreement({
    required this.id,
    required this.projectId,
    required this.quotationId,
    required this.quoteVersion,
    required this.contractorId,
    required this.contractorName,
    required this.version,
    required this.agreedTotal,
    required this.agreementDocumentName,
    this.ownerConfirmed = false,
    this.ownerConfirmedAt,
    this.contractorConfirmed = false,
    this.contractorConfirmedAt,
    this.isActivated = false,
    this.declineReason,
    this.rowVersion = 1,
  });

  final String id;
  final String projectId;
  final String quotationId;
  final int quoteVersion;
  final String contractorId;
  final String contractorName;
  final int version;
  final Money agreedTotal;
  final String agreementDocumentName;
  final bool ownerConfirmed;
  final DateTime? ownerConfirmedAt;
  final bool contractorConfirmed;
  final DateTime? contractorConfirmedAt;
  final bool isActivated;
  final String? declineReason;
  final int rowVersion;

  bool get isBothPartiesConfirmed => ownerConfirmed && contractorConfirmed;

  factory Agreement.fromJson(Map<String, dynamic> json) {
    return Agreement(
      id: json['id'] as String? ?? '',
      projectId: json['projectId'] as String? ?? '',
      quotationId: json['quotationId'] as String? ?? '',
      quoteVersion: (json['quoteVersion'] as num?)?.toInt() ?? 1,
      contractorId: json['contractorId'] as String? ?? '',
      contractorName: json['contractorName'] as String? ?? '',
      version: (json['version'] as num?)?.toInt() ?? 1,
      agreedTotal:
          Money.tryFromJson(json['agreedTotalMinorUnits']) ?? Money.zero(),
      agreementDocumentName: json['agreementDocumentName'] as String? ?? '',
      ownerConfirmed: json['ownerConfirmed'] as bool? ?? false,
      ownerConfirmedAt: tryParseDateTime(json['ownerConfirmedAt']),
      contractorConfirmed: json['contractorConfirmed'] as bool? ?? false,
      contractorConfirmedAt: tryParseDateTime(json['contractorConfirmedAt']),
      isActivated: json['isActivated'] as bool? ?? false,
      declineReason: json['declineReason'] as String?,
      rowVersion: (json['rowVersion'] as num?)?.toInt() ?? 1,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'projectId': projectId,
    'quotationId': quotationId,
    'quoteVersion': quoteVersion,
    'contractorId': contractorId,
    'contractorName': contractorName,
    'version': version,
    'agreedTotalMinorUnits': agreedTotal.toJson(),
    'agreementDocumentName': agreementDocumentName,
    'ownerConfirmed': ownerConfirmed,
    if (ownerConfirmedAt != null)
      'ownerConfirmedAt': ownerConfirmedAt!.toUtc().toIso8601String(),
    'contractorConfirmed': contractorConfirmed,
    if (contractorConfirmedAt != null)
      'contractorConfirmedAt': contractorConfirmedAt!.toUtc().toIso8601String(),
    'isActivated': isActivated,
    if (declineReason != null) 'declineReason': declineReason,
    'rowVersion': rowVersion,
  };

  Agreement copyWith({
    bool? ownerConfirmed,
    DateTime? ownerConfirmedAt,
    bool? contractorConfirmed,
    DateTime? contractorConfirmedAt,
    bool? isActivated,
    String? declineReason,
    int? rowVersion,
  }) {
    return Agreement(
      id: id,
      projectId: projectId,
      quotationId: quotationId,
      quoteVersion: quoteVersion,
      contractorId: contractorId,
      contractorName: contractorName,
      version: version,
      agreedTotal: agreedTotal,
      agreementDocumentName: agreementDocumentName,
      ownerConfirmed: ownerConfirmed ?? this.ownerConfirmed,
      ownerConfirmedAt: ownerConfirmedAt ?? this.ownerConfirmedAt,
      contractorConfirmed: contractorConfirmed ?? this.contractorConfirmed,
      contractorConfirmedAt:
          contractorConfirmedAt ?? this.contractorConfirmedAt,
      isActivated: isActivated ?? this.isActivated,
      declineReason: declineReason ?? this.declineReason,
      rowVersion: rowVersion ?? this.rowVersion,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Agreement &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          projectId == other.projectId &&
          quotationId == other.quotationId &&
          quoteVersion == other.quoteVersion &&
          contractorId == other.contractorId &&
          contractorName == other.contractorName &&
          version == other.version &&
          agreedTotal == other.agreedTotal &&
          agreementDocumentName == other.agreementDocumentName &&
          ownerConfirmed == other.ownerConfirmed &&
          ownerConfirmedAt == other.ownerConfirmedAt &&
          contractorConfirmed == other.contractorConfirmed &&
          contractorConfirmedAt == other.contractorConfirmedAt &&
          isActivated == other.isActivated &&
          declineReason == other.declineReason &&
          rowVersion == other.rowVersion;

  @override
  int get hashCode => Object.hash(
    id,
    projectId,
    quotationId,
    quoteVersion,
    contractorId,
    contractorName,
    version,
    agreedTotal,
    agreementDocumentName,
    ownerConfirmed,
    ownerConfirmedAt,
    contractorConfirmed,
    contractorConfirmedAt,
    isActivated,
    declineReason,
    rowVersion,
  );
}
