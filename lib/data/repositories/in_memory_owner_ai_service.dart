import '../../core/money/money.dart';
import '../models/ai_models.dart';
import 'in_memory_owner_store.dart';
import 'owner_ai_service.dart';

/// Swappable in-memory [OwnerAiService] aligned to `Owner_AI_to_UI_API_Matrix.csv`.
final class InMemoryOwnerAiService implements OwnerAiService {
  InMemoryOwnerAiService(this._store);

  final InMemoryOwnerStore _store;

  @override
  Future<AiScopeDraftResult> draftScope({
    required String promptHint,
    required String localeCode,
    bool fromVoice = false,
  }) async {
    await _store.delay();
    final seed = promptHint.trim().isEmpty
        ? 'Two-storey residential home with 3 bedrooms, modern kitchen, and waterproofing.'
        : promptHint.trim();

    final voicePrefix = fromVoice ? 'Voice-transcribed ($localeCode): ' : '';
    final structured =
        '$voicePrefix$seed\n\n'
        'Recommended Scope Structure:\n'
        '1. Substructure & Foundation: Soil verification, PCC blinding, RC strip/pad footings & plinth beam.\n'
        '2. Superstructure: Reinforced concrete columns/beams, brick/block masonry, and roof slab waterproofing.\n'
        '3. MEP & Utilities: Concealed conduit electrical wiring with RCD protection, hot/cold PPR plumbing, and drainage.\n'
        '4. Finishes: Plastering, exterior weather-shield paint, porcelain floor tiling, and treated timber/aluminium joinery.';

    return AiScopeDraftResult(
      structuredScope: structured,
      extractedChecklist: const [
        'Substructure & RC Foundation',
        'Superstructure & Masonry',
        'Electrical & Plumbing Rough-In',
        'Waterproofing & Finishes',
      ],
      detectedLocale: localeCode,
      advisoryNote:
          'Editable AI draft generated from your input. Review and adjust before saving.',
    );
  }

  @override
  Future<AiBudgetSanityResult> checkBudgetSanity({
    required String district,
    required String category,
    required String sizeDescription,
    required Money ownerBudget,
  }) async {
    await _store.delay();
    // Parse sq ft if present in sizeDescription; fallback to 2,400 sq ft.
    final match = RegExp(r'([\d,]+)').firstMatch(sizeDescription);
    final parsedSqFt =
        int.tryParse(match?.group(1)?.replaceAll(',', '') ?? '') ?? 2400;
    final sqFt = parsedSqFt.clamp(600, 15000);

    final isMetro =
        district.toLowerCase() == 'colombo' ||
        district.toLowerCase() == 'gampaha';
    final minRate = isMetro ? 9500 : 8200;
    final maxRate = isMetro ? 13500 : 11800;

    final estimatedMin = Money.fromMajorUnits(sqFt * minRate);
    final estimatedMax = Money.fromMajorUnits(sqFt * maxRate);

    String statusLabel = 'Within Typical Range';
    final warnings = <String>[];
    if (ownerBudget.isZero) {
      statusLabel = 'Enter Target Budget';
      warnings.add('Provide a target LKR budget to compare against regional rates.');
    } else if (ownerBudget.minorUnits < estimatedMin.minorUnits) {
      statusLabel = 'Below Typical Range';
      warnings.add(
        'Your target budget is below typical $district $category turnkey construction benchmarks (~LKR $minRate–$maxRate/sq ft). Consider phasing finishes or clarifying exclusions.',
      );
    } else if (ownerBudget.minorUnits > estimatedMax.minorUnits) {
      statusLabel = 'Premium / Above Typical Range';
      warnings.add(
        'Budget supports high-spec architectural finishes, solar/MEP upgrades, or contingency reserve.',
      );
    }

    return AiBudgetSanityResult(
      estimatedMin: estimatedMin,
      estimatedMax: estimatedMax,
      ratePerSqFtLabel: 'LKR $minRate – $maxRate / sq ft ($district)',
      statusLabel: statusLabel,
      advisoryWarnings: warnings,
    );
  }

  @override
  Future<AiQuotationComparisonResult> compareQuotations({
    required String projectId,
    required List<String> quotationIds,
  }) async {
    await _store.delay();
    final quotes = _store.quotations
        .where((q) => q.projectId == projectId)
        .where((q) => quotationIds.isEmpty || quotationIds.contains(q.id))
        .toList();

    if (quotes.isEmpty) {
      return const AiQuotationComparisonResult(
        headline: 'No eligible submitted quotations to compare yet.',
        lowestBidContractor: 'N/A',
        varianceSummary: 'Awaiting contractor submissions.',
      );
    }

    quotes.sort((a, b) => a.totalAmount.compareTo(b.totalAmount));
    final lowest = quotes.first;
    final highest = quotes.last;
    final diff = highest.totalAmount - lowest.totalAmount;

    return AiQuotationComparisonResult(
      headline:
          '${quotes.length} authorised bid(s) compared across BOQ lines & validity.',
      lowestBidContractor: lowest.contractorName,
      varianceSummary:
          'Spread of LKR ${(diff.minorUnits ~/ BigInt.from(100))} between lowest and highest bids.',
      insights: [
        '${lowest.contractorName} offers the lowest total quote; verify any provisional sums or excluded finishes.',
        'Check timeline realism (months) alongside price before awarding.',
      ],
    );
  }

