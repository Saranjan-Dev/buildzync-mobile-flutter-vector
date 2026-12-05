import '../../core/money/money.dart';
import '../../core/network/api_client.dart';
import '../models/ai_models.dart';
import 'owner_ai_service.dart';

/// `.NET` ASP.NET Core AI Gateway implementation of [OwnerAiService] (`OWN-AI-01`..`08`).
final class ApiOwnerAiService implements OwnerAiService {
  ApiOwnerAiService(this._client);

  final ApiClient _client;

  @override
  Future<AiScopeDraftResult> draftScope({
    required String promptHint,
    required String localeCode,
    bool fromVoice = false,
  }) {
    return _client.post<AiScopeDraftResult>(
      '/owner/ai/scope-draft',
      data: {
        'text': promptHint.trim(),
        'locale': localeCode,
        'fromVoice': fromVoice,
      },
      parser: (data) =>
          AiScopeDraftResult.fromJson(data as Map<String, dynamic>),
    );
  }

  @override
  Future<AiBudgetSanityResult> checkBudgetSanity({
    required String district,
    required String category,
    required String sizeDescription,
    required Money ownerBudget,
  }) {
    return _client.post<AiBudgetSanityResult>(
      '/owner/ai/budget-sanity',
      data: {
        'district': district,
        'category': category,
        'sizeDescription': sizeDescription,
        'ownerBudgetMinorUnits': ownerBudget.toJson(),
      },
      parser: (data) =>
          AiBudgetSanityResult.fromJson(data as Map<String, dynamic>),
    );
  }

  @override
  Future<AiQuotationComparisonResult> compareQuotations({
    required String projectId,
    required List<String> quotationIds,
  }) {
    return _client.post<AiQuotationComparisonResult>(
      '/owner/projects/$projectId/ai/compare-quotations',
      data: {'quotationVersionIds': quotationIds},
      parser: (data) =>
          AiQuotationComparisonResult.fromJson(data as Map<String, dynamic>),
    );
  }

  @override
  Future<AiBoqRiskResult> analyzeBoqRisks({required String quotationId}) {
    return _client.post<AiBoqRiskResult>(
      '/owner/quotations/$quotationId/ai/boq-risks',
      data: {'quotationVersionId': quotationId},
      parser: (data) => AiBoqRiskResult.fromJson(data as Map<String, dynamic>),
    );
  }

  @override
  Future<AiAgreementExplanationResult> explainAgreement({
    required String agreementId,
  }) {
    return _client.post<AiAgreementExplanationResult>(
      '/owner/agreements/$agreementId/ai/explain',
      parser: (data) =>
          AiAgreementExplanationResult.fromJson(data as Map<String, dynamic>),
    );
  }

  @override
  Future<AiChatTranslationResult> translateOrFormalizeMessage({
    required String projectId,
    required String text,
    required String targetLocale,
    bool formalize = false,
  }) {
    return _client.post<AiChatTranslationResult>(
      '/projects/$projectId/chat/threads/default/ai/translate',
      data: {
        'text': text,
        'targetLocale': targetLocale,
        'formalize': formalize,
      },
      parser: (data) =>
          AiChatTranslationResult.fromJson(data as Map<String, dynamic>),
    );
  }

  @override
  Future<AiVisualPrecheckResult> runVisualMilestonePrecheck({
    required String projectId,
    required String milestoneId,
  }) {
    return _client.post<AiVisualPrecheckResult>(
      '/owner/projects/$projectId/milestones/$milestoneId/ai/visual-precheck',
      data: {'milestoneId': milestoneId},
      parser: (data) =>
          AiVisualPrecheckResult.fromJson(data as Map<String, dynamic>),
    );
  }
}
