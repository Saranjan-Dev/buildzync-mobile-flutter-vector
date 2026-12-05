import '../../core/money/money.dart';
import '../../core/network/api_client.dart';
import '../models/ai_models.dart';
import 'owner_ai_service.dart';

/// Live `.NET` ASP.NET Core AI Gateway implementation of [OwnerAiService]
/// (`POST /api/v1/owner/ai/*`, `/owner/projects/{id}/ai/*`, etc.).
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
        'voiceConsentGranted': fromVoice,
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
    final areaSqFt = _parseAreaSqFt(sizeDescription);
    final buildingType = switch (category.trim()) {
      'Eco Villa' || 'Villa' => 'Villa',
      'Commercial' => 'Commercial',
      'Industrial' => 'Industrial',
      'Renovation' => 'Renovation',
      _ => 'Residential',
    };
    final minorUnits = ownerBudget.minorUnits.toInt().clamp(
      1,
      9007199254740991,
    );

    return _client.post<AiBudgetSanityResult>(
      '/owner/ai/budget-sanity',
      data: {
        'district': district.trim().isEmpty ? 'Colombo' : district.trim(),
        'areaSqFt': areaSqFt,
        'buildingType': buildingType,
        'plannedBudgetMinorUnits': minorUnits,
        'finishTier': 'Standard',
        'locale': 'en',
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
      data: const {'locale': 'en'},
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
    String? threadId,
    String? messageId,
  }) async {
    var effectiveThreadId = threadId ?? '';
    if (effectiveThreadId.isEmpty) {
      effectiveThreadId = await _resolveOwnerThreadId(projectId);
    }

    var effectiveMessageId = messageId ?? '';
    if (effectiveMessageId.isEmpty && effectiveThreadId.isNotEmpty) {
      effectiveMessageId = await _resolveLatestMessageId(
        projectId,
        effectiveThreadId,
      );
    }

    if (effectiveThreadId.isEmpty || effectiveMessageId.isEmpty) {
      final trimmed = text.trim();
      return AiChatTranslationResult(
        translatedText: formalize && trimmed.isNotEmpty
            ? 'Dear Project Manager, regarding the project update: $trimmed. Please confirm next steps in the workspace.'
            : trimmed,
        targetLocale: targetLocale,
        isFormalized: formalize,
      );
    }

    return _client.post<AiChatTranslationResult>(
      '/projects/$projectId/chat/threads/$effectiveThreadId/ai/translate',
      data: {
        'messageId': effectiveMessageId,
        'targetLocale': targetLocale,
        'formalize': formalize,
        'userConsentGranted': true,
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
      data: const <String, dynamic>{},
      parser: (data) =>
          AiVisualPrecheckResult.fromJson(data as Map<String, dynamic>),
    );
  }

  int _parseAreaSqFt(String sizeDescription) {
    final digitsOnly = sizeDescription.replaceAll(',', '');
    final match = RegExp(r'\d+').firstMatch(digitsOnly);
    if (match == null) return 1500;
    final parsed = int.tryParse(match.group(0) ?? '');
    if (parsed == null) return 1500;
    return parsed.clamp(100, 1000000);
  }

  Future<String> _resolveOwnerThreadId(String projectId) async {
    try {
      final threads = await _client.get<List<Map<String, dynamic>>>(
        '/projects/$projectId/chat/threads',
        parser: (data) {
          final rawList = data is List
              ? data
              : (data is Map<String, dynamic>
                    ? data['items'] as List<dynamic>? ?? const []
                    : const []);
          return rawList
              .whereType<Map<String, dynamic>>()
              .toList(growable: false);
        },
      );
      if (threads.isEmpty) return '';
      final ownerThread = threads.firstWhere(
        (t) => t['channelType']?.toString() == 'OwnerContractor',
        orElse: () => threads.first,
      );
      return ownerThread['id'] as String? ?? '';
    } catch (_) {
      return '';
    }
  }

  Future<String> _resolveLatestMessageId(
    String projectId,
    String threadId,
  ) async {
    try {
      final messages = await _client.get<List<Map<String, dynamic>>>(
        '/projects/$projectId/chat/threads/$threadId/messages',
        parser: (data) {
          final rawList = data is List
              ? data
              : (data is Map<String, dynamic>
                    ? data['items'] as List<dynamic>? ?? const []
                    : const []);
          return rawList
              .whereType<Map<String, dynamic>>()
              .toList(growable: false);
        },
      );
      if (messages.isEmpty) return '';
      return messages.last['id'] as String? ?? '';
    } catch (_) {
      return '';
    }
  }
}
