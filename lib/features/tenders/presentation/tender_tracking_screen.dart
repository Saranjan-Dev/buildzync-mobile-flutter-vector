import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_routes.dart';
import '../../../core/formatting/formatters.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/enums.dart';
import '../../../data/models/quotation.dart';
import '../../../data/models/tender.dart';
import '../../../shared/widgets/document_preview_sheet.dart';
import '../../../shared/widgets/state_views.dart';
import '../../../shared/widgets/status_pill.dart';
import '../../projects/application/projects_provider.dart';
import '../../quotations/application/quotations_provider.dart';
import '../application/tenders_provider.dart';

/// `OWN-SCR-014` — Tender & Direct Request Tracking (`/project/:id/tenders` & `/project/:id/tenders/tracking`).
class TenderTrackingScreen extends ConsumerWidget {
  const TenderTrackingScreen({super.key, required this.projectId});

  final String projectId;

  Future<void> _openAddendumSheet(
    BuildContext context,
    WidgetRef ref,
    int currentScopeVersion,
  ) async {
    final noteController = TextEditingController();
    final docController = TextEditingController();
    final formKey = GlobalKey<FormState>();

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
        return Padding(
          padding: EdgeInsets.fromLTRB(
            AppTokens.space20,
            AppTokens.space20,
            AppTokens.space20,
            MediaQuery.of(sheetContext).viewInsets.bottom + AppTokens.space20,
          ),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Issue Scope Addendum (v${currentScopeVersion + 1})',
                  style: AppTypography.cardTitle,
                ),
                const SizedBox(height: AppTokens.space4),
                const Text(
                  'Broadcasts a scope update to all active invited bidders and requires acknowledgment.',
                  style: AppTypography.caption,
                ),
                const SizedBox(height: AppTokens.space12),
                TextFormField(
                  key: const Key('addendum_note_field'),
                  controller: noteController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Addendum Clarification Note *',
                    hintText: 'Specify updated specifications or drawing revision...',
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Addendum note cannot be empty.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppTokens.space12),
                TextFormField(
                  controller: docController,
                  decoration: const InputDecoration(
                    labelText: 'Supporting Drawing / Ref (Optional)',
                    hintText: 'e.g., Arch_Drawing_Rev4.pdf',
                  ),
                ),
                const SizedBox(height: AppTokens.space16),
                ElevatedButton(
                  key: const Key('addendum_submit_button'),
                  onPressed: () async {
                    if (!(formKey.currentState?.validate() ?? false)) return;
                    await ref
                        .read(tenderActionsProvider.notifier)
                        .issueScopeAddendum(
                          projectId: projectId,
                          note: noteController.text,
                          documentUrl: docController.text,
                        );
                    if (sheetContext.mounted) {
                      Navigator.of(sheetContext).pop();
                    }
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Addendum v${currentScopeVersion + 1} issued to active bidders.',
                          ),
                        ),
                      );
                    }
                  },
                  child: const Text('Broadcast Addendum'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _confirmCancelInvitation(
    BuildContext context,
    WidgetRef ref,
    TenderInvitation invitation,
  ) async {
    final reasonController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            invitation.isDirectRequest
                ? 'Cancel Direct Request?'
                : 'Cancel Contractor Invitation?',
          ),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Provide a brief reason for cancelling ${invitation.contractorName}.',
                  style: AppTypography.secondaryBody,
                ),
                const SizedBox(height: AppTokens.space12),
                TextFormField(
                  key: const Key('cancel_invitation_reason_field'),
                  controller: reasonController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Cancellation Reason *',
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Reason is required.';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Keep'),
            ),
            ElevatedButton(
              key: const Key('cancel_invitation_confirm_button'),
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
              onPressed: () {
                if (formKey.currentState?.validate() ?? false) {
                  Navigator.of(dialogContext).pop(true);
                }
              },
              child: const Text('Cancel Invitation'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;
    await ref
        .read(tenderActionsProvider.notifier)
        .cancelInvitation(
          projectId: projectId,
          invitationId: invitation.id,
          reason: reasonController.text,
        );
    if (context.mounted && invitation.isDirectRequest) {
      context.go(AppRoutes.myProjects);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final projectAsync = ref.watch(projectDetailProvider(projectId));
    final invitationsAsync = ref.watch(projectInvitationsProvider(projectId));
    final quotationsAsync = ref.watch(projectQuotationsProvider(projectId));

    return Scaffold(
      appBar: AppBar(title: const Text('Tender Tracking')),
      body: projectAsync.when(
        loading: () => const LoadingStateView(message: 'Loading tender...'),
        error: (error, _) => ErrorStateView(message: error.toString()),
        data: (project) {
          if (project == null) {
            return const EmptyStateView(
              icon: Icons.gavel_outlined,
              title: 'Tender not found',
              message: 'Could not locate project details.',
            );
          }

          return invitationsAsync.when(
            loading: () =>
                const LoadingStateView(message: 'Loading invitations...'),
            error: (error, _) => ErrorStateView(
              message: error.toString(),
              onRetry: () =>
                  ref.invalidate(projectInvitationsProvider(projectId)),
            ),
            data: (invitations) {
              final quotations = quotationsAsync.valueOrNull ?? const <Quotation>[];
              final quoteByContractor = <String, Quotation>{
                for (final q in quotations) q.contractorId: q,
              };
              final sharedDocs = project.attachments
                  .where((a) => a.isSharedWithContractors)
                  .toList();
              final addenda = invitations
                  .expand((inv) => inv.addenda)
                  .fold<Map<int, TenderAddendum>>({}, (map, item) {
                    map[item.version] = item;
                    return map;
                  })
                  .values
                  .toList()
                ..sort((a, b) => b.version.compareTo(a.version));

              final isDirect =
                  invitations.isNotEmpty &&
                  invitations.every((inv) => inv.isDirectRequest);

              return ListView(
                padding: const EdgeInsets.all(AppTokens.space16),
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppTokens.space16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  project.title,
                                  style: AppTypography.cardTitle,
                                ),
                              ),
                              StatusPill.forProjectStatus(project.status),
                            ],
                          ),
                          const SizedBox(height: AppTokens.space8),
                          Text(
                            '${isDirect ? 'Direct Request' : 'Competitive Private Tender'} · Scope v${project.scopeVersion}',
                            style: AppTypography.caption,
                          ),
                          if (sharedDocs.isNotEmpty) ...[
                            const SizedBox(height: AppTokens.space12),
                            Text(
                              'Shared Tender Files (${sharedDocs.length})',
                              style: AppTypography.formLabel,
                            ),
                            const SizedBox(height: AppTokens.space8),
                            Wrap(
                              spacing: AppTokens.space8,
                              runSpacing: AppTokens.space8,
                              children: sharedDocs.map((doc) {
                                return ActionChip(
                                  avatar: const Icon(
                                    Icons.visibility_outlined,
                                    size: 16,
                                  ),
                                  label: Text(doc.name),
                                  onPressed: () => showDocumentPreviewSheet(
                                    context,
                                    title: doc.name,
                                    type: doc.type,
                                    sizeBytes: doc.sizeBytes,
                                    isShared: true,
                                    path: doc.path,
                                  ),
                                );
                              }).toList(),
                            ),
                          ],
                          const SizedBox(height: AppTokens.space12),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              key: const Key('tracking_issue_addendum_button'),
                              onPressed: () => _openAddendumSheet(
                                context,
                                ref,
                                project.scopeVersion,
                              ),
                              icon: const Icon(Icons.post_add_rounded, size: 18),
                              label: const Text('Issue Scope Addendum'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (addenda.isNotEmpty) ...[
                    const SizedBox(height: AppTokens.space16),
                    const Text(
                      'Issued Scope Addenda',
                      style: AppTypography.cardTitle,
                    ),
                    const SizedBox(height: AppTokens.space8),
                    ...addenda.map(
                      (addendum) => Card(
                        color: AppColors.infoLight,
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: AppColors.info,
                            child: Text(
                              'v${addendum.version}',
                              style: AppTypography.micro.copyWith(
                                color: AppColors.textOnDark,
                              ),
                            ),
                          ),
                          title: Text(
                            addendum.note,
                            style: AppTypography.primaryBody,
                          ),
                          subtitle: Text(
                            'Issued ${DateFormatter.formatDateTime(addendum.issuedAt)}'
                            '${addendum.documentUrl != null ? ' · ${addendum.documentUrl}' : ''}',
                            style: AppTypography.caption,
                          ),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: AppTokens.space16),
                  Text(
                    'Invited Contractors (${invitations.length})',
                    style: AppTypography.sectionHeading,
                  ),
                  const SizedBox(height: AppTokens.space8),
                  if (invitations.isEmpty)
                    EmptyStateView(
                      icon: Icons.mail_outline_rounded,
                      title: 'No active invitations',
                      message:
                          'Select 2–3 verified contractors in Tender Composer to begin.',
                      actionLabel: 'Open Tender Composer',
                      onAction: () =>
                          context.push(AppRoutes.tenderComposerPath(projectId)),
                    )
                  else
                    ...invitations.map((invitation) {
                      final quote = quoteByContractor[invitation.contractorId];
                      final isCancelable =
                          invitation.status == InvitationStatus.sent ||
                          invitation.status == InvitationStatus.pendingResponse ||
                          invitation.status == InvitationStatus.accepted;

                      return Card(
                        key: Key('invitation_card_${invitation.id}'),
                        child: Padding(
                          padding: const EdgeInsets.all(AppTokens.space16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          invitation.contractorName,
                                          style: AppTypography.cardTitle,
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${invitation.contractorLocation} · Scope v${invitation.scopeVersion}',
                                          style: AppTypography.caption,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: AppTokens.space8),
                                  StatusPill.forInvitationStatus(
                                    invitation.status,
                                    hasSubmittedQuote: quote != null,
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppTokens.space8),
                              Text(
                                'Sent ${DateFormatter.formatDate(invitation.sentAt)} · Expires ${DateFormatter.formatDate(invitation.expiresAt)}',
                                style: AppTypography.micro,
                              ),
                              if (invitation.declineReason != null) ...[
                                const SizedBox(height: AppTokens.space8),
                                Text(
                                  'Decline reason: ${invitation.declineReason}',
                                  style: AppTypography.caption.copyWith(
                                    color: AppColors.error,
                                  ),
                                ),
                              ],
                              if (invitation.cancellationReason != null) ...[
                                const SizedBox(height: AppTokens.space8),
                                Text(
                                  'Cancelled: ${invitation.cancellationReason}',
                                  style: AppTypography.caption.copyWith(
                                    color: AppColors.error,
                                  ),
                                ),
                              ],
                              if (quote != null) ...[
                                const SizedBox(height: AppTokens.space12),
                                Container(
                                  padding: const EdgeInsets.all(
                                    AppTokens.space12,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.successLight,
                                    borderRadius: BorderRadius.circular(
                                      AppTokens.radiusInput,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            CurrencyFormatter.formatLkr(
                                              quote.totalAmount,
                                            ),
                                            style: AppTypography.cardTitle,
                                          ),
                                          Text(
                                            'v${quote.version} · ${quote.attachments.length} attachment(s)'
                                            '${quote.hasUnpricedItems ? ' · Unpriced item(s)' : ''}',
                                            style: AppTypography.caption,
                                          ),
                                        ],
                                      ),
                                      ElevatedButton(
                                        onPressed: () => context.push(
                                          AppRoutes.quotationDetailPath(
                                            projectId,
                                            quote.id,
                                          ),
                                        ),
                                        style: ElevatedButton.styleFrom(
                                          minimumSize: const Size(0, 36),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: AppTokens.space12,
                                          ),
                                        ),
                                        child: const Text('Inspect Quote'),
                                      ),
                                    ],
                                  ),
                                ),
                              ] else if (isCancelable) ...[
                                const SizedBox(height: AppTokens.space12),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: TextButton.icon(
                                    onPressed: () => _confirmCancelInvitation(
                                      context,
                                      ref,
                                      invitation,
                                    ),
                                    icon: const Icon(
                                      Icons.cancel_outlined,
                                      size: 16,
                                      color: AppColors.error,
                                    ),
                                    label: Text(
                                      invitation.isDirectRequest
                                          ? 'Cancel Direct Request'
                                          : 'Cancel Invitation',
                                      style: AppTypography.buttonLabel.copyWith(
                                        color: AppColors.error,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    }),
                  const SizedBox(height: AppTokens.space20),
                  ElevatedButton.icon(
                    key: const Key('tracking_open_quotation_inbox_button'),
                    onPressed: () => context.push(
                      AppRoutes.quotationInboxPath(projectId),
                    ),
                    icon: const Icon(Icons.compare_arrows_rounded, size: 18),
                    label: Text(
                      'Open Quotation Inbox & Compare (${quotations.length})',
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
