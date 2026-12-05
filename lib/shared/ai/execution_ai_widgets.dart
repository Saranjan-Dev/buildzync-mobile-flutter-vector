import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../data/models/ai_models.dart';
import '../../data/repositories/repository_providers.dart';
import '../widgets/status_pill.dart';

typedef MilestonePrecheckQuery = ({String projectId, String milestoneId});

final _visualPrecheckProvider = FutureProvider.autoDispose
    .family<AiVisualPrecheckResult, MilestonePrecheckQuery>((ref, query) {
      return ref
          .watch(ownerAiServiceProvider)
          .runVisualMilestonePrecheck(
            projectId: query.projectId,
            milestoneId: query.milestoneId,
          );
    });

/// `OWN-AI-07` — Read-language filter pills for Project Messages (`Original`/`EN`/`தமிழ்`/`සිංහල`).
class AiChatLanguageFilterBar extends StatelessWidget {
  const AiChatLanguageFilterBar({
    super.key,
    required this.selectedLanguage,
    required this.onLanguageSelected,
  });

  final String selectedLanguage;
  final ValueChanged<String> onLanguageSelected;

  static const List<(String code, String label)> _languages = [
    ('original', 'Original'),
    ('en', 'EN'),
    ('ta', 'தமிழ்'),
    ('si', 'සිංහල'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppTokens.space16,
        vertical: AppTokens.space8,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.cardBorder)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            const Icon(
              Icons.translate_rounded,
              size: 16,
              color: AppColors.textSecondary,
            ),
            const SizedBox(width: AppTokens.space8),
            const Text('Read in:', style: AppTypography.caption),
            const SizedBox(width: AppTokens.space8),
            for (final lang in _languages) ...[
              ChoiceChip(
                key: Key('chat_lang_${lang.$1}'),
                label: Text(lang.$2),
                selected: selectedLanguage == lang.$1,
                selectedColor: AppColors.primaryLight,
                visualDensity: VisualDensity.compact,
                onSelected: (_) => onLanguageSelected(lang.$1),
              ),
              const SizedBox(width: AppTokens.space8),
            ],
          ],
        ),
      ),
    );
  }
}

/// `OWN-AI-07` — Trilingual voice intake sheet for Project Messages.
/// Populates the draft composer; Owner must manually tap Send.
Future<void> showOwnerChatVoiceSheet({
  required BuildContext context,
  required WidgetRef ref,
  required String projectId,
  required ValueChanged<String> onInsertDraft,
}) async {
  final noteController = TextEditingController();
  var selectedLocale = 'ta';
  var isProcessing = false;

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
              MediaQuery.of(sheetContext).viewInsets.bottom + AppTokens.space24,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Icon(Icons.mic_rounded, color: AppColors.primary),
                    const SizedBox(width: AppTokens.space8),
                    Text(
                      'Voice Note to English Draft',
                      style: AppTypography.sectionHeading,
                    ),
                  ],
                ),
                const SizedBox(height: AppTokens.space8),
                const Text(
                  'Speak or enter notes in English, தமிழ், or සිංහල. AI prepares a formal English draft for your review before sending.',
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
                      onSelected: isProcessing
                          ? null
                          : (_) =>
                                setModalState(() => selectedLocale = entry.$1),
                    );
                  }).toList(),
                ),
                const SizedBox(height: AppTokens.space12),
                TextField(
                  key: const Key('chat_voice_input_field'),
                  controller: noteController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Dictated / Quick Note',
                    hintText: 'e.g., Please confirm waterproofing test time tomorrow.',
                  ),
                ),
                const SizedBox(height: AppTokens.space16),
                ElevatedButton.icon(
                  key: const Key('chat_voice_insert_button'),
                  onPressed: isProcessing
                      ? null
                      : () async {
                          final raw = noteController.text.trim();
                          if (raw.isEmpty) return;
                          setModalState(() => isProcessing = true);
                          try {
                            final result = await ref
                                .read(ownerAiServiceProvider)
                                .translateOrFormalizeMessage(
                                  projectId: projectId,
                                  text: raw,
                                  targetLocale: 'en',
                                  formalize: true,
                                );
                            if (!sheetContext.mounted) return;
                            onInsertDraft(result.translatedText);
                            Navigator.of(sheetContext).pop();
                          } finally {
                            if (sheetContext.mounted) {
                              setModalState(() => isProcessing = false);
                            }
                          }
                        },
                  icon: const Icon(Icons.edit_note_rounded, size: 18),
                  label: Text(
                    isProcessing
                        ? 'Preparing Draft...'
                        : 'Populate Formal EN Draft',
                  ),
                ),
              ],
            ),
          );
        },
      );
    },
  );
  noteController.dispose();
}

