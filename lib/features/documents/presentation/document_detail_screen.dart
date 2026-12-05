import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/formatting/formatters.dart';
import '../../../core/state/session_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/document.dart';
import '../../../data/models/enums.dart';
import '../../../shared/widgets/document_preview_sheet.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/state_views.dart';
import '../../../shared/widgets/status_pill.dart';
import '../application/document_provider.dart';

/// `OWN-SCR-022` — Document Detail, Preview & Revision Acknowledgment
/// (`/project/:id/documents/:docId`).
class DocumentDetailScreen extends ConsumerStatefulWidget {
  const DocumentDetailScreen({
    super.key,
    required this.projectId,
    required this.documentId,
  });

  final String projectId;
  final String documentId;

  @override
  ConsumerState<DocumentDetailScreen> createState() =>
      _DocumentDetailScreenState();
}

class _DocumentDetailScreenState extends ConsumerState<DocumentDetailScreen> {
  final TextEditingController _commentController = TextEditingController();
  String? _selectedRevisionId;
  bool _isMutating = false;

  DocumentQuery get _query =>
      (projectId: widget.projectId, documentId: widget.documentId);

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  String _categoryLabel(DocumentCategory category) {
    return switch (category) {
      DocumentCategory.architectural => 'Architectural',
      DocumentCategory.structural => 'Structural',
      DocumentCategory.qsBoq => 'QS / BOQ',
      DocumentCategory.mep => 'MEP',
      DocumentCategory.contracts => 'Contracts',
      DocumentCategory.agreement => 'Agreement',
    };
  }

  Future<void> _acknowledgeRevision(DocumentRevision revision) async {
    setState(() => _isMutating = true);
    try {
      await ref
          .read(documentActionsProvider.notifier)
          .acknowledgeRevision(
            projectId: widget.projectId,
            documentId: widget.documentId,
            revisionId: revision.id,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Acknowledged ${revision.revision} (${revision.fileName}).'),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => _isMutating = false);
    }
  }

  Future<void> _submitComment(DocumentRevision revision) async {
    final text = _commentController.text.trim();
    if (text.isEmpty) return;
    final ownerName = ref.read(sessionProvider).user?.name ?? 'Project Owner';
    setState(() => _isMutating = true);
    try {
      await ref
          .read(documentActionsProvider.notifier)
          .addComment(
            projectId: widget.projectId,
            documentId: widget.documentId,
            revision: revision.revision,
            authorName: ownerName,
            text: text,
          );
      _commentController.clear();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => _isMutating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final docAsync = ref.watch(documentDetailProvider(_query));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Document Detail'),
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
      ),
      body: docAsync.when(
        loading: () =>
            const LoadingStateView(message: 'Loading controlled document...'),
        error: (err, _) => ErrorStateView(
          message: err.toString(),
          onRetry: () => ref.invalidate(documentDetailProvider(_query)),
        ),
        data: (document) {
          if (document == null || document.revisions.isEmpty) {
            return const EmptyStateView(
              icon: Icons.description_outlined,
              title: 'Document not available',
              message:
                  'No published revisions are currently available for this document.',
            );
          }

          final activeRevision = document.revisions.firstWhere(
            (r) => r.id == _selectedRevisionId,
            orElse: () => document.revisions.last,
          );

          return ListView(
            padding: const EdgeInsets.all(AppTokens.space16),
            children: [
              _DocumentMetadataCard(
                document: document,
                categoryLabel: _categoryLabel(document.category),
                revision: activeRevision,
                onPreview: () => showDocumentPreviewSheet(
                  context,
                  title: activeRevision.fileName,
                  type: 'document',
                  path: activeRevision.fileUrl,
                  subtitle:
                      '${_categoryLabel(document.category)} · ${activeRevision.revision}',
                ),
                onDownload: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Prepared ${activeRevision.fileName} for download.',
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: AppTokens.space12),
              _RevisionAcknowledgmentCard(
                revision: activeRevision,
                isMutating: _isMutating,
                onAcknowledge: () => _acknowledgeRevision(activeRevision),
              ),
              if (document.revisions.length > 1) ...[
                const SizedBox(height: AppTokens.space20),
                const SectionHeader(
                  title: 'Published Revision History',
                  subtitle: 'Select a revision to inspect its metadata and status',
                ),
                const SizedBox(height: AppTokens.space8),
                ...document.revisions.reversed.map((rev) {
                  final isSelected = rev.id == activeRevision.id;
                  return Card(
                    color: isSelected
                        ? AppColors.primaryLight.withValues(alpha: 0.45)
                        : AppColors.surface,
                    margin: const EdgeInsets.only(bottom: AppTokens.space8),
                    child: ListTile(
                      onTap: () => setState(() => _selectedRevisionId = rev.id),
                      title: Text(
                        '${rev.revision} · ${rev.fileName}',
                        style: AppTypography.primaryBody.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(
                        'Published ${DateFormatter.formatDate(rev.uploadedAt)} by ${rev.uploadedByName}',
                        style: AppTypography.caption,
                      ),
                      trailing: rev.isSuperseded
                          ? const StatusPill(
                              label: 'Superseded',
                              foregroundColor: AppColors.textSecondary,
                              backgroundColor: AppColors.neutralLight,
                            )
                          : (rev.isAcknowledgedByOwner
                                ? const StatusPill(
                                    label: 'Acknowledged',
                                    foregroundColor: AppColors.successBadgeText,
                                    backgroundColor: AppColors.successLight,
                                  )
                                : const StatusPill(
                                    label: 'Latest',
                                    foregroundColor: AppColors.primaryDark,
                                    backgroundColor: AppColors.primaryLight,
                                  )),
                    ),
                  );
                }),
              ],
              const SizedBox(height: AppTokens.space20),
              SectionHeader(
                title: 'Sheet Clarification Notes',
                subtitle: '${document.comments.length} note(s) on this drawing',
              ),
              const SizedBox(height: AppTokens.space8),
              if (document.comments.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(AppTokens.space16),
                    child: Text(
                      'No clarification notes yet. Ask your contractor PM about any drawing detail below.',
                      style: AppTypography.secondaryBody,
                    ),
                  ),
                )
              else
                ...document.comments.map(
                  (comment) => Card(
                    margin: const EdgeInsets.only(bottom: AppTokens.space8),
                    child: Padding(
                      padding: const EdgeInsets.all(AppTokens.space12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '${comment.authorName} (${comment.revision})',
                                style: AppTypography.badge.copyWith(
                                  color: AppColors.navy,
                                ),
                              ),
                              Text(
                                DateFormatter.formatShortDate(comment.timestamp),
                                style: AppTypography.micro,
                              ),
                            ],
                          ),
                          const SizedBox(height: AppTokens.space4),
                          Text(
                            comment.text,
                            style: AppTypography.secondaryBody,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: AppTokens.space12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      key: const Key('document_comment_field'),
                      controller: _commentController,
                      decoration: InputDecoration(
                        hintText:
                            'Add note on ${activeRevision.revision}...',
                      ),
                    ),
                  ),
                  const SizedBox(width: AppTokens.space8),
                  ElevatedButton(
                    key: const Key('document_comment_send_button'),
                    onPressed: _isMutating
                        ? null
                        : () => _submitComment(activeRevision),
                    child: const Text('Send'),
                  ),
                ],
              ),
              const SizedBox(height: AppTokens.space24),
            ],
          );
        },
      ),
    );
  }
}

