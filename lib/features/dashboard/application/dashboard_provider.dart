import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app_routes.dart';
import '../../../core/money/money.dart';
import '../../../data/models/enums.dart';
import '../../../data/models/project.dart';
import '../../../data/repositories/repository_providers.dart';

/// Actionable pending item surfaced on `HomeScreen` (`OWN-SCR-005`).
@immutable
final class DashboardPendingItem {
  const DashboardPendingItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.categoryLabel,
    required this.route,
    this.isUrgent = false,
  });

  final String id;
  final String title;
  final String subtitle;
  final String categoryLabel;
  final String route;
  final bool isUrgent;
}

/// Aggregated Owner portfolio metrics & pending actions for `HomeScreen`.
@immutable
final class DashboardSummary {
  const DashboardSummary({
    required this.projects,
    required this.activeCount,
    required this.tenderingCount,
    required this.draftCount,
    required this.completedCount,
    required this.totalApprovedContract,
    required this.pendingItems,
  });

  final List<Project> projects;
  final int activeCount;
  final int tenderingCount;
  final int draftCount;
  final int completedCount;
  final Money totalApprovedContract;
  final List<DashboardPendingItem> pendingItems;

  int get unreadPendingCount => pendingItems.length;
}

final class DashboardNotifier extends AsyncNotifier<DashboardSummary> {
  @override
  Future<DashboardSummary> build() => _loadSummary();

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_loadSummary);
  }

  Future<DashboardSummary> _loadSummary() async {
    final projectRepo = ref.watch(projectRepositoryProvider);
    final tenderRepo = ref.watch(tenderRepositoryProvider);
    final quotationRepo = ref.watch(quotationRepositoryProvider);

    final projects = await projectRepo.getOwnerProjects();
    final invitations = await tenderRepo.getAllOwnerInvitations();
    final quotations = await quotationRepo.getAllOwnerQuotations();

    var activeCount = 0;
    var tenderingCount = 0;
    var draftCount = 0;
    var completedCount = 0;
    var totalContract = Money.zero();

    final projectById = <String, Project>{};
    for (final project in projects) {
      projectById[project.id] = project;
      switch (project.status) {
        case ProjectStatus.active || ProjectStatus.onHold:
          activeCount += 1;
        case ProjectStatus.tendering || ProjectStatus.directRequest:
          tenderingCount += 1;
        case ProjectStatus.draft || ProjectStatus.tenderReady:
          draftCount += 1;
        case ProjectStatus.completed || ProjectStatus.handedOver:
          completedCount += 1;
        case ProjectStatus.awarded:
          activeCount += 1;
      }
      if (project.isConfirmed && project.approvedContract.isPositive) {
        totalContract = totalContract + project.approvedContract;
      }
    }

    final pendingItems = <DashboardPendingItem>[];

    // 1. Submitted / under-review quotations waiting on Owner action
    for (final quote in quotations) {
      if (quote.status == QuotationStatus.submitted ||
          quote.status == QuotationStatus.underReview ||
          quote.status == QuotationStatus.revised) {
        final project = projectById[quote.projectId];
        pendingItems.add(
          DashboardPendingItem(
            id: 'pending_quote_${quote.id}',
            title: 'Review Bid from ${quote.contractorName}',
            subtitle:
                '${project?.title ?? 'Project'} · v${quote.version}'
                '${quote.hasUnpricedItems ? ' · Contains unpriced BOQ line' : ''}',
            categoryLabel: 'Quotation',
            route: AppRoutes.quotationDetailPath(quote.projectId, quote.id),
            isUrgent: true,
          ),
        );
      }
    }

    // 2. Projects awarded awaiting Dual Agreement confirmation
    for (final project in projects) {
      if (project.status == ProjectStatus.awarded) {
        pendingItems.add(
          DashboardPendingItem(
            id: 'pending_agreement_${project.id}',
            title: 'Confirm Contract Agreement',
            subtitle:
                '${project.title} · ${project.awardedContractorName ?? 'Selected Contractor'}',
            categoryLabel: 'Agreement',
            route: '/project/${project.id}/agreement/direct',
            isUrgent: true,
          ),
        );
      }
    }

    // 3. Drafts ready to review & launch to private tender
    for (final project in projects) {
      if (project.status == ProjectStatus.draft ||
          project.status == ProjectStatus.tenderReady) {
        pendingItems.add(
          DashboardPendingItem(
            id: 'pending_draft_${project.id}',
            title: 'Complete Readiness & Tender: ${project.title}',
            subtitle: '${project.district} · ${project.category}',
            categoryLabel: 'Draft',
            route: AppRoutes.projectDraftReadinessPath(project.id),
          ),
        );
      }
    }

    // 4. Open tender invitations awaiting contractor response
    for (final project in projects) {
      if (project.status == ProjectStatus.tendering ||
          project.status == ProjectStatus.directRequest) {
        final projectInvites = invitations
            .where((inv) => inv.projectId == project.id)
            .toList();
        final waitingCount = projectInvites
            .where(
              (inv) =>
                  inv.status == InvitationStatus.pendingResponse ||
                  inv.status == InvitationStatus.sent,
            )
            .length;
        if (waitingCount > 0) {
          pendingItems.add(
            DashboardPendingItem(
              id: 'pending_tender_${project.id}',
              title: 'Track Tender Responses: ${project.title}',
              subtitle: '$waitingCount invitation(s) awaiting response',
              categoryLabel: 'Tender',
              route: AppRoutes.tenderTrackingPath(project.id),
            ),
          );
        }
      }
    }

    return DashboardSummary(
      projects: projects,
      activeCount: activeCount,
      tenderingCount: tenderingCount,
      draftCount: draftCount,
      completedCount: completedCount,
      totalApprovedContract: totalContract,
      pendingItems: pendingItems,
    );
  }
}

final dashboardProvider =
    AsyncNotifierProvider<DashboardNotifier, DashboardSummary>(
      DashboardNotifier.new,
    );
