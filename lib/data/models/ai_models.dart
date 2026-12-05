import 'package:flutter/foundation.dart';

import '../../core/money/money.dart';
import 'enums.dart';

@immutable
final class AiScopeDraftResult {
  const AiScopeDraftResult({
    required this.structuredScope,
    this.extractedChecklist = const [],
    this.detectedLocale = 'en',
    this.advisoryNote =
        'AI-generated scope draft. Review and edit before saving.',
  });

  final String structuredScope;
  final List<String> extractedChecklist;
  final String detectedLocale;
  final String advisoryNote;

  factory AiScopeDraftResult.fromJson(Map<String, dynamic> json) {
    return AiScopeDraftResult(
      structuredScope: json['structuredScope'] as String? ?? '',
      extractedChecklist: parseStringList(json['extractedChecklist']),
      detectedLocale: json['detectedLocale'] as String? ?? 'en',
      advisoryNote:
          json['advisoryNote'] as String? ??
          'AI-generated scope draft. Review and edit before saving.',
    );
  }

  Map<String, dynamic> toJson() => {
    'structuredScope': structuredScope,
    'extractedChecklist': extractedChecklist,
    'detectedLocale': detectedLocale,
    'advisoryNote': advisoryNote,
  };
}

@immutable
final class AiBudgetSanityResult {
  const AiBudgetSanityResult({
    required this.estimatedMin,
    required this.estimatedMax,
    required this.ratePerSqFtLabel,
    required this.statusLabel,
    this.advisoryWarnings = const [],
    this.disclaimer =
        'Advisory Sri Lankan regional benchmark only. Owner selects final target budget.',
  });

  final Money estimatedMin;
  final Money estimatedMax;
  final String ratePerSqFtLabel;
  final String statusLabel;
  final List<String> advisoryWarnings;
  final String disclaimer;

  factory AiBudgetSanityResult.fromJson(Map<String, dynamic> json) {
    return AiBudgetSanityResult(
      estimatedMin:
          Money.tryFromJson(json['estimatedMinMinorUnits']) ?? Money.zero(),
      estimatedMax:
          Money.tryFromJson(json['estimatedMaxMinorUnits']) ?? Money.zero(),
      ratePerSqFtLabel: json['ratePerSqFtLabel'] as String? ?? '',
      statusLabel: json['statusLabel'] as String? ?? 'Within Typical Range',
      advisoryWarnings: parseStringList(json['advisoryWarnings']),
      disclaimer:
          json['disclaimer'] as String? ??
          'Advisory benchmark only. Owner selects final target budget.',
    );
  }

  Map<String, dynamic> toJson() => {
    'estimatedMinMinorUnits': estimatedMin.toJson(),
    'estimatedMaxMinorUnits': estimatedMax.toJson(),
    'ratePerSqFtLabel': ratePerSqFtLabel,
    'statusLabel': statusLabel,
    'advisoryWarnings': advisoryWarnings,
    'disclaimer': disclaimer,
  };
}

@immutable
final class AiQuotationComparisonResult {
  const AiQuotationComparisonResult({
    required this.headline,
    required this.lowestBidContractor,
    required this.varianceSummary,
    this.insights = const [],
    this.disclaimer =
        'Comparison derived from authorised submitted quotation revisions only.',
  });

  final String headline;
  final String lowestBidContractor;
  final String varianceSummary;
  final List<String> insights;
  final String disclaimer;

  factory AiQuotationComparisonResult.fromJson(Map<String, dynamic> json) {
    return AiQuotationComparisonResult(
      headline: json['headline'] as String? ?? '',
      lowestBidContractor: json['lowestBidContractor'] as String? ?? '',
      varianceSummary: json['varianceSummary'] as String? ?? '',
      insights: parseStringList(json['insights']),
      disclaimer:
          json['disclaimer'] as String? ??
          'Comparison derived from authorised submitted quotation revisions only.',
    );
  }

  Map<String, dynamic> toJson() => {
    'headline': headline,
    'lowestBidContractor': lowestBidContractor,
    'varianceSummary': varianceSummary,
    'insights': insights,
    'disclaimer': disclaimer,
  };
}

@immutable
final class AiBoqRiskResult {
  const AiBoqRiskResult({
    required this.riskLevel,
    this.flaggedItems = const [],
    this.clarificationSuggestions = const [],
    this.disclaimer =
        'Read-only BOQ advisory analysis. Does not modify contractor quotation figures.',
  });

  final String riskLevel; // "Low" | "Moderate" | "Attention Needed"
  final List<String> flaggedItems;
  final List<String> clarificationSuggestions;
  final String disclaimer;

  factory AiBoqRiskResult.fromJson(Map<String, dynamic> json) {
    return AiBoqRiskResult(
      riskLevel: json['riskLevel'] as String? ?? 'Low',
      flaggedItems: parseStringList(json['flaggedItems']),
      clarificationSuggestions: parseStringList(
        json['clarificationSuggestions'],
      ),
      disclaimer:
          json['disclaimer'] as String? ??
          'Read-only BOQ advisory analysis. Does not modify contractor quotation figures.',
    );
  }

  Map<String, dynamic> toJson() => {
    'riskLevel': riskLevel,
    'flaggedItems': flaggedItems,
    'clarificationSuggestions': clarificationSuggestions,
    'disclaimer': disclaimer,
  };
}