/// `OWN-AI-07` — Compose assistant bar (`Voice Note` + `Translate & Formalize EN`).
class AiChatComposeTools extends ConsumerWidget {
  const AiChatComposeTools({
    super.key,
    required this.projectId,
    required this.isLocked,
    required this.isBusy,
    required this.onVoiceDraft,
    required this.onFormalizeCurrentText,
  });

  final String projectId;
  final bool isLocked;
  final bool isBusy;
  final ValueChanged<String> onVoiceDraft;
  final VoidCallback onFormalizeCurrentText;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppTokens.space12,
        vertical: AppTokens.space8,
      ),
      color: AppColors.neutralLight,
      child: Wrap(
        spacing: AppTokens.space8,
        runSpacing: AppTokens.space4,
        children: [
          ActionChip(
            key: const Key('chat_voice_note_button'),
            avatar: const Icon(Icons.mic_none_rounded, size: 16),
            label: const Text('Voice Note'),
            onPressed: (isLocked || isBusy)
                ? null
                : () => showOwnerChatVoiceSheet(
                    context: context,
                    ref: ref,
                    projectId: projectId,
                    onInsertDraft: onVoiceDraft,
                  ),
          ),
          ActionChip(
            key: const Key('chat_formalize_en_button'),
            avatar: const Icon(Icons.auto_fix_high_rounded, size: 16),
            label: const Text('Translate & Formalize EN'),
            onPressed: (isLocked || isBusy) ? null : onFormalizeCurrentText,
          ),
        ],
      ),
    );
  }
}

/// `OWN-AI-08` — Collapsible Advisory AI Visual Milestone Pre-Check card.
/// Shows 4 advisory check points and never auto-accepts tasks or certifies quality.
class AiVisualMilestoneCard extends ConsumerStatefulWidget {
  const AiVisualMilestoneCard({
    super.key,
    required this.projectId,
    required this.milestoneId,
    required this.photoCount,
  });

  final String projectId;
  final String milestoneId;
  final int photoCount;

  @override
  ConsumerState<AiVisualMilestoneCard> createState() =>
      _AiVisualMilestoneCardState();
}

class _AiVisualMilestoneCardState
    extends ConsumerState<AiVisualMilestoneCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final query = (
      projectId: widget.projectId,
      milestoneId: widget.milestoneId,
    );
    final precheckAsync =
        _expanded ? ref.watch(_visualPrecheckProvider(query)) : null;

    return Card(
      key: const Key('ai_visual_milestone_card'),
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
                      'AI Visual Milestone Pre-Check (Advisory)',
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
            const SizedBox(height: AppTokens.space8),
            Text(
              'Reviews ${widget.photoCount} PM-published photo(s) across 4 advisory checks. Tap to ${_expanded ? 'collapse' : 'inspect'}.',
              style: AppTypography.secondaryBody,
            ),
            if (_expanded && precheckAsync != null) ...[
              const SizedBox(height: AppTokens.space12),
              precheckAsync.when(
                loading: () => const LinearProgressIndicator(),
                error: (err, _) =>
                    Text(err.toString(), style: AppTypography.caption),
                data: (result) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: AppTokens.space8,
                        runSpacing: AppTokens.space8,
                        children: [
                          StatusPill(
                            label: 'Photo Readiness: ${result.readinessPercent}%',
                            foregroundColor: AppColors.navy,
                            backgroundColor: AppColors.surface,
                          ),
                          StatusPill(
                            label: result.stageAlignmentLabel,
                            foregroundColor: AppColors.info,
                            backgroundColor: AppColors.surface,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppTokens.space12),
                      for (final point in result.checkPoints) ...[
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              point.status == 'Aligned'
                                  ? Icons.check_circle_outline_rounded
                                  : Icons.info_outline_rounded,
                              size: 16,
                              color: point.status == 'Aligned'
                                  ? AppColors.success
                                  : AppColors.warning,
                            ),
                            const SizedBox(width: AppTokens.space8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${point.title} · ${point.status}',
                                    style: AppTypography.formLabel,
                                  ),
                                  Text(
                                    point.detail,
                                    style: AppTypography.caption,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppTokens.space8),
                      ],
                      Text(result.disclaimer, style: AppTypography.micro),
                    ],
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}
