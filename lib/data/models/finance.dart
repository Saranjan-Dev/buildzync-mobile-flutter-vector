import 'package:flutter/foundation.dart';

import '../../core/money/money.dart';
import 'enums.dart';

@immutable
final class MilestoneClaim {
  const MilestoneClaim({
    required this.id,
    required this.projectId,
    this.milestoneId,
    required this.milestoneTitle,
    this.claimNumber = '',
    this.claimCategory = ClaimCategory.milestoneStage,
    required this.claimAmount,
    required this.plannedBaseCost,
    required this.variationExtraCost,
    required this.unforeseenExtraCost,
    this.extraCostReason,
    required this.supportingEvidenceTitle,
    this.evidenceFiles = const [],
    required this.status,
    this.rejectionReason,
    this.clarificationText,
    required this.submittedAt,
    this.approvedAt,
    this.rowVersion = 1,
  });

  final String id;
  final String projectId;
  final String? milestoneId;
  final String milestoneTitle;
  final String claimNumber;
  final ClaimCategory claimCategory;
  final Money claimAmount;
  final Money plannedBaseCost;
  final Money variationExtraCost;
  final Money unforeseenExtraCost;
  final String? extraCostReason;
  final String supportingEvidenceTitle;
  final List<String> evidenceFiles;
  final ClaimStatus status;
  final String? rejectionReason;
  final String? clarificationText;
  final DateTime submittedAt;
  final DateTime? approvedAt;
  final int rowVersion;