@immutable
final class AiAgreementClause {
  const AiAgreementClause({
    required this.clauseRef,
    required this.plainExplanation,
    this.attentionNote,
  });

  final String clauseRef;
  final String plainExplanation;
  final String? attentionNote;

  factory AiAgreementClause.fromJson(Map<String, dynamic> json) {
    return AiAgreementClause(
      clauseRef: json['clauseRef'] as String? ?? '',
      plainExplanation: json['plainExplanation'] as String? ?? '',
      attentionNote: json['attentionNote'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'clauseRef': clauseRef,
    'plainExplanation': plainExplanation,
    if (attentionNote != null) 'attentionNote': attentionNote,
  };
}

@immutable
final class AiAgreementExplanationResult {
  const AiAgreementExplanationResult({
    required this.plainLanguageSummary,
    this.keyClauses = const [],
    this.ownerProtectionNotes = const [],
    this.disclaimer =
        'Advisory plain-language summary only. Not legal advice or contract certification.',
  });

  final String plainLanguageSummary;
  final List<AiAgreementClause> keyClauses;
  final List<String> ownerProtectionNotes;
  final String disclaimer;

  factory AiAgreementExplanationResult.fromJson(Map<String, dynamic> json) {
    final rawClauses = json['keyClauses'] as List<dynamic>? ?? const [];
    return AiAgreementExplanationResult(
      plainLanguageSummary: json['plainLanguageSummary'] as String? ?? '',
      keyClauses: rawClauses
          .whereType<Map<String, dynamic>>()
          .map(AiAgreementClause.fromJson)
          .toList(growable: false),
      ownerProtectionNotes: parseStringList(json['ownerProtectionNotes']),
      disclaimer:
          json['disclaimer'] as String? ??
          'Advisory plain-language summary only. Not legal advice or contract certification.',
    );
  }

  Map<String, dynamic> toJson() => {
    'plainLanguageSummary': plainLanguageSummary,
    'keyClauses': keyClauses.map((c) => c.toJson()).toList(),
    'ownerProtectionNotes': ownerProtectionNotes,
    'disclaimer': disclaimer,
  };
}

@immutable
final class AiChatTranslationResult {
  const AiChatTranslationResult({
    required this.translatedText,
    required this.targetLocale,
    this.isFormalized = false,
    this.disclaimer =
        'AI draft preview only. Review before sending; chat messages do not authorize variations.',
  });

  final String translatedText;
  final String targetLocale;
  final bool isFormalized;
  final String disclaimer;

  factory AiChatTranslationResult.fromJson(Map<String, dynamic> json) {
    return AiChatTranslationResult(
      translatedText: json['translatedText'] as String? ?? '',
      targetLocale: json['targetLocale'] as String? ?? 'en',
      isFormalized: json['isFormalized'] as bool? ?? false,
      disclaimer:
          json['disclaimer'] as String? ??
          'AI draft preview only. Review before sending.',
    );
  }

  Map<String, dynamic> toJson() => {
    'translatedText': translatedText,
    'targetLocale': targetLocale,
    'isFormalized': isFormalized,
    'disclaimer': disclaimer,
  };
}

@immutable
final class AiVisualCheckPoint {
  const AiVisualCheckPoint({
    required this.title,
    required this.status,
    required this.detail,
  });

  final String title;
  final String status; // "Aligned" | "Review Suggested" | "Insufficient Evidence"
  final String detail;

  factory AiVisualCheckPoint.fromJson(Map<String, dynamic> json) {
    return AiVisualCheckPoint(
      title: json['title'] as String? ?? '',
      status: json['status'] as String? ?? 'Aligned',
      detail: json['detail'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'title': title,
    'status': status,
    'detail': detail,
  };
}

@immutable
final class AiVisualPrecheckResult {
  const AiVisualPrecheckResult({
    required this.readinessPercent,
    required this.stageAlignmentLabel,
    this.checkPoints = const [],
    this.disclaimer =
        'Advisory visual pre-check on PM-published photos only. Never certifies structural quality or auto-accepts tasks.',
  });

  final int readinessPercent;
  final String stageAlignmentLabel;
  final List<AiVisualCheckPoint> checkPoints;
  final String disclaimer;

  factory AiVisualPrecheckResult.fromJson(Map<String, dynamic> json) {
    final rawChecks = json['checkPoints'] as List<dynamic>? ?? const [];
    return AiVisualPrecheckResult(
      readinessPercent: (json['readinessPercent'] as num?)?.toInt() ?? 0,
      stageAlignmentLabel:
          json['stageAlignmentLabel'] as String? ?? 'Stage Context Aligned',
      checkPoints: rawChecks
          .whereType<Map<String, dynamic>>()
          .map(AiVisualCheckPoint.fromJson)
          .toList(growable: false),
      disclaimer:
          json['disclaimer'] as String? ??
          'Advisory visual pre-check on PM-published photos only. Never certifies structural quality.',
    );
  }

  Map<String, dynamic> toJson() => {
    'readinessPercent': readinessPercent,
    'stageAlignmentLabel': stageAlignmentLabel,
    'checkPoints': checkPoints.map((c) => c.toJson()).toList(),
    'disclaimer': disclaimer,
  };
}
