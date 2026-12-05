import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/formatting/formatters.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/communication.dart';
import '../../../data/models/enums.dart';
import '../../../data/repositories/repository_providers.dart';
import '../../../shared/ai/execution_ai_widgets.dart';
import '../../../shared/widgets/state_views.dart';
import '../../projects/application/projects_provider.dart';
import '../application/message_provider.dart';

/// `OWN-SCR-030` — Project Messages (Confirmation-Gated Owner–Contractor Thread)
/// (`/project/:id/actions/messages`).
class ProjectMessagesScreen extends ConsumerStatefulWidget {
  const ProjectMessagesScreen({super.key, required this.projectId});

  final String projectId;

  @override
  ConsumerState<ProjectMessagesScreen> createState() =>
      _ProjectMessagesScreenState();
}

class _ProjectMessagesScreenState extends ConsumerState<ProjectMessagesScreen> {
  final _msgController = TextEditingController();
  final _scrollController = ScrollController();
  String _selectedReadLang = 'original';
  final Map<String, String> _translations = {};
  bool _isSending = false;
  bool _isFormalizing = false;

  @override
  void dispose() {
    _msgController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _onLanguageChanged(
    String lang,
    List<ChatMessage> messages,
  ) async {
    setState(() => _selectedReadLang = lang);
    if (lang == 'original') return;

    final ai = ref.read(ownerAiServiceProvider);
    for (final msg in messages) {
      final cacheKey = '${msg.id}_$lang';
      if (_translations.containsKey(cacheKey)) continue;
      final res = await ai.translateOrFormalizeMessage(
        projectId: widget.projectId,
        text: msg.text,
        targetLocale: lang,
        formalize: false,
        threadId: msg.threadId,
        messageId: msg.id,
      );
      if (!mounted) return;
      setState(() => _translations[cacheKey] = res.translatedText);
    }
  }

  Future<void> _formalizeCurrentText() async {
    final raw = _msgController.text.trim();
    if (raw.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Type a draft message first to formalize it.'),
        ),
      );
      return;
    }
    setState(() => _isFormalizing = true);
    try {
      final res = await ref
          .read(ownerAiServiceProvider)
          .translateOrFormalizeMessage(
            projectId: widget.projectId,
            text: raw,
            targetLocale: 'en',
            formalize: true,
          );
      if (!mounted) return;
      setState(() => _msgController.text = res.translatedText);
    } finally {
      if (mounted) setState(() => _isFormalizing = false);
    }
  }

  Future<void> _sendMessage() async {
    final text = _msgController.text.trim();
    if (text.isEmpty) return;

    setState(() => _isSending = true);
    try {
      await ref
          .read(messageActionsProvider.notifier)
          .sendMessage(projectId: widget.projectId, text: text);
      if (!mounted) return;
      _msgController.clear();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrollController.hasClients) {
          _scrollController.jumpTo(
            _scrollController.position.maxScrollExtent,
          );
        }
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final project =
        ref.watch(projectDetailProvider(widget.projectId)).valueOrNull;
    final messagesAsync = ref.watch(projectMessagesProvider(widget.projectId));

    final isConfirmed =
        project == null ||
        project.status == ProjectStatus.active ||
        project.status == ProjectStatus.onHold ||
        project.status == ProjectStatus.completed ||
        project.status == ProjectStatus.handedOver;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Project Messages')),
      body: Column(
        children: [
          if (!isConfirmed)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppTokens.space12),
              color: AppColors.warningLight,
              child: const Row(
                children: [
                  Icon(Icons.lock_outline_rounded, color: AppColors.warning),
                  SizedBox(width: AppTokens.space8),
                  Expanded(
                    child: Text(
                      'Direct project messaging unlocks once both Owner and Contractor confirm the Contract Agreement.',
                      style: AppTypography.caption,
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: messagesAsync.when(
              loading: () =>
                  const LoadingStateView(message: 'Loading project chat...'),
              error: (err, _) => ErrorStateView(
                message: err.toString(),
                onRetry: () =>
                    ref.invalidate(projectMessagesProvider(widget.projectId)),
              ),
              data: (messages) {
                return Column(
                  children: [
                    AiChatLanguageFilterBar(
                      selectedLanguage: _selectedReadLang,
                      onLanguageSelected: (lang) =>
                          _onLanguageChanged(lang, messages),
                    ),
                    Expanded(
                      child: messages.isEmpty
                          ? const EmptyStateView(
                              icon: Icons.forum_outlined,
                              title: 'No project messages yet',
                              message:
                                  'Send a note or use Voice / AI Formalize below to coordinate with your Contractor PM.',
                            )
                          : ListView.builder(
                              controller: _scrollController,
                              padding: const EdgeInsets.all(AppTokens.space16),
                              itemCount: messages.length,
                              itemBuilder: (context, index) {
                                final msg = messages[index];
                                final isOwner = msg.senderRole == 'Owner';
                                final translated = _selectedReadLang == 'original'
                                    ? null
                                    : _translations['${msg.id}_$_selectedReadLang'];
                                return _ChatBubble(
                                  message: msg,
                                  isOwner: isOwner,
                                  translatedPreview: translated,
                                );
                              },
                            ),
                    ),
                  ],
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AiChatComposeTools(
                  projectId: widget.projectId,
                  isLocked: !isConfirmed,
                  isBusy: _isSending || _isFormalizing,
                  onVoiceDraft: (draft) =>
                      setState(() => _msgController.text = draft),
                  onFormalizeCurrentText: _formalizeCurrentText,
                ),
                Container(
                  padding: const EdgeInsets.fromLTRB(
                    AppTokens.space12,
                    AppTokens.space8,
                    AppTokens.space12,
                    AppTokens.space12,
                  ),
                  decoration: const BoxDecoration(
                    color: AppColors.surface,
                    border: Border(top: BorderSide(color: AppColors.cardBorder)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          key: const Key('project_message_input_field'),
                          controller: _msgController,
                          enabled: isConfirmed && !_isSending,
                          minLines: 1,
                          maxLines: 4,
                          decoration: const InputDecoration(
                            hintText: 'Message your Contractor PM...',
                          ),
                        ),
                      ),
                      const SizedBox(width: AppTokens.space8),
                      IconButton.filled(
                        key: const Key('project_message_send_button'),
                        style: IconButton.styleFrom(
                          backgroundColor: AppColors.primary,
                        ),
                        onPressed:
                            (!isConfirmed || _isSending) ? null : _sendMessage,
                        icon: const Icon(Icons.send_rounded),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ChatBubble extends StatelessWidget {
  const _ChatBubble({
    required this.message,
    required this.isOwner,
    this.translatedPreview,
  });

  final ChatMessage message;
  final bool isOwner;
  final String? translatedPreview;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isOwner ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 320),
        margin: const EdgeInsets.only(bottom: AppTokens.space12),
        padding: const EdgeInsets.all(AppTokens.space12),
        decoration: BoxDecoration(
          color: isOwner ? AppColors.primaryLight : AppColors.surface,
          borderRadius: BorderRadius.circular(AppTokens.radiusCard),
          border: Border.all(
            color: isOwner
                ? AppColors.primary.withValues(alpha: 0.3)
                : AppColors.cardBorder,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    '${message.senderName} · ${message.senderRole}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.micro.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.navy,
                    ),
                  ),
                ),
                const SizedBox(width: AppTokens.space8),
                Text(
                  DateFormatter.formatShortDate(message.timestamp),
                  style: AppTypography.micro,
                ),
              ],
            ),
            const SizedBox(height: AppTokens.space4),
            Text(message.text, style: AppTypography.primaryBody),
            if (translatedPreview != null) ...[
              const SizedBox(height: AppTokens.space8),
              Container(
                padding: const EdgeInsets.all(AppTokens.space8),
                decoration: BoxDecoration(
                  color: AppColors.infoLight,
                  borderRadius: BorderRadius.circular(AppTokens.radiusInput),
                ),
                child: Text(
                  translatedPreview!,
                  style: AppTypography.caption.copyWith(color: AppColors.navy),
                ),
              ),
            ],
            if (message.attachmentName != null) ...[
              const SizedBox(height: AppTokens.space8),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.attach_file_rounded,
                    size: 14,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: AppTokens.space4),
                  Flexible(
                    child: Text(
                      message.attachmentName!,
                      style: AppTypography.micro.copyWith(
                        color: AppColors.primaryDark,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