class _DocumentMetadataCard extends StatelessWidget {
  const _DocumentMetadataCard({
    required this.document,
    required this.categoryLabel,
    required this.revision,
    required this.onPreview,
    required this.onDownload,
  });

  final ProjectDocument document;
  final String categoryLabel;
  final DocumentRevision revision;
  final VoidCallback onPreview;
  final VoidCallback onDownload;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.space16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: AppTokens.space8,
              runSpacing: AppTokens.space8,
              children: [
                StatusPill(
                  label: categoryLabel,
                  foregroundColor: AppColors.info,
                  backgroundColor: AppColors.infoLight,
                ),
                StatusPill(
                  label: revision.revision,
                  foregroundColor: AppColors.navy,
                  backgroundColor: AppColors.neutralLight,
                ),
              ],
            ),
            const SizedBox(height: AppTokens.space12),
            Text(document.title, style: AppTypography.sectionHeading),
            const SizedBox(height: AppTokens.space8),
            Text(
              'File: ${revision.fileName}\n'
              'Published: ${DateFormatter.formatDateTime(revision.uploadedAt)} by ${revision.uploadedByName}',
              style: AppTypography.caption,
            ),
            if (revision.techReviewerName != null) ...[
              const SizedBox(height: AppTokens.space4),
              Text(
                'Technical Review: ${revision.techReviewerName} · ${revision.techReviewOutcome ?? 'Verified'}',
                style: AppTypography.caption.copyWith(
                  color: AppColors.successBadgeText,
                ),
              ),
            ],
            const SizedBox(height: AppTokens.space16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    key: const Key('document_preview_button'),
                    onPressed: onPreview,
                    icon: const Icon(Icons.visibility_outlined, size: 18),
                    label: const Text('Preview'),
                  ),
                ),
                const SizedBox(width: AppTokens.space8),
                Expanded(
                  child: OutlinedButton.icon(
                    key: const Key('document_download_button'),
                    onPressed: onDownload,
                    icon: const Icon(Icons.download_outlined, size: 18),
                    label: const Text('Download'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _RevisionAcknowledgmentCard extends StatelessWidget {
  const _RevisionAcknowledgmentCard({
    required this.revision,
    required this.isMutating,
    required this.onAcknowledge,
  });

  final DocumentRevision revision;
  final bool isMutating;
  final VoidCallback onAcknowledge;

  @override
  Widget build(BuildContext context) {
    if (revision.isAcknowledgedByOwner) {
      return Card(
        color: AppColors.successLight,
        child: Padding(
          padding: const EdgeInsets.all(AppTokens.space16),
          child: Row(
            children: [
              const Icon(
                Icons.verified_rounded,
                color: AppColors.successBadgeText,
              ),
              const SizedBox(width: AppTokens.space12),
              Expanded(
                child: Text(
                  '${revision.revision} acknowledged by Owner'
                  '${revision.acknowledgedAt != null ? ' on ${DateFormatter.formatDateTime(revision.acknowledgedAt!)}' : ''}.',
                  style: AppTypography.secondaryBody.copyWith(
                    color: AppColors.successBadgeText,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (!revision.requiresAcknowledgement || revision.isSuperseded) {
      return const SizedBox.shrink();
    }

    return Card(
      color: AppColors.warningLight,
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.space16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Owner Revision Acknowledgement Required',
              style: AppTypography.cardTitle.copyWith(color: AppColors.navy),
            ),
            const SizedBox(height: AppTokens.space4),
            Text(
              'Confirm that you have reviewed exact revision ${revision.revision} before site teams proceed.',
              style: AppTypography.secondaryBody,
            ),
            const SizedBox(height: AppTokens.space12),
            ElevatedButton.icon(
              key: const Key('document_acknowledge_button'),
              onPressed: isMutating ? null : onAcknowledge,
              icon: const Icon(Icons.check_circle_outline_rounded),
              label: Text('Acknowledge ${revision.revision}'),
            ),
          ],
        ),
      ),
    );
  }
}
