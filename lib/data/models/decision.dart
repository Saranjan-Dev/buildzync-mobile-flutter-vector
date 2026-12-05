import 'package:flutter/foundation.dart';

import '../../core/money/money.dart';
import 'enums.dart';

@immutable
final class DecisionOption {
  const DecisionOption({
    required this.id,
    required this.name,
    required this.specification,
    required this.costImpact,
    this.brand = '',
    this.timeImpactDays = 0,
    this.imageUrl = '',
    this.isRecommended = false,
    this.sortOrder = 0,
  });

  final String id;
  final String name;
  final String brand;
  final String specification;
  final Money costImpact;
  final int timeImpactDays;
  final String imageUrl;
  final bool isRecommended;
  final int sortOrder;

  factory DecisionOption.fromJson(Map<String, dynamic> json) {
    final currency = json['currency'] as String? ?? 'LKR';
    return DecisionOption(
      id: json['id'] as String? ?? '',
      name: json['label'] as String? ?? json['name'] as String? ?? '',
      brand: json['brand'] as String? ?? '',
      specification: json['specification'] as String? ?? '',
      costImpact:
          Money.tryFromJson(
            json['costDeltaMinorUnits'] ?? json['costImpactMinorUnits'],
            currencyCode: currency,
          ) ??
          Money.zero(currencyCode: currency),
      timeImpactDays:
          (json['leadTimeDays'] as num?)?.toInt() ??
          (json['timeImpactDays'] as num?)?.toInt() ??
          0,
      imageUrl: json['imageUrl'] as String? ?? '',
      isRecommended: json['isRecommended'] as bool? ?? false,
      sortOrder: (json['sortOrder'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    if (brand.isNotEmpty) 'brand': brand,
    'specification': specification,
    'costImpactMinorUnits': costImpact.toJson(),
    'timeImpactDays': timeImpactDays,
    'imageUrl': imageUrl,
    'isRecommended': isRecommended,
    if (sortOrder != 0) 'sortOrder': sortOrder,
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DecisionOption &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          brand == other.brand &&
          specification == other.specification &&
          costImpact == other.costImpact &&
          timeImpactDays == other.timeImpactDays &&
          imageUrl == other.imageUrl &&
          isRecommended == other.isRecommended &&
          sortOrder == other.sortOrder;

  @override
  int get hashCode => Object.hash(
    id,
    name,
    brand,
    specification,
    costImpact,
    timeImpactDays,
    imageUrl,
    isRecommended,
    sortOrder,
  );
}

@immutable
final class OwnerDecisionItem {
  const OwnerDecisionItem({
    required this.id,
    required this.projectId,
    required this.title,
    required this.category,
    this.dueDate,
    this.decisionCode,
    this.description,
    this.selectedAt,
    this.version = 1,
    this.isDecided = false,
    this.selectedOptionId,
    this.selectedOptionName,
    this.decisionResult = DecisionResult.pending,
    this.ownerNotes,
    this.options = const [],
    this.isStandardApproval = false,
    this.standardMaterialName,
    this.standardSpecification,
    this.standardQty,
    this.standardUnit,
    this.estimatedCost,
    this.claimStatus = DecisionClaimStatus.notClaimed,
    this.claimedAmount,
    this.paymentBankName,
    this.paymentReferenceNumber,
    this.paymentSentDate,
  });

  final String id;
  final String projectId;
  final String title;
  final String category;
  final DateTime? dueDate;
  final String? decisionCode;
  final String? description;
  final DateTime? selectedAt;
  final int version;
  final bool isDecided;
  final String? selectedOptionId;
  final String? selectedOptionName;
  final DecisionResult decisionResult;
  final String? ownerNotes;
  final List<DecisionOption> options;
  final bool isStandardApproval;
  final String? standardMaterialName;
  final String? standardSpecification;
  final int? standardQty;
  final String? standardUnit;
  final Money? estimatedCost;
  final DecisionClaimStatus claimStatus;
  final Money? claimedAmount;
  final String? paymentBankName;
  final String? paymentReferenceNumber;
  final DateTime? paymentSentDate;

  bool get isFinishChoice => !isStandardApproval;

  OwnerDecisionItem copyWith({
    int? version,
    bool? isDecided,
    String? selectedOptionId,
    String? selectedOptionName,
    DecisionResult? decisionResult,
    String? ownerNotes,
    DateTime? selectedAt,
    DecisionClaimStatus? claimStatus,
    Money? claimedAmount,
    String? paymentBankName,
    String? paymentReferenceNumber,
    DateTime? paymentSentDate,
  }) {
    return OwnerDecisionItem(
      id: id,
      projectId: projectId,
      title: title,
      category: category,
      dueDate: dueDate,
      decisionCode: decisionCode,
      description: description,
      selectedAt: selectedAt ?? this.selectedAt,
      version: version ?? this.version,
      isDecided: isDecided ?? this.isDecided,
      selectedOptionId: selectedOptionId ?? this.selectedOptionId,
      selectedOptionName: selectedOptionName ?? this.selectedOptionName,
      decisionResult: decisionResult ?? this.decisionResult,
      ownerNotes: ownerNotes ?? this.ownerNotes,
      options: options,
      isStandardApproval: isStandardApproval,
      standardMaterialName: standardMaterialName,
      standardSpecification: standardSpecification,
      standardQty: standardQty,
      standardUnit: standardUnit,
      estimatedCost: estimatedCost,
      claimStatus: claimStatus ?? this.claimStatus,
      claimedAmount: claimedAmount ?? this.claimedAmount,
      paymentBankName: paymentBankName ?? this.paymentBankName,
      paymentReferenceNumber:
          paymentReferenceNumber ?? this.paymentReferenceNumber,
      paymentSentDate: paymentSentDate ?? this.paymentSentDate,
    );
  }

  factory OwnerDecisionItem.fromJson(Map<String, dynamic> json) {
    final rawOptions = json['options'] as List<dynamic>? ?? const [];
    final parsedOptions = rawOptions
        .whereType<Map<String, dynamic>>()
        .map(DecisionOption.fromJson)
        .toList();
    if (parsedOptions.any((o) => o.sortOrder > 0)) {
      parsedOptions.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    }
    final result = DecisionResult.fromJson(
      json['status'] ?? json['decisionResult'],
    );
    final selectedOptionId = json['selectedOptionId'] as String?;
    final resolvedOptionName =
        json['selectedOptionName'] as String? ??
        parsedOptions
            .where((o) => o.id == selectedOptionId)
            .firstOrNull
            ?.name;

    return OwnerDecisionItem(
      id: json['id'] as String? ?? '',
      projectId: json['projectId'] as String? ?? '',
      title: json['title'] as String? ?? '',
      category: json['category'] as String? ?? '',
      dueDate: tryParseDateTime(json['dueDate']),
      decisionCode: json['decisionCode'] as String?,
      description: json['description'] as String?,
      selectedAt: tryParseDateTime(json['selectedAt']),
      version:
          (json['rowVersion'] as num?)?.toInt() ??
          (json['version'] as num?)?.toInt() ??
          1,
      isDecided:
          json['isDecided'] as bool? ?? (result != DecisionResult.pending),
      selectedOptionId: selectedOptionId,
      selectedOptionName: resolvedOptionName,
      decisionResult: result,
      ownerNotes: json['ownerNotes'] as String?,
      options: List<DecisionOption>.unmodifiable(parsedOptions),
      isStandardApproval: json['isStandardApproval'] as bool? ?? false,
      standardMaterialName: json['standardMaterialName'] as String?,
      standardSpecification: json['standardSpecification'] as String?,
      standardQty: (json['standardQty'] as num?)?.toInt(),
      standardUnit: json['standardUnit'] as String?,
      estimatedCost: Money.tryFromJson(json['estimatedCostMinorUnits']),
      claimStatus: DecisionClaimStatus.fromJson(json['claimStatus']),
      claimedAmount: Money.tryFromJson(json['claimedAmountMinorUnits']),
      paymentBankName: json['paymentBankName'] as String?,
      paymentReferenceNumber: json['paymentReferenceNumber'] as String?,
      paymentSentDate: tryParseDateTime(json['paymentSentDate']),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'projectId': projectId,
    'title': title,
    'category': category,
    if (dueDate != null) 'dueDate': dueDate!.toUtc().toIso8601String(),
    if (decisionCode != null) 'decisionCode': decisionCode,
    if (description != null) 'description': description,
    if (selectedAt != null)
      'selectedAt': selectedAt!.toUtc().toIso8601String(),
    'version': version,
    'isDecided': isDecided,
    if (selectedOptionId != null) 'selectedOptionId': selectedOptionId,
    if (selectedOptionName != null) 'selectedOptionName': selectedOptionName,
    'decisionResult': decisionResult.name,
    if (ownerNotes != null) 'ownerNotes': ownerNotes,
    'options': options.map((o) => o.toJson()).toList(),
    'isStandardApproval': isStandardApproval,
    if (standardMaterialName != null)
      'standardMaterialName': standardMaterialName,
    if (standardSpecification != null)
      'standardSpecification': standardSpecification,
    if (standardQty != null) 'standardQty': standardQty,
    if (standardUnit != null) 'standardUnit': standardUnit,
    if (estimatedCost != null)
      'estimatedCostMinorUnits': estimatedCost!.toJson(),
    'claimStatus': claimStatus.name,
    if (claimedAmount != null)
      'claimedAmountMinorUnits': claimedAmount!.toJson(),
    if (paymentBankName != null) 'paymentBankName': paymentBankName,
    if (paymentReferenceNumber != null)
      'paymentReferenceNumber': paymentReferenceNumber,
    if (paymentSentDate != null)
      'paymentSentDate': paymentSentDate!.toUtc().toIso8601String(),
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is OwnerDecisionItem &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          projectId == other.projectId &&
          title == other.title &&
          category == other.category &&
          dueDate == other.dueDate &&
          decisionCode == other.decisionCode &&
          description == other.description &&
          selectedAt == other.selectedAt &&
          version == other.version &&
          isDecided == other.isDecided &&
          selectedOptionId == other.selectedOptionId &&
          selectedOptionName == other.selectedOptionName &&
          decisionResult == other.decisionResult &&
          ownerNotes == other.ownerNotes &&
          listEquals(options, other.options) &&
          isStandardApproval == other.isStandardApproval &&
          standardMaterialName == other.standardMaterialName &&
          standardSpecification == other.standardSpecification &&
          standardQty == other.standardQty &&
          standardUnit == other.standardUnit &&
          estimatedCost == other.estimatedCost &&
          claimStatus == other.claimStatus &&
          claimedAmount == other.claimedAmount &&
          paymentBankName == other.paymentBankName &&
          paymentReferenceNumber == other.paymentReferenceNumber &&
          paymentSentDate == other.paymentSentDate;

  @override
  int get hashCode => Object.hashAll([
    id,
    projectId,
    title,
    category,
    dueDate,
    decisionCode,
    description,
    selectedAt,
    version,
    isDecided,
    selectedOptionId,
    selectedOptionName,
    decisionResult,
    ownerNotes,
    Object.hashAll(options),
    isStandardApproval,
    standardMaterialName,
    standardSpecification,
    standardQty,
    standardUnit,
    estimatedCost,
    claimStatus,
    claimedAmount,
    paymentBankName,
    paymentReferenceNumber,
    paymentSentDate,
  ]);
}
