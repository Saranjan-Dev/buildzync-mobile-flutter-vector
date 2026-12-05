import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/formatting/formatters.dart';
import '../../core/money/money.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/ai_models.dart';
import '../../data/repositories/repository_providers.dart';

typedef BudgetSanityQuery = ({
  String district,
  String category,
  String sizeDescription,
  BigInt budgetMinorUnits,
});

final _budgetSanityProvider =
    FutureProvider.autoDispose.family<AiBudgetSanityResult, BudgetSanityQuery>((
      ref,
      query,
    ) {
      return ref
          .watch(ownerAiServiceProvider)
          .checkBudgetSanity(
            district: query.district,
            category: query.category,
            sizeDescription: query.sizeDescription,
            ownerBudget: Money(query.budgetMinorUnits),
          );
    });

final _boqRisksProvider =
    FutureProvider.autoDispose.family<AiBoqRiskResult, String>((
      ref,
      quotationId,
    ) {
      return ref
          .watch(ownerAiServiceProvider)
          .analyzeBoqRisks(quotationId: quotationId);
    });

final _agreementExplainerProvider = FutureProvider.autoDispose
    .family<AiAgreementExplanationResult, String>((ref, agreementId) {
      return ref
          .watch(ownerAiServiceProvider)
          .explainAgreement(agreementId: agreementId);
    });

/// `OWN-AI-02` — Trilingual Scope Writer button & modal sheet.
/// Inserts an editable AI scope draft via [onApplyScope]; never auto-saves.
class AiScopeWriterButton extends ConsumerWidget {
  const AiScopeWriterButton({
    super.key,
    required this.onApplyScope,
    this.initialHint = '',
    this.buttonKey,
  });

  final ValueChanged<String> onApplyScope;
  final String initialHint;
  final Key? buttonKey;

  Future<void> _openScopeSheet(BuildContext context, WidgetRef ref) async {
    final hintController = TextEditingController(text: initialHint);
    var selectedLocale = 'en';
    var fromVoice = false;
    var isGenerating = false;
    String? errorMsg;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppTokens.radiusCard),
        ),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (sheetContext, setModalState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                AppTokens.space20,
                AppTokens.space20,
                AppTokens.space20,
                MediaQuery.of(sheetContext).viewInsets.bottom +
                    AppTokens.space24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.auto_awesome_rounded,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: AppTokens.space8),
                      Expanded(
                        child: Text(
                          'AI Scope Writer (EN / தமிழ் / සිංහල)',
                          style: AppTypography.sectionHeading,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppTokens.space8),
                  const Text(
                    'Describe your requirements or simulate voice intake.',
                    style: AppTypography.caption,
                  ),
                  const SizedBox(height: AppTokens.space12),
                  Wrap(
                    spacing: AppTokens.space8,
                    children: const [
                      ('en', 'English'),
                      ('ta', 'தமிழ்'),
                      ('si', 'සිංහල'),
                    ].map((entry) {
                      return ChoiceChip(
                        label: Text(entry.$2),
                        selected: selectedLocale == entry.$1,
                        selectedColor: AppColors.primaryLight,
                        onSelected: isGenerating
                            ? null
                            : (_) =>
                                  setModalState(() => selectedLocale = entry.$1),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: AppTokens.space8),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    value: fromVoice,
                    activeThumbColor: AppColors.primary,
                    title: const Text(
                      'Include Voice Dictation Consent',
                      style: AppTypography.secondaryBody,
                    ),
                    subtitle: const Text(
                      'Audio notes are transcribed to an editable English brief.',
                      style: AppTypography.micro,
                    ),
                    onChanged: isGenerating
                        ? null
                        : (v) => setModalState(() => fromVoice = v),
                  ),
                  const SizedBox(height: AppTokens.space8),
                  TextField(
                    key: const Key('ai_scope_hint_field'),
                    controller: hintController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Project Requirements / Voice Notes',
                      hintText:
                          'e.g., 2,600 sq ft two-storey house, 4 bedrooms, solar-ready roof',
                    ),
                  ),
                  if (errorMsg != null) ...[
                    const SizedBox(height: AppTokens.space8),
                    Text(
                      errorMsg!,
                      style: AppTypography.caption.copyWith(
                        color: AppColors.error,
                      ),
                    ),
                  ],
                  const SizedBox(height: AppTokens.space16),
                  ElevatedButton.icon(
                    key: const Key('ai_scope_generate_button'),
                    onPressed: isGenerating
                        ? null
                        : () async {
                            setModalState(() {
                              isGenerating = true;
                              errorMsg = null;
                            });
                            try {
                              final result = await ref
                                  .read(ownerAiServiceProvider)
                                  .draftScope(
                                    promptHint: hintController.text,
                                    localeCode: selectedLocale,
                                    fromVoice: fromVoice,
                                  );
                              if (!sheetContext.mounted) return;
                              onApplyScope(result.structuredScope);
                              Navigator.of(sheetContext).pop();
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(result.advisoryNote)),
                                );
                              }
                            } catch (e) {
                              if (!sheetContext.mounted) return;
                              setModalState(() {
                                errorMsg = e.toString();
                                isGenerating = false;
                              });
                            }
                          },
                    icon: isGenerating
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.edit_note_rounded, size: 18),
                    label: Text(
                      isGenerating
                          ? 'Generating Draft...'
                          : 'Insert Editable Scope Draft',
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
    hintController.dispose();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return TextButton.icon(
      key: buttonKey,
      onPressed: () => _openScopeSheet(context, ref),
      icon: const Icon(Icons.auto_awesome_rounded, size: 16),
      label: const Text('AI Draft'),
    );
  }
}

