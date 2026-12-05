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
    final sectionsRaw = json['sections'] as List<dynamic>? ?? const [];
    final sectionTexts = sectionsRaw
        .whereType<Map<String, dynamic>>()
        .map((s) {
          final h = s['heading'] as String? ?? '';
          final c = s['content'] as String? ?? '';
          return h.isNotEmpty ? '$h: $c' : c;
        })
        .where((s) => s.isNotEmpty)
        .toList(growable: false);

    final draftTitle = json['draftTitle'] as String? ?? '';
    final draftSummary = json['draftSummary'] as String? ?? '';
    final structuredFromBackend = [
      if (draftTitle.isNotEmpty) draftTitle,
      if (draftSummary.isNotEmpty) draftSummary,
      ...sectionTexts,
    ].join('\n\n');

    final checklist = [
      ...parseStringList(json['extractedChecklist']),
      ...parseStringList(json['suggestedExclusions'])
          .map((e) => 'Exclusion: $e'),
      ...parseStringList(json['clarifyingQuestions'])
          .map((q) => 'Clarify: $q'),
    ];

    return AiScopeDraftResult(
      structuredScope:
          json['structuredScope'] as String? ?? structuredFromBackend,
      extractedChecklist: checklist,
      detectedLocale:
          json['detectedLocale'] as String? ??
          json['locale'] as String? ??
          'en',
      advisoryNote:
          json['advisoryNote'] as String? ??
          json['advisoryDisclaimer'] as String? ??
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
    final estimatedMin =
        Money.tryFromJson(
          json['estimatedMinMinorUnits'] ?? json['estimatedLowMinorUnits'],
        ) ??
        Money.zero();
    final estimatedMax =
        Money.tryFromJson(
          json['estimatedMaxMinorUnits'] ?? json['estimatedHighMinorUnits'],
        ) ??
        Money.zero();
    final rateMinor = Money.tryFromJson(json['plannedRatePerSqFtMinorUnits']);
    final rateLabel = json['ratePerSqFtLabel'] as String? ??
        (rateMinor != null
            ? 'LKR ${rateMinor.wholeMajorUnits} / sq ft'
            : '');
    return AiBudgetSanityResult(
      estimatedMin: estimatedMin,
      estimatedMax: estimatedMax,
      ratePerSqFtLabel: rateLabel,
      statusLabel:
          json['statusLabel'] as String? ??
          json['assessmentBand'] as String? ??
          'Within Typical Range',
      advisoryWarnings: parseStringList(
        json['advisoryWarnings'] ?? json['caveats'],
      ),
      disclaimer:
          json['disclaimer'] as String? ??
          json['advisoryDisclaimer'] as String? ??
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
    final rawQuotes = json['quotations'] as List<dynamic>? ?? const [];
    final quoteItems = rawQuotes.whereType<Map<String, dynamic>>().toList();
    String lowestContractor = json['lowestBidContractor'] as String? ?? '';
    if (lowestContractor.isEmpty && quoteItems.isNotEmpty) {
      quoteItems.sort((a, b) {
        final aBid =
            Money.tryFromJson(a['totalBidMinorUnits']) ?? Money.zero();
        final bBid =
            Money.tryFromJson(b['totalBidMinorUnits']) ?? Money.zero();
        return aBid.compareTo(bBid);
      });
      lowestContractor =
          quoteItems.first['contractorTradingName'] as String? ?? '';
    }

    final observations = parseStringList(
      json['insights'] ?? json['keyObservations'],
    );
    final lowestBid = Money.tryFromJson(json['lowestBidMinorUnits']);
    final highestBid = Money.tryFromJson(json['highestBidMinorUnits']);
    final derivedVariance = (lowestBid != null && highestBid != null)
        ? 'Range: LKR ${lowestBid.wholeMajorUnits} – LKR ${highestBid.wholeMajorUnits}'
        : '';

    return AiQuotationComparisonResult(
      headline:
          json['headline'] as String? ??
          (observations.isNotEmpty
              ? observations.first
              : 'Quotation Comparison Summary'),
      lowestBidContractor: lowestContractor,
      varianceSummary:
          json['varianceSummary'] as String? ?? derivedVariance,
      insights: observations,
      disclaimer:
          json['disclaimer'] as String? ??
          json['advisoryDisclaimer'] as String? ??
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
    final rawFlags = json['riskFlags'] as List<dynamic>? ?? const [];
    final flaggedFromBackend = rawFlags
        .whereType<Map<String, dynamic>>()
        .map((f) {
          final sev = f['severity'] as String? ?? '';
          final msg = f['message'] as String? ?? '';
          final code = f['itemCode'] as String? ?? '';
          final prefix = [if (sev.isNotEmpty) '[$sev]', if (code.isNotEmpty) code]
              .join(' ');
          return prefix.isNotEmpty ? '$prefix: $msg' : msg;
        })
        .where((s) => s.isNotEmpty)
        .toList(growable: false);

    final unpricedCount =
        (json['unpricedLineItemsCount'] as num?)?.toInt() ?? 0;
    final derivedRisk = unpricedCount > 0 || rawFlags.length >= 3
        ? 'Attention Needed'
        : (rawFlags.isNotEmpty ? 'Moderate' : 'Low');

    return AiBoqRiskResult(
      riskLevel: json['riskLevel'] as String? ?? derivedRisk,
      flaggedItems: flaggedFromBackend.isNotEmpty
          ? flaggedFromBackend
          : parseStringList(json['flaggedItems']),
      clarificationSuggestions: parseStringList(
        json['clarificationSuggestions'] ??
            json['suggestedClarificationPrompts'],
      ),
      disclaimer:
          json['disclaimer'] as String? ??
          json['advisoryDisclaimer'] as String? ??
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
    final clauseId = json['clauseId'] as String? ?? '';
    final clauseTitle = json['clauseTitle'] as String? ?? '';
    final fallbackRef = clauseId.isNotEmpty && clauseTitle.isNotEmpty
        ? '$clauseId · $clauseTitle'
        : (clauseTitle.isNotEmpty ? clauseTitle : clauseId);
    return AiAgreementClause(
      clauseRef: json['clauseRef'] as String? ?? fallbackRef,
      plainExplanation:
          json['plainExplanation'] as String? ??
          json['plainLanguageSummary'] as String? ??
          '',
      attentionNote:
          json['attentionNote'] as String? ??
          json['ownerResponsibilityNote'] as String?,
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
    final rawClauses =
        json['keyClauses'] as List<dynamic>? ??
        json['clauses'] as List<dynamic>? ??
        const [];
    return AiAgreementExplanationResult(
      plainLanguageSummary:
          json['plainLanguageSummary'] as String? ??
          json['executiveSummary'] as String? ??
          '',
      keyClauses: rawClauses
          .whereType<Map<String, dynamic>>()
          .map(AiAgreementClause.fromJson)
          .toList(growable: false),
      ownerProtectionNotes: parseStringList(
        json['ownerProtectionNotes'] ?? json['uncertaintiesOrChecklist'],
      ),
      disclaimer:
          json['disclaimer'] as String? ??
          json['legalDisclaimer'] as String? ??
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
      translatedText:
          json['translatedText'] as String? ??
          json['draftTranslatedText'] as String? ??
          '',
      targetLocale: json['targetLocale'] as String? ?? 'en',
      isFormalized:
          json['isFormalized'] as bool? ??
          json['formalized'] as bool? ??
          false,
      disclaimer:
          json['disclaimer'] as String? ??
          json['advisoryDisclaimer'] as String? ??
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
      title: json['title'] as String? ?? json['label'] as String? ?? '',
      status: json['status'] as String? ?? 'Aligned',
      detail:
          json['detail'] as String? ?? json['observation'] as String? ?? '',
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
    final rawChecks =
        json['checkPoints'] as List<dynamic>? ??
        json['checks'] as List<dynamic>? ??
        const [];
    final readiness =
        (json['readinessPercent'] as num?)?.toInt() ??
        (json['readinessScorePct'] as num?)?.toInt() ??
        0;
    final evCount = (json['publishedEvidenceCount'] as num?)?.toInt();
    return AiVisualPrecheckResult(
      readinessPercent: readiness,
      stageAlignmentLabel:
          json['stageAlignmentLabel'] as String? ??
          (evCount != null
              ? '$evCount Published Evidence Item(s)'
              : 'Stage Context Aligned'),
      checkPoints: rawChecks
          .whereType<Map<String, dynamic>>()
          .map(AiVisualCheckPoint.fromJson)
          .toList(growable: false),
      disclaimer:
          json['disclaimer'] as String? ??
          json['advisoryDisclaimer'] as String? ??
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