  @override
  Future<AiBoqRiskResult> analyzeBoqRisks({required String quotationId}) async {
    await _store.delay();
    final quote = _store.quotations
        .where((q) => q.id == quotationId)
        .firstOrNull;
    if (quote == null) {
      return const AiBoqRiskResult(
        riskLevel: 'Low',
        flaggedItems: [],
        clarificationSuggestions: [],
      );
    }

    final flags = <String>[];
    final suggestions = <String>[];

    final unpriced = quote.lineItems.where((l) => l.isUnpriced).toList();
    if (unpriced.isNotEmpty) {
      flags.add(
        '${unpriced.length} BOQ line item(s) marked unpriced/provisional (${unpriced.map((u) => u.title).take(2).join(', ')}).',
      );
      suggestions.add(
        'Please confirm fixed unit rates or allowance caps for ${unpriced.first.title}.',
      );
    }
    if (quote.exclusions.isNotEmpty) {
      flags.add('Contractor exclusions noted: ${quote.exclusions.join('; ')}');
      suggestions.add(
        'Can you clarify whether site boundary walls and utility connections are excluded?',
      );
    }
    if (suggestions.isEmpty) {
      suggestions.addAll(const [
        'Please confirm the warranty duration for waterproofing and MEP fixtures.',
        'Are statutory municipal inspection fees included in preliminaries?',
      ]);
    }

    return AiBoqRiskResult(
      riskLevel: flags.isEmpty ? 'Low' : 'Attention Needed',
      flaggedItems: flags,
      clarificationSuggestions: suggestions,
    );
  }

  @override
  Future<AiAgreementExplanationResult> explainAgreement({
    required String agreementId,
  }) async {
    await _store.delay();
    return const AiAgreementExplanationResult(
      plainLanguageSummary:
          'This dual-confirmed construction agreement locks the awarded BOQ total, milestone payment stages, defects liability retention, and variation approval rules. Neither party can unilaterally alter contract value.',
      keyClauses: [
        AiAgreementClause(
          clauseRef: 'Clause 3 · External Milestone Payments',
          plainExplanation:
              'Payments occur externally via bank transfer only after you approve a milestone claim and upload remittance proof.',
        ),
        AiAgreementClause(
          clauseRef: 'Clause 5 · Scope Variations',
          plainExplanation:
              'Extra work requires a formally assessed Variation Order approved by you before contract value adjusts once.',
          attentionNote: 'Chat messages never count as formal variation approval.',
        ),
        AiAgreementClause(
          clauseRef: 'Clause 8 · Defects Liability & Handover',
          plainExplanation:
              'Contractor remains responsible for rectifying defects noted during handover inspection before final completion.',
        ),
      ],
      ownerProtectionNotes: [
        'Project activates only after both Owner and Contractor confirm this exact revision.',
        'All payments stay external to BuildZync with verified receipt tracking.',
      ],
    );
  }

  @override
  Future<AiChatTranslationResult> translateOrFormalizeMessage({
    required String projectId,
    required String text,
    required String targetLocale,
    bool formalize = false,
    String? threadId,
    String? messageId,
  }) async {
    await _store.delay();
    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      return AiChatTranslationResult(
        translatedText: '',
        targetLocale: targetLocale,
        isFormalized: formalize,
      );
    }

    if (formalize) {
      return AiChatTranslationResult(
        translatedText:
            'Dear Project Manager, regarding the current site update: $trimmed. Please confirm schedule impact and share supporting photos in the project workspace.',
        targetLocale: 'en',
        isFormalized: true,
      );
    }

    final prefix = switch (targetLocale) {
      'ta' => '[தமிழ் AI முன்னோட்டம்] ',
      'si' => '[සිංහල AI පෙරදසුන] ',
      _ => '[EN AI Preview] ',
    };

    return AiChatTranslationResult(
      translatedText: '$prefix$trimmed',
      targetLocale: targetLocale,
      isFormalized: false,
    );
  }

  @override
  Future<AiVisualPrecheckResult> runVisualMilestonePrecheck({
    required String projectId,
    required String milestoneId,
  }) async {
    await _store.delay();
    final tasks = _store.milestoneTasks
        .where((t) => t.milestoneId == milestoneId && t.publishedToOwner)
        .toList();
    final photoCount = tasks.fold<int>(
      0,
      (sum, t) => sum + t.verificationPhotos.length,
    );
    final readiness = photoCount == 0
        ? 35
        : (photoCount >= tasks.length * 2 ? 92 : 76);
    final hasFlaggedIssue = tasks.any(
      (t) =>
          t.ownerIssueStatus == 'Open' ||
          (t.ownerIssueNote != null && t.ownerIssueNote!.isNotEmpty),
    );

    return AiVisualPrecheckResult(
      readinessPercent: readiness,
      stageAlignmentLabel:
          photoCount > 0 ? 'Published Evidence Aligned' : 'Awaiting Site Photos',
      checkPoints: [
        AiVisualCheckPoint(
          title: '1. Stage Context & Coverage',
          status: photoCount > 0 ? 'Aligned' : 'Insufficient Evidence',
          detail: photoCount > 0
              ? '$photoCount PM-published photo(s) match this milestone stage.'
              : 'No published task photos attached yet.',
        ),
        const AiVisualCheckPoint(
          title: '2. Surface & Structural Visibility',
          status: 'Aligned',
          detail:
              'Key structural members and work zones are clearly visible in frame.',
        ),
        const AiVisualCheckPoint(
          title: '3. Safety & Site Housekeeping',
          status: 'Aligned',
          detail:
              'Props, edge protection, and work area housekeeping appear orderly.',
        ),
        AiVisualCheckPoint(
          title: '4. Defect & Finish Completeness Check',
          status: hasFlaggedIssue ? 'Review Suggested' : 'Aligned',
          detail: hasFlaggedIssue
              ? 'One or more tasks have flagged issues requiring rectification.'
              : 'No obvious visual anomalies flagged; Owner inspection still required.',
        ),
      ],
    );
  }
}
