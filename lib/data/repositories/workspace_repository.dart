import 'package:flutter/foundation.dart';

import '../../core/money/money.dart';
import '../models/project.dart';

/// Aggregated KPI & badge snapshot for `ProjectWorkspaceOverviewScreen`
/// (`OWN-SCR-018`) and `ActionsTabView` (`OWN-SCR-025`).
@immutable
final class ProjectWorkspaceSummary {
  const ProjectWorkspaceSummary({
    required this.project,
    required this.verifiedPaidTotal,
    required this.pendingRemittanceTotal,
    required this.remainingBalance,
    required this.totalMilestones,
    required this.acceptedMilestones,
    this.currentStageId,
    this.currentStageTitle,
    this.currentStagePercent = 0,
    this.pendingClaimsCount = 0,
    this.pendingDocumentsCount = 0,
    this.pendingDecisionsCount = 0,
    this.pendingVariationsCount = 0,
    this.unreadMessagesCount = 0,
    this.isHandoverReady = false,
  });

  final Project project;
  final Money verifiedPaidTotal;
  final Money pendingRemittanceTotal;
  final Money remainingBalance;
  final int totalMilestones;
  final int acceptedMilestones;
  final String? currentStageId;
  final String? currentStageTitle;
  final int currentStagePercent;
  final int pendingClaimsCount;
  final int pendingDocumentsCount;
  final int pendingDecisionsCount;
  final int pendingVariationsCount;
  final int unreadMessagesCount;
  final bool isHandoverReady;
}

/// Repository contract for Active Project Workspace aggregation (`OWN-SCR-018`, `025`).
abstract interface class WorkspaceRepository {
  Future<ProjectWorkspaceSummary> getWorkspaceSummary(String projectId);
}
