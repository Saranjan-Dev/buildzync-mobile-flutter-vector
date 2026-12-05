import '../../core/money/money.dart';
import '../../core/network/api_client.dart';
import '../models/project.dart';
import 'workspace_repository.dart';

/// `.NET` ASP.NET Core API v2.4 implementation of [WorkspaceRepository].
final class ApiWorkspaceRepository implements WorkspaceRepository {
  ApiWorkspaceRepository(this._client);

  final ApiClient _client;

  @override
  Future<ProjectWorkspaceSummary> getWorkspaceSummary(String projectId) {
    return _client.get<ProjectWorkspaceSummary>(
      '/owner/projects/$projectId/workspace/summary',
      parser: (data) {
        final json = data as Map<String, dynamic>;
        return ProjectWorkspaceSummary(
          project: Project.fromJson(json['project'] as Map<String, dynamic>),
          verifiedPaidTotal:
              Money.tryFromJson(json['verifiedPaidTotalMinorUnits']) ??
              Money.zero(),
          pendingRemittanceTotal:
              Money.tryFromJson(json['pendingRemittanceTotalMinorUnits']) ??
              Money.zero(),
          remainingBalance:
              Money.tryFromJson(json['remainingBalanceMinorUnits']) ??
              Money.zero(),
          totalMilestones: (json['totalMilestones'] as num?)?.toInt() ?? 0,
          acceptedMilestones:
              (json['acceptedMilestones'] as num?)?.toInt() ?? 0,
          currentStageId: json['currentStageId'] as String?,
          currentStageTitle: json['currentStageTitle'] as String?,
          currentStagePercent:
              (json['currentStagePercent'] as num?)?.toInt() ?? 0,
          pendingClaimsCount:
              (json['pendingClaimsCount'] as num?)?.toInt() ?? 0,
          pendingDocumentsCount:
              (json['pendingDocumentsCount'] as num?)?.toInt() ?? 0,
          pendingDecisionsCount:
              (json['pendingDecisionsCount'] as num?)?.toInt() ?? 0,
          pendingVariationsCount:
              (json['pendingVariationsCount'] as num?)?.toInt() ?? 0,
          unreadMessagesCount:
              (json['unreadMessagesCount'] as num?)?.toInt() ?? 0,
          isHandoverReady: json['isHandoverReady'] as bool? ?? false,
        );
      },
    );
  }
}
