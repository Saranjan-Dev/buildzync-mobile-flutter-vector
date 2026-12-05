import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_routes.dart';
import '../../../core/formatting/formatters.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/document.dart';
import '../../../data/models/enums.dart';
import '../../../shared/widgets/state_views.dart';
import '../../../shared/widgets/status_pill.dart';
import '../application/workspace_provider.dart';

/// `OWN-SCR-021` — Workspace Tab 2: Drawings & Documents (`/project/:id/workspace?tab=2`).
class DocumentsTabView extends ConsumerStatefulWidget {
  const DocumentsTabView({super.key, required this.projectId});

  final String projectId;

  @override
  ConsumerState<DocumentsTabView> createState() => _DocumentsTabViewState();
}

class _DocumentsTabViewState extends ConsumerState<DocumentsTabView> {
  DocumentCategory? _selectedCategory;

  DocumentFilterQuery get _query =>
      (projectId: widget.projectId, category: _selectedCategory);

  String _categoryLabel(DocumentCategory? category) {
    return switch (category) {
      null => 'All',
      DocumentCategory.architectural => 'Architectural',
      DocumentCategory.structural => 'Structural',
      DocumentCategory.qsBoq => 'QS / BOQ',
      DocumentCategory.mep => 'MEP',
      DocumentCategory.contracts => 'Contracts',
      DocumentCategory.agreement => 'Agreement',
    };
  }

  @override
  Widget build(BuildContext context) {
    final docsAsync = ref.watch(projectDocumentsProvider(_query));

    return Column(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(
            AppTokens.space16,
            AppTokens.space12,
            AppTokens.space16,
            AppTokens.space8,
          ),
          child: Row(
            children: [null, ...DocumentCategory.values].map((category) {
              final selected = _selectedCategory == category;
              return Padding(
                padding: const EdgeInsets.only(right: AppTokens.space8),
                child: FilterChip(
                  key: Key('docs_filter_${category?.name ?? 'all'}'),
                  selected: selected,
                  selectedColor: AppColors.primaryLight,
                  checkmarkColor: AppColors.primaryDark,
                  label: Text(_categoryLabel(category)),
                  onSelected: (_) =>
                      setState(() => _selectedCategory = category),
                ),
              );
            }).toList(),
          ),
        ),
        Expanded(
          child: docsAsync.when(
            loading: () => const LoadingStateView(
              message: 'Loading controlled drawings & documents...',
            ),
            error: (err, _) => ErrorStateView(
              message: err.toString(),
              onRetry: () => ref.invalidate(projectDocumentsProvider(_query)),
            ),
            data: (documents) {
              if (documents.isEmpty) {
                return EmptyStateView(
                  icon: Icons.folder_copy_outlined,
                  title: 'No published documents',
                  message: _selectedCategory == null
                      ? 'PM-verified drawings and controlled project documents will appear here.'
                      : 'No published ${_categoryLabel(_selectedCategory)} documents yet.',
                );
              }

              return RefreshIndicator(
                color: AppColors.primary,
                onRefresh: () async {
                  ref.invalidate(projectDocumentsProvider(_query));
                  await ref.read(projectDocumentsProvider(_query).future);
                },
                child: ListView.builder(
                  padding: const EdgeInsets.all(AppTokens.space16),
                  itemCount: documents.length,
                  itemBuilder: (context, index) => _ControlledDocumentCard(
                    projectId: widget.projectId,
                    document: documents[index],
                    categoryLabel: _categoryLabel(documents[index].category),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _ControlledDocumentCard extends StatelessWidget {
  const _ControlledDocumentCard({
    required this.projectId,
    required this.document,
    required this.categoryLabel,
  });

  final String projectId;
  final ProjectDocument document;
  final String categoryLabel;

  @override
  Widget build(BuildContext context) {
    final latestRev = document.revisions.isNotEmpty
        ? document.revisions.last
        : null;
    final needsAck =
        latestRev != null &&
        latestRev.requiresAcknowledgement &&
        !latestRev.isAcknowledgedByOwner;

    return Card(
      key: Key('document_card_${document.id}'),
      margin: const EdgeInsets.only(bottom: AppTokens.space12),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTokens.radiusCard),
        onTap: () =>
            context.push(AppRoutes.documentDetailPath(projectId, document.id)),
        child: Padding(
          padding: const EdgeInsets.all(AppTokens.space16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const CircleAvatar(
                    backgroundColor: AppColors.infoLight,
                    child: Icon(
                      Icons.architecture_rounded,
                      color: AppColors.info,
                    ),
                  ),
                  const SizedBox(width: AppTokens.space12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(document.title, style: AppTypography.cardTitle),
                        const SizedBox(height: AppTokens.space4),
                        Text(
                          '$categoryLabel${latestRev != null ? ' · Issued ${DateFormatter.formatDate(latestRev.uploadedAt)}' : ''}',
                          style: AppTypography.caption,
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.textMuted,
                  ),
                ],
              ),
              const SizedBox(height: AppTokens.space12),
              Wrap(
                spacing: AppTokens.space8,
                runSpacing: AppTokens.space8,
                children: [
                  if (latestRev != null)
                    StatusPill(
                      label: latestRev.revision,
                      foregroundColor: AppColors.navy,
                      backgroundColor: AppColors.neutralLight,
                    ),
                  if (needsAck)
                    const StatusPill(
                      label: 'Requires Acknowledgement',
                      foregroundColor: AppColors.warning,
                      backgroundColor: AppColors.warningLight,
                      icon: Icons.pending_actions_rounded,
                    )
                  else if (latestRev != null && latestRev.isAcknowledgedByOwner)
                    const StatusPill(
                      label: 'Acknowledged',
                      foregroundColor: AppColors.successBadgeText,
                      backgroundColor: AppColors.successLight,
                      icon: Icons.verified_outlined,
                    ),
                  if (document.comments.isNotEmpty)
                    StatusPill(
                      label: '${document.comments.length} Notes',
                      foregroundColor: AppColors.info,
                      backgroundColor: AppColors.infoLight,
                      icon: Icons.comment_outlined,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