/// `OWN-AI-03` — Advisory Sri Lankan LKR/sq ft Budget Sanity Check card.
class AiBudgetSanityCard extends ConsumerWidget {
  const AiBudgetSanityCard({
    super.key,
    required this.district,
    required this.category,
    required this.sizeDescription,
    required this.ownerBudget,
  });

  final String district;
  final String category;
  final String sizeDescription;
  final Money ownerBudget;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final query = (
      district: district,
      category: category,
      sizeDescription: sizeDescription,
      budgetMinorUnits: ownerBudget.minorUnits,
    );
    final sanityAsync = ref.watch(_budgetSanityProvider(query));

    return Card(
      key: const Key('ai_budget_sanity_card'),
      color: AppColors.infoLight,
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.space16),
        child: sanityAsync.when(
          loading: () => const Row(
            children: [
              SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              SizedBox(width: AppTokens.space12),
              Text(
                'Checking regional LKR/sq ft benchmark...',
                style: AppTypography.secondaryBody,
              ),
            ],
          ),
          error: (err, _) => Text(
            'Budget benchmark unavailable: $err',
            style: AppTypography.caption,
          ),
          data: (result) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.insights_rounded,
                      size: 18,
                      color: AppColors.info,
                    ),
                    const SizedBox(width: AppTokens.space8),
                    Expanded(
                      child: Text(
                        'AI Budget Sanity Check (Advisory)',
                        style: AppTypography.cardTitle.copyWith(
                          color: AppColors.navy,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppTokens.space8,
                        vertical: AppTokens.space4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(AppTokens.radiusFull),
                      ),
                      child: Text(
                        result.statusLabel,
                        style: AppTypography.micro.copyWith(
                          color: AppColors.navy,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppTokens.space8),
                Text(
                  'Typical range (${result.ratePerSqFtLabel}): '
                  '${CurrencyFormatter.formatLkr(result.estimatedMin)} – '
                  '${CurrencyFormatter.formatLkr(result.estimatedMax)}',
                  style: AppTypography.secondaryBody,
                ),
                for (final warning in result.advisoryWarnings) ...[
                  const SizedBox(height: AppTokens.space8),
                  Text(
                    '• $warning',
                    style: AppTypography.caption.copyWith(
                      color: AppColors.navy,
                    ),
                  ),
                ],
                const SizedBox(height: AppTokens.space8),
                Text(result.disclaimer, style: AppTypography.micro),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// `OWN-AI-05` — Read-only BOQ risk flags and one-tap clarification prompts.
class AiQuotationRiskCard extends ConsumerWidget {
  const AiQuotationRiskCard({
    super.key,
    required this.quotationId,
    required this.onSelectSuggestion,
  });

  final String quotationId;
  final ValueChanged<String> onSelectSuggestion;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final riskAsync = ref.watch(_boqRisksProvider(quotationId));

    return riskAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const SizedBox.shrink(),
      data: (result) {
        return Card(
          key: const Key('ai_quotation_risk_card'),
          color: AppColors.infoLight,
          child: Padding(
            padding: const EdgeInsets.all(AppTokens.space16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.analytics_outlined,
                      size: 18,
                      color: AppColors.info,
                    ),
                    const SizedBox(width: AppTokens.space8),
                    Expanded(
                      child: Text(
                        'AI BOQ Risk Review · ${result.riskLevel}',
                        style: AppTypography.cardTitle.copyWith(
                          color: AppColors.navy,
                        ),
                      ),
                    ),
                  ],
                ),
                if (result.flaggedItems.isNotEmpty) ...[
                  const SizedBox(height: AppTokens.space8),
                  for (final flag in result.flaggedItems)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppTokens.space4),
                      child: Text(
                        '• $flag',
                        style: AppTypography.secondaryBody,
                      ),
                    ),
                ],
                if (result.clarificationSuggestions.isNotEmpty) ...[
                  const SizedBox(height: AppTokens.space8),
                  Text(
                    'Tap a suggested clarification to pre-fill (never auto-sends):',
                    style: AppTypography.micro.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: AppTokens.space8),
                  Wrap(
                    spacing: AppTokens.space8,
                    runSpacing: AppTokens.space8,
                    children: result.clarificationSuggestions.map((prompt) {
                      return ActionChip(
                        avatar: const Icon(
                          Icons.chat_bubble_outline_rounded,
                          size: 14,
                        ),
                        label: Text(
                          prompt,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        onPressed: () => onSelectSuggestion(prompt),
                      );
                    }).toList(),
                  ),
                ],
                const SizedBox(height: AppTokens.space8),
                Text(result.disclaimer, style: AppTypography.micro),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// `OWN-AI-06` — Collapsible plain-language Agreement Clause Explainer.
class AiAgreementExplainerCard extends ConsumerStatefulWidget {
  const AiAgreementExplainerCard({
    super.key,
    required this.agreementId,
  });

  final String agreementId;

  @override
  ConsumerState<AiAgreementExplainerCard> createState() =>
      _AiAgreementExplainerCardState();
}

class _AiAgreementExplainerCardState
    extends ConsumerState<AiAgreementExplainerCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final explainAsync = _expanded
        ? ref.watch(_agreementExplainerProvider(widget.agreementId))
        : null;

    return Card(
      key: const Key('ai_agreement_explainer_card'),
      color: AppColors.infoLight,
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.space16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              onTap: () => setState(() => _expanded = !_expanded),
              child: Row(
                children: [
                  const Icon(
                    Icons.auto_awesome_rounded,
                    size: 18,
                    color: AppColors.info,
                  ),
                  const SizedBox(width: AppTokens.space8),
                  Expanded(
                    child: Text(
                      'AI Plain-Language Clause Explainer',
                      style: AppTypography.cardTitle.copyWith(
                        color: AppColors.navy,
                      ),
                    ),
                  ),
                  Icon(
                    _expanded
                        ? Icons.expand_less_rounded
                        : Icons.expand_more_rounded,
                    color: AppColors.navy,
                  ),
                ],
              ),
            ),
            if (!_expanded) ...[
              const SizedBox(height: AppTokens.space4),
              const Text(
                'Expand to review plain-language explanations of key payment, variation, and handover clauses.',
                style: AppTypography.caption,
              ),
            ] else if (explainAsync != null) ...[
              const SizedBox(height: AppTokens.space12),
              explainAsync.when(
                loading: () => const LinearProgressIndicator(),
                error: (err, _) => Text(
                  err.toString(),
                  style: AppTypography.caption,
                ),
                data: (data) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      data.plainLanguageSummary,
                      style: AppTypography.secondaryBody,
                    ),
                    const SizedBox(height: AppTokens.space12),
                    for (final clause in data.keyClauses) ...[
                      Text(
                        clause.clauseRef,
                        style: AppTypography.formLabel.copyWith(
                          color: AppColors.navy,
                        ),
                      ),
                      const SizedBox(height: AppTokens.space4),
                      Text(
                        clause.plainExplanation,
                        style: AppTypography.caption,
                      ),
                      if (clause.attentionNote != null) ...[
                        const SizedBox(height: AppTokens.space4),
                        Text(
                          'Note: ${clause.attentionNote}',
                          style: AppTypography.micro.copyWith(
                            color: AppColors.warning,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                      const SizedBox(height: AppTokens.space8),
                    ],
                    Text(data.disclaimer, style: AppTypography.micro),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