  factory MilestoneClaim.fromJson(Map<String, dynamic> json) {
    return MilestoneClaim(
      id: json['id'] as String? ?? json['claimId'] as String? ?? '',
      projectId: json['projectId'] as String? ?? '',
      milestoneId: json['milestoneId'] as String?,
      milestoneTitle: json['milestoneTitle'] as String? ?? '',
      claimNumber: json['claimNumber'] as String? ?? '',
      claimCategory: ClaimCategory.fromJson(json['claimCategory']),
      claimAmount:
          Money.tryFromJson(
            json['totalAmountMinorUnits'] ?? json['claimAmountMinorUnits'],
          ) ??
          Money.zero(),
      plannedBaseCost:
          Money.tryFromJson(json['baseAmountMinorUnits']) ?? Money.zero(),
      variationExtraCost:
          Money.tryFromJson(json['variationAmountMinorUnits']) ?? Money.zero(),
      unforeseenExtraCost:
          Money.tryFromJson(json['unforeseenAmountMinorUnits']) ?? Money.zero(),
      extraCostReason: json['extraCostReason'] as String?,
      supportingEvidenceTitle: json['supportingEvidenceTitle'] as String? ?? '',
      evidenceFiles: parseStringList(json['evidenceFiles'] ?? json['sourceIds']),
      status: ClaimStatus.fromJson(json['status']),
      rejectionReason: json['rejectionReason'] as String?,
      clarificationText: json['clarificationText'] as String?,
      submittedAt: parseDateTimeOrEpoch(json['submittedAt']),
      approvedAt: tryParseDateTime(json['approvedAt']),
      rowVersion: (json['rowVersion'] as num?)?.toInt() ?? 1,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'projectId': projectId,
    if (milestoneId != null) 'milestoneId': milestoneId,
    'milestoneTitle': milestoneTitle,
    'claimNumber': claimNumber,
    'claimCategory': claimCategory.name,
    'totalAmountMinorUnits': claimAmount.toJson(),
    'baseAmountMinorUnits': plannedBaseCost.toJson(),
    'variationAmountMinorUnits': variationExtraCost.toJson(),
    'unforeseenAmountMinorUnits': unforeseenExtraCost.toJson(),
    if (extraCostReason != null) 'extraCostReason': extraCostReason,
    'supportingEvidenceTitle': supportingEvidenceTitle,
    'evidenceFiles': evidenceFiles,
    'status': status.name,
    if (rejectionReason != null) 'rejectionReason': rejectionReason,
    if (clarificationText != null) 'clarificationText': clarificationText,
    'submittedAt': submittedAt.toUtc().toIso8601String(),
    if (approvedAt != null) 'approvedAt': approvedAt!.toUtc().toIso8601String(),
    'rowVersion': rowVersion,
  };

  MilestoneClaim copyWith({
    ClaimStatus? status,
    String? rejectionReason,
    String? clarificationText,
    DateTime? approvedAt,
    int? rowVersion,
  }) {
    return MilestoneClaim(
      id: id,
      projectId: projectId,
      milestoneId: milestoneId,
      milestoneTitle: milestoneTitle,
      claimNumber: claimNumber,
      claimCategory: claimCategory,
      claimAmount: claimAmount,
      plannedBaseCost: plannedBaseCost,
      variationExtraCost: variationExtraCost,
      unforeseenExtraCost: unforeseenExtraCost,
      extraCostReason: extraCostReason,
      supportingEvidenceTitle: supportingEvidenceTitle,
      evidenceFiles: evidenceFiles,
      status: status ?? this.status,
      rejectionReason: rejectionReason ?? this.rejectionReason,
      clarificationText: clarificationText ?? this.clarificationText,
      submittedAt: submittedAt,
      approvedAt: approvedAt ?? this.approvedAt,
      rowVersion: rowVersion ?? this.rowVersion,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MilestoneClaim &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          projectId == other.projectId &&
          milestoneId == other.milestoneId &&
          milestoneTitle == other.milestoneTitle &&
          claimNumber == other.claimNumber &&
          claimCategory == other.claimCategory &&
          claimAmount == other.claimAmount &&
          plannedBaseCost == other.plannedBaseCost &&
          variationExtraCost == other.variationExtraCost &&
          unforeseenExtraCost == other.unforeseenExtraCost &&
          extraCostReason == other.extraCostReason &&
          supportingEvidenceTitle == other.supportingEvidenceTitle &&
          listEquals(evidenceFiles, other.evidenceFiles) &&
          status == other.status &&
          rejectionReason == other.rejectionReason &&
          clarificationText == other.clarificationText &&
          submittedAt == other.submittedAt &&
          approvedAt == other.approvedAt &&
          rowVersion == other.rowVersion;

  @override
  int get hashCode => Object.hashAll([
    id,
    projectId,
    milestoneId,
    milestoneTitle,
    claimNumber,
    claimCategory,
    claimAmount,
    plannedBaseCost,
    variationExtraCost,
    unforeseenExtraCost,
    extraCostReason,
    supportingEvidenceTitle,
    Object.hashAll(evidenceFiles),
    status,
    rejectionReason,
    clarificationText,
    submittedAt,
    approvedAt,
    rowVersion,
  ]);
}

@immutable
final class ExternalPaymentRecord {
  const ExternalPaymentRecord({
    required this.id,
    required this.projectId,
    required this.claimId,
    required this.amountSent,
    this.amountAcknowledged,
    required this.dateSent,
    required this.paymentMethod,
    required this.referenceNumber,
    this.receiptDocumentName,
    this.contractorAcknowledged = false,
    this.acknowledgedAt,
    this.isDiscrepancy = false,
    this.disputeNotes,
  });

  final String id;
  final String projectId;
  final String claimId;
  final Money amountSent;
  final Money? amountAcknowledged;
  final DateTime dateSent;
  final String paymentMethod; // "Bank Transfer", "Cheque", "Online Deposit"
  final String referenceNumber;
  final String? receiptDocumentName;
  final bool contractorAcknowledged;
  final DateTime? acknowledgedAt;
  final bool isDiscrepancy;
  final String? disputeNotes;

  factory ExternalPaymentRecord.fromJson(Map<String, dynamic> json) {
    final statusToken = normalizeEnumToken(json['status']?.toString() ?? '');
    final contractorAck =
        json['contractorAcknowledged'] as bool? ??
        (statusToken == 'verified' || statusToken == 'reconciled');
    final isDiscrepancy =
        json['isDiscrepancy'] as bool? ?? (statusToken == 'disputed');

    return ExternalPaymentRecord(
      id: json['id'] as String? ?? json['paymentEventId'] as String? ?? '',
      projectId: json['projectId'] as String? ?? '',
      claimId:
          json['claimId'] as String? ??
          json['milestoneClaimId'] as String? ??
          '',
      amountSent:
          Money.tryFromJson(
            json['amountSentMinorUnits'] ?? json['amountMinorUnits'],
          ) ??
          Money.zero(),
      amountAcknowledged: Money.tryFromJson(
        json['amountAcknowledgedMinorUnits'] ??
            json['verifiedAmountMinorUnits'],
      ),
      dateSent: parseDateTimeOrEpoch(
        json['dateSent'] ?? json['transferredAt'],
      ),
      paymentMethod: json['paymentMethod'] as String? ?? '',
      referenceNumber:
          json['referenceNumber'] as String? ??
          json['paymentReference'] as String? ??
          '',
      receiptDocumentName:
          json['receiptDocumentName'] as String? ??
          json['slipFileUrl'] as String? ??
          json['slipFileAssetId'] as String?,
      contractorAcknowledged: contractorAck,
      acknowledgedAt: tryParseDateTime(
        json['acknowledgedAt'] ?? json['verifiedAt'],
      ),
      isDiscrepancy: isDiscrepancy,
      disputeNotes:
          json['disputeNotes'] as String? ?? json['disputeReason'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'projectId': projectId,
    'claimId': claimId,
    'amountSentMinorUnits': amountSent.toJson(),
    if (amountAcknowledged != null)
      'amountAcknowledgedMinorUnits': amountAcknowledged!.toJson(),
    'dateSent': dateSent.toUtc().toIso8601String(),
    'paymentMethod': paymentMethod,
    'referenceNumber': referenceNumber,
    if (receiptDocumentName != null) 'receiptDocumentName': receiptDocumentName,
    'contractorAcknowledged': contractorAcknowledged,
    if (acknowledgedAt != null)
      'acknowledgedAt': acknowledgedAt!.toUtc().toIso8601String(),
    'isDiscrepancy': isDiscrepancy,
    if (disputeNotes != null) 'disputeNotes': disputeNotes,
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ExternalPaymentRecord &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          projectId == other.projectId &&
          claimId == other.claimId &&
          amountSent == other.amountSent &&
          amountAcknowledged == other.amountAcknowledged &&
          dateSent == other.dateSent &&
          paymentMethod == other.paymentMethod &&
          referenceNumber == other.referenceNumber &&
          receiptDocumentName == other.receiptDocumentName &&
          contractorAcknowledged == other.contractorAcknowledged &&
          acknowledgedAt == other.acknowledgedAt &&
          isDiscrepancy == other.isDiscrepancy &&
          disputeNotes == other.disputeNotes;

  @override
  int get hashCode => Object.hash(
    id,
    projectId,
    claimId,
    amountSent,
    amountAcknowledged,
    dateSent,
    paymentMethod,
    referenceNumber,
    receiptDocumentName,
    contractorAcknowledged,
    acknowledgedAt,
    isDiscrepancy,
    disputeNotes,
  );
}
