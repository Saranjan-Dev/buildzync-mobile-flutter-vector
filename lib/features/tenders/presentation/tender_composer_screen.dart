import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_routes.dart';
import '../../../core/formatting/formatters.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/contractor.dart';
import '../../../data/models/project.dart';
import '../../../data/repositories/repository_providers.dart';
import '../../../data/repositories/tender_repository.dart';
import '../../../shared/widgets/document_preview_sheet.dart';
import '../../../shared/widgets/state_views.dart';
import '../../projects/application/projects_provider.dart';
import '../application/tenders_provider.dart';

final _composerContractorsProvider = FutureProvider<List<Contractor>>((ref) {
  return ref.watch(contractorRepositoryProvider).searchContractors();
});

/// `OWN-SCR-013` — Tender Composer & Selective Document Sharing (`/project/:id/tenders/composer`).
class TenderComposerScreen extends ConsumerStatefulWidget {
  const TenderComposerScreen({super.key, required this.projectId});

  final String projectId;

  @override
  ConsumerState<TenderComposerScreen> createState() =>
      _TenderComposerScreenState();
}

class _TenderComposerScreenState extends ConsumerState<TenderComposerScreen> {
  final Set<String> _selectedContractorIds = {};
  final Set<String> _sharedAttachmentIds = {};
  bool _initializedAttachments = false;
  bool _isSubmitting = false;

  void _initAttachments(Project project) {
    if (_initializedAttachments) return;
    _initializedAttachments = true;
    for (final attachment in project.attachments) {
      if (attachment.isSharedWithContractors) {
        _sharedAttachmentIds.add(attachment.id);
      }
    }
  }

