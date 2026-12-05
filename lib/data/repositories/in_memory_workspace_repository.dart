import '../../core/money/money.dart';
import '../models/enums.dart';
import 'in_memory_owner_store.dart';
import 'workspace_repository.dart';

/// Swappable in-memory [WorkspaceRepository] backed by [InMemoryOwnerStore].
final class InMemoryWorkspaceRepository implements WorkspaceRepository {
  InMemoryWorkspaceRepository(this._store);

  final InMemoryOwnerStore _store;

  @override
  Future<ProjectWorkspaceSummary> getWorkspaceSummary(String projectId) async {
    await _store.delay();
    final project = _store.projects.where((p) => p.id == projectId).firstOrNull;
    if (project == null) {
      throw StateError('Project $projectId not found.');
    }

    final projectMilestones = _store.milestones
        .where((m) => m.projectId == projectId)
        .toList();
    final acceptedMilestones = projectMilestones
        .where((m) => m.status == MilestoneStatus.accepted)
        .length;

    final currentStage = projectMilestones
            .where(
              (m) =>
                  m.status == MilestoneStatus.reported ||
                  m.status == MilestoneStatus.inProgress ||
                  m.status == MilestoneStatus.inspected ||
                  m.status == MilestoneStatus.delayed,
            )
            .firstOrNull ??
        projectMilestones.lastOrNull;

    final projectClaims = _store.milestoneClaims
        .where((c) => c.projectId == projectId)
        .toList();
    final pendingClaimsCount = projectClaims
        .where(
          (c) =>
              c.status == ClaimStatus.submitted ||
              c.status == ClaimStatus.clarificationRequested ||
              c.status == ClaimStatus.approved,
        )
        .length;

    final projectPayments = _store.externalPayments
        .where((p) => p.projectId == projectId)
        .toList();

    var verifiedPaid = Money.zero();
    var pendingRemittance = Money.zero();
    for (final payment in projectPayments) {
      if (payment.contractorAcknowledged) {
        verifiedPaid = verifiedPaid + (payment.amountAcknowledged ?? payment.amountSent);
      } else {
        pendingRemittance = pendingRemittance + payment.amountSent;
      }
    }

    final approvedContract = project.approvedContract.isPositive
        ? project.approvedContract
        : project.ownerBudget;
    final remaining = approvedContract - verifiedPaid;
    final safeRemaining = remaining.isNegative ? Money.zero() : remaining;

    final pendingDocsCount = _store.documents
        .where((d) => d.projectId == projectId)
        .where(
          (d) => d.revisions.any(
            (r) =>
                r.isPublishedToOwner &&
                !r.isSuperseded &&
                !r.isWithdrawn &&
                r.requiresAcknowledgement &&
                !r.isAcknowledgedByOwner,
          ),
        )
        .length;

    final isHandoverReady =
        project.status == ProjectStatus.completed ||
        project.status == ProjectStatus.handedOver ||
        (projectMilestones.isNotEmpty &&
            acceptedMilestones == projectMilestones.length);

    return ProjectWorkspaceSummary(
      project: project,
      verifiedPaidTotal: verifiedPaid,
      pendingRemittanceTotal: pendingRemittance,
      remainingBalance: safeRemaining,
      totalMilestones: projectMilestones.length,
      acceptedMilestones: acceptedMilestones,
      currentStageId: currentStage?.id,
      currentStageTitle: currentStage?.title,
      currentStagePercent: currentStage?.reportedPercentComplete ?? 0,
      pendingClaimsCount: pendingClaimsCount,
      pendingDocumentsCount: pendingDocsCount,
      pendingDecisionsCount: project.status == ProjectStatus.active ? 2 : 0,
      pendingVariationsCount: project.status == ProjectStatus.active ? 1 : 0,
      unreadMessagesCount: project.status == ProjectStatus.active ? 1 : 0,
      isHandoverReady: isHandoverReady,
    );
  }
}
