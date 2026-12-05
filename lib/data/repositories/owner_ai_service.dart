import '../../core/money/money.dart';
import '../models/ai_models.dart';

/// Contract for backend-mediated Owner Pre-Award & Execution AI endpoints
/// (`OWN-AI-01`..`08` from `Owner_AI_to_UI_API_Matrix.csv`).
///
/// All responses are strictly advisory / draft previews and require explicit
/// human confirmation before mutating domain state.
abstract interface class OwnerAiService {
  /// `OWN-AI-02` — `POST /v1/owner/ai/scope-draft`
  Future<AiScopeDraftResult> draftScope({
    required String promptHint,
    required String localeCode,
    bool fromVoice = false,
  });

  /// `OWN-AI-03` — `POST /v1/owner/ai/budget-sanity`
  Future<AiBudgetSanityResult> checkBudgetSanity({
    required String district,
    required String category,
    required String sizeDescription,
    required Money ownerBudget,
  });

  /// `OWN-AI-04` — `POST /v1/owner/projects/{projectId}/ai/compare-quotations`
  Future<AiQuotationComparisonResult> compareQuotations({
    required String projectId,
    required List<String> quotationIds,
  });

  /// `OWN-AI-05` — `POST /v1/owner/quotations/{quotationId}/ai/boq-risks`
  Future<AiBoqRiskResult> analyzeBoqRisks({
    required String quotationId,
  });

  /// `OWN-AI-06` — `POST /v1/owner/agreements/{agreementId}/ai/explain`
  Future<AiAgreementExplanationResult> explainAgreement({
    required String agreementId,
  });

  /// `OWN-AI-07` — `POST /v1/projects/{projectId}/chat/threads/{threadId}/ai/translate`
  Future<AiChatTranslationResult> translateOrFormalizeMessage({
    required String projectId,
    required String text,
    required String targetLocale,
    bool formalize = false,
    String? threadId,
    String? messageId,
  });

  /// `OWN-AI-08` — `POST /v1/owner/projects/{projectId}/milestones/{milestoneId}/ai/visual-precheck`
  Future<AiVisualPrecheckResult> runVisualMilestonePrecheck({
    required String projectId,
    required String milestoneId,
  });
}