  void _toggleContractor(String contractorId) {
    setState(() {
      if (_selectedContractorIds.contains(contractorId)) {
        _selectedContractorIds.remove(contractorId);
      } else if (_selectedContractorIds.length >= 3) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Competitive private tenders allow a maximum of 3 contractors.',
            ),
          ),
        );
      } else {
        _selectedContractorIds.add(contractorId);
      }
    });
  }

  Future<void> _dispatchTender() async {
    if (_selectedContractorIds.length < 2 || _selectedContractorIds.length > 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Select 2 to 3 verified contractors to dispatch a private tender.',
          ),
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      await ref
          .read(tenderActionsProvider.notifier)
          .dispatchCompetitiveTender(
            DispatchTenderRequest(
              projectId: widget.projectId,
              contractorIds: _selectedContractorIds.toList(),
              sharedAttachmentIds: _sharedAttachmentIds,
            ),
          );
      if (!mounted) return;
      context.go(AppRoutes.tenderTrackingPath(widget.projectId));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final projectAsync = ref.watch(projectDetailProvider(widget.projectId));
    final contractorsAsync = ref.watch(_composerContractorsProvider);
    final isValidSelection =
        _selectedContractorIds.length >= 2 &&
        _selectedContractorIds.length <= 3;

    return Scaffold(
      appBar: AppBar(title: const Text('Tender Composer')),
      body: projectAsync.when(
        loading: () => const LoadingStateView(message: 'Loading project...'),
        error: (error, _) => ErrorStateView(message: error.toString()),
        data: (project) {
          if (project == null) {
            return const EmptyStateView(
              icon: Icons.error_outline,
              title: 'Project not found',
              message: 'Return to My Projects and pick a valid project.',
            );
          }
          _initAttachments(project);

          return contractorsAsync.when(
            loading: () =>
                const LoadingStateView(message: 'Loading verified firms...'),
            error: (error, _) => ErrorStateView(message: error.toString()),
            data: (contractors) {
              return ListView(
                padding: const EdgeInsets.all(AppTokens.space16),
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppTokens.space16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(project.title, style: AppTypography.cardTitle),
                          const SizedBox(height: AppTokens.space4),
                          Text(
                            '${project.category} · ${project.district} · Scope v${project.scopeVersion}',
                            style: AppTypography.caption,
                          ),
                          const SizedBox(height: AppTokens.space8),
                          Text(
                            project.isBudgetDisclosed
                                ? 'Disclosed Budget: ${CurrencyFormatter.formatLkr(project.ownerBudget)}'
                                : 'Blind Tender (Target budget undisclosed to bidders)',
                            style: AppTypography.secondaryBody.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppTokens.space16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Expanded(
                        child: Text(
                          '1. Select 2–3 Contractors',
                          style: AppTypography.sectionHeading,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppTokens.space12,
                          vertical: AppTokens.space4,
                        ),
                        decoration: BoxDecoration(
                          color: isValidSelection
                              ? AppColors.successLight
                              : AppColors.warningLight,
                          borderRadius: BorderRadius.circular(
                            AppTokens.radiusFull,
                          ),
                        ),
                        child: Text(
                          '${_selectedContractorIds.length} / 3 selected',
                          style: AppTypography.badge.copyWith(
                            color: isValidSelection
                                ? AppColors.successBadgeText
                                : AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppTokens.space4),
                  const Text(
                    'Invitations are strictly private — competing contractors cannot see each other.',
                    style: AppTypography.caption,
                  ),
                  const SizedBox(height: AppTokens.space8),
                  ...contractors.map((contractor) {
                    final selected = _selectedContractorIds.contains(
                      contractor.id,
                    );
                    return Card(
                      child: CheckboxListTile(
                        key: Key('composer_contractor_${contractor.id}'),
                        value: selected,
                        activeColor: AppColors.primary,
                        onChanged: (_) => _toggleContractor(contractor.id),
                        title: Text(
                          contractor.name,
                          style: AppTypography.primaryBody.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: Text(
                          '${contractor.location} · ${contractor.verificationBadge} · ★ ${contractor.rating.toStringAsFixed(1)}',
                          style: AppTypography.caption,
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: AppTokens.space20),
                  const Text(
                    '2. Selective Document Sharing',
                    style: AppTypography.sectionHeading,
                  ),
                  const SizedBox(height: AppTokens.space4),
                  const Text(
                    'Choose which project files are included in this tender package. Exact site street address remains hidden.',
                    style: AppTypography.caption,
                  ),
                  const SizedBox(height: AppTokens.space8),
                  if (project.attachments.isEmpty)
                    const Card(
                      child: Padding(
                        padding: EdgeInsets.all(AppTokens.space12),
                        child: Text(
                          'No attachments on this project. Contractors will quote from your scope summary.',
                          style: AppTypography.caption,
                        ),
                      ),
                    )
                  else
                    ...project.attachments.map((attachment) {
                      final isShared = _sharedAttachmentIds.contains(
                        attachment.id,
                      );
                      return Card(
                        child: CheckboxListTile(
                          value: isShared,
                          activeColor: AppColors.primary,
                          onChanged: (checked) {
                            setState(() {
                              if (checked ?? false) {
                                _sharedAttachmentIds.add(attachment.id);
                              } else {
                                _sharedAttachmentIds.remove(attachment.id);
                              }
                            });
                          },
                          title: Text(
                            attachment.name,
                            style: AppTypography.primaryBody,
                          ),
                          subtitle: Text(
                            isShared
                                ? 'Included in tender package'
                                : 'Private — excluded from tender',
                            style: AppTypography.caption,
                          ),
                          secondary: IconButton(
                            tooltip: 'Preview',
                            icon: const Icon(Icons.visibility_outlined),
                            onPressed: () => showDocumentPreviewSheet(
                              context,
                              title: attachment.name,
                              type: attachment.type,
                              sizeBytes: attachment.sizeBytes,
                              isShared: isShared,
                              path: attachment.path,
                            ),
                          ),
                        ),
                      );
                    }),
                  const SizedBox(height: AppTokens.space24),
                  ElevatedButton.icon(
                    key: const Key('composer_send_tender_button'),
                    onPressed: (!isValidSelection || _isSubmitting)
                        ? null
                        : _dispatchTender,
                    icon: const Icon(Icons.send_rounded, size: 18),
                    label: Text(
                      _isSubmitting
                          ? 'Dispatching Invitations...'
                          : 'Send Tender Invitations',
                    ),
                  ),
                  const SizedBox(height: AppTokens.space24),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
