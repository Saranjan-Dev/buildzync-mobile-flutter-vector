import 'package:flutter/foundation.dart';

import '../../core/money/money.dart';
import 'enums.dart';
import 'project.dart';

@immutable
final class QuotationLineItem {
  const QuotationLineItem({
    this.id = '',
    required this.title,
    required this.description,
    this.amount,
    this.isIncluded = true,
  });

  final String id;
  final String title;
  final String description;

  /// Null indicates an unpriced line item; must never be coerced to zero.
  final Money? amount;
  final bool isIncluded;

  bool get isUnpriced => amount == null;

  factory QuotationLineItem.fromJson(Map<String, dynamic> json) {
    final isUnpricedFlag = json['isUnpriced'] as bool?;
    final rawAmount = isUnpricedFlag == true ? null : json['amountMinorUnits'];
    final itemCode = json['itemCode'] as String?;
    final desc = json['description'] as String? ?? '';
    final explicitTitle = json['title'] as String?;
    final title = (explicitTitle != null && explicitTitle.isNotEmpty)
        ? explicitTitle
        : ((itemCode != null && itemCode.isNotEmpty)
              ? (desc.isNotEmpty ? '$itemCode · $desc' : itemCode)
              : desc);
    final isOptional = json['isOptional'] as bool? ?? false;
    return QuotationLineItem(
      id: json['id'] as String? ?? '',
      title: title,
      description: desc,
      amount: Money.tryFromJson(rawAmount),
      isIncluded: json['isIncluded'] as bool? ?? !isOptional,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'amountMinorUnits': amount?.toJson(),
    'isIncluded': isIncluded,
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is QuotationLineItem &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          title == other.title &&
          description == other.description &&
          amount == other.amount &&
          isIncluded == other.isIncluded;

  @override
  int get hashCode => Object.hash(id, title, description, amount, isIncluded);
}

@immutable
final class QuotationClarification {
  const QuotationClarification({
    required this.id,
    required this.senderRole,
    required this.senderName,
    required this.message,
    this.attachmentName,
    required this.scopeVersion,
    required this.timestamp,
  });

  final String id;
  final String senderRole;
  final String senderName;
  final String message;
  final String? attachmentName;
  final int scopeVersion;
  final DateTime timestamp;

  factory QuotationClarification.fromJson(Map<String, dynamic> json) {
    return QuotationClarification(
      id: json['id'] as String? ?? '',
      senderRole: json['senderRole'] as String? ?? '',
      senderName: json['senderName'] as String? ?? '',
      message: json['message'] as String? ?? '',
      attachmentName: json['attachmentName'] as String?,
      scopeVersion: (json['scopeVersion'] as num?)?.toInt() ?? 1,
      timestamp: parseDateTimeOrEpoch(json['timestamp']),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'senderRole': senderRole,
    'senderName': senderName,
    'message': message,
    if (attachmentName != null) 'attachmentName': attachmentName,
    'scopeVersion': scopeVersion,
    'timestamp': timestamp.toUtc().toIso8601String(),
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is QuotationClarification &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          senderRole == other.senderRole &&
          senderName == other.senderName &&
          message == other.message &&
          attachmentName == other.attachmentName &&
          scopeVersion == other.scopeVersion &&
          timestamp == other.timestamp;

  @override
  int get hashCode => Object.hash(
    id,
    senderRole,
    senderName,
    message,
    attachmentName,
    scopeVersion,
    timestamp,
  );
}

@immutable
final class Quotation {
  const Quotation({
    required this.id,
    required this.projectId,
    this.tenderRoundId = '',
    required this.contractorId,
    required this.contractorName,
    this.invitationId = '',
    required this.version,
    this.scopeVersion = 1,
    required this.totalAmount,
    required this.durationMonths,
    required this.proposedStartDate,
    required this.proposedEndDate,
    required this.validityDate,
    required this.lineItems,
    required this.inclusions,
    required this.exclusions,
    required this.status,
    required this.submittedAt,
    this.unpricedLineCount = 0,
    this.clarifications = const [],
    this.attachments = const [],
  });

  final String id;
  final String projectId;
  final String tenderRoundId;
  final String contractorId;
  final String contractorName;
  final String invitationId;
  final int version;
  final int scopeVersion;
  final Money totalAmount;
  final int durationMonths;
  final DateTime proposedStartDate;
  final DateTime proposedEndDate;
  final DateTime validityDate;
  final List<QuotationLineItem> lineItems;
  final List<String> inclusions;
  final List<String> exclusions;
  final QuotationStatus status;
  final DateTime submittedAt;
  final int unpricedLineCount;
  final List<QuotationClarification> clarifications;
  final List<ProjectAttachment> attachments;

  bool get hasUnpricedItems =>
      lineItems.any((item) => item.isUnpriced) || unpricedLineCount > 0;

  factory Quotation.fromJson(Map<String, dynamic> json) {
    final rawLines =
        json['lineItems'] as List<dynamic>? ??
        json['boqLines'] as List<dynamic>? ??
        const [];
    final rawClarifications =
        json['clarifications'] as List<dynamic>? ?? const [];
    final rawAttachments = json['attachments'] as List<dynamic>? ?? const [];
    final submittedAt = parseDateTimeOrEpoch(
      json['submittedAt'] ?? json['updatedAt'] ?? json['createdAt'],
    );
    final validityDays = (json['validityDays'] as num?)?.toInt();
    final validityDate = json['validityDate'] != null
        ? parseDateTimeOrEpoch(json['validityDate'])
        : (validityDays != null
              ? submittedAt.add(Duration(days: validityDays))
              : submittedAt.add(const Duration(days: 30)));
    final durationMonths =
        (json['durationMonths'] as num?)?.toInt() ??
        (json['proposedDurationMonths'] as num?)?.toInt() ??
        0;
    final proposedStartDate = json['proposedStartDate'] != null
        ? parseDateTimeOrEpoch(json['proposedStartDate'])
        : submittedAt;
    final proposedEndDate = json['proposedEndDate'] != null
        ? parseDateTimeOrEpoch(json['proposedEndDate'])
        : proposedStartDate.add(Duration(days: durationMonths * 30));

    return Quotation(
      id: json['id'] as String? ?? '',
      projectId: json['projectId'] as String? ?? '',
      tenderRoundId: json['tenderRoundId'] as String? ?? '',
      contractorId:
          json['contractorId'] as String? ?? json['orgId'] as String? ?? '',
      contractorName:
          json['contractorName'] as String? ??
          json['contractorTradingName'] as String? ??
          '',
      invitationId:
          json['invitationId'] as String? ??
          json['tenderInvitationId'] as String? ??
          json['tenderRoundId'] as String? ??
          '',
      version:
          (json['version'] as num?)?.toInt() ??
          (json['versionNo'] as num?)?.toInt() ??
          1,
      scopeVersion: (json['scopeVersion'] as num?)?.toInt() ?? 1,
      totalAmount:
          Money.tryFromJson(
            json['totalAmountMinorUnits'] ?? json['totalBidMinorUnits'],
          ) ??
          Money.zero(),
      durationMonths: durationMonths,
      proposedStartDate: proposedStartDate,
      proposedEndDate: proposedEndDate,
      validityDate: validityDate,
      lineItems: rawLines
          .whereType<Map<String, dynamic>>()
          .map(QuotationLineItem.fromJson)
          .toList(growable: false),
      inclusions: parseStringList(json['inclusions']),
      exclusions: parseStringList(json['exclusions']),
      status: QuotationStatus.fromJson(json['status']),
      submittedAt: submittedAt,
      unpricedLineCount: (json['unpricedLineCount'] as num?)?.toInt() ?? 0,
      clarifications: rawClarifications
          .whereType<Map<String, dynamic>>()
          .map(QuotationClarification.fromJson)
          .toList(growable: false),
      attachments: rawAttachments
          .whereType<Map<String, dynamic>>()
          .map(ProjectAttachment.fromJson)
          .toList(growable: false),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'projectId': projectId,
    'contractorId': contractorId,
    'contractorName': contractorName,
    'invitationId': invitationId,
    'version': version,
    'scopeVersion': scopeVersion,
    'totalAmountMinorUnits': totalAmount.toJson(),
    'durationMonths': durationMonths,
    'proposedStartDate': proposedStartDate.toUtc().toIso8601String(),
    'proposedEndDate': proposedEndDate.toUtc().toIso8601String(),
    'validityDate': validityDate.toUtc().toIso8601String(),
    'lineItems': lineItems.map((l) => l.toJson()).toList(),
    'inclusions': inclusions,
    'exclusions': exclusions,
    'status': status.name,
    'submittedAt': submittedAt.toUtc().toIso8601String(),
    'clarifications': clarifications.map((c) => c.toJson()).toList(),
    'attachments': attachments.map((a) => a.toJson()).toList(),
  };

  Quotation copyWith({
    QuotationStatus? status,
    int? version,
    Money? totalAmount,
    List<QuotationLineItem>? lineItems,
    List<QuotationClarification>? clarifications,
    List<ProjectAttachment>? attachments,
  }) {
    return Quotation(
      id: id,
      projectId: projectId,
      contractorId: contractorId,
      contractorName: contractorName,
      invitationId: invitationId,
      version: version ?? this.version,
      scopeVersion: scopeVersion,
      totalAmount: totalAmount ?? this.totalAmount,
      durationMonths: durationMonths,
      proposedStartDate: proposedStartDate,
      proposedEndDate: proposedEndDate,
      validityDate: validityDate,
      lineItems: lineItems ?? this.lineItems,
      inclusions: inclusions,
      exclusions: exclusions,
      status: status ?? this.status,
      submittedAt: submittedAt,
      clarifications: clarifications ?? this.clarifications,
      attachments: attachments ?? this.attachments,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Quotation &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          projectId == other.projectId &&
          contractorId == other.contractorId &&
          contractorName == other.contractorName &&
          invitationId == other.invitationId &&
          version == other.version &&
          scopeVersion == other.scopeVersion &&
          totalAmount == other.totalAmount &&
          durationMonths == other.durationMonths &&
          proposedStartDate == other.proposedStartDate &&
          proposedEndDate == other.proposedEndDate &&
          validityDate == other.validityDate &&
          listEquals(lineItems, other.lineItems) &&
          listEquals(inclusions, other.inclusions) &&
          listEquals(exclusions, other.exclusions) &&
          status == other.status &&
          submittedAt == other.submittedAt &&
          listEquals(clarifications, other.clarifications) &&
          listEquals(attachments, other.attachments);

  @override
  int get hashCode => Object.hashAll([
    id,
    projectId,
    contractorId,
    contractorName,
    invitationId,
    version,
    scopeVersion,
    totalAmount,
    durationMonths,
    proposedStartDate,
    proposedEndDate,
    validityDate,
    Object.hashAll(lineItems),
    Object.hashAll(inclusions),
    Object.hashAll(exclusions),
    status,
    submittedAt,
    Object.hashAll(clarifications),
    Object.hashAll(attachments),
  ]);
}
