import '../../core/money/money.dart';
import '../../core/network/api_client.dart';
import '../models/decision.dart';
import '../models/document.dart';
import '../models/enums.dart';
import '../models/finance.dart';
import '../models/handover.dart';
import '../models/milestone.dart';
import '../models/project.dart';
import '../models/variation.dart';
import 'workspace_repository.dart';

/// Live `.NET` ASP.NET Core Web API implementation of [WorkspaceRepository],
/// composed cleanly from live project, milestone, finance, document, variation,
/// and handover endpoints with safe fallbacks for pre-active projects.
final class ApiWorkspaceRepository implements WorkspaceRepository {
  ApiWorkspaceRepository(this._client);

  final ApiClient _client;

  @override
  Future<ProjectWorkspaceSummary> getWorkspaceSummary(String projectId) async {
    final project = await _client.get<Project>(
      '/owner/projects/$projectId',
      parser: (data) => Project.fromJson(data as Map<String, dynamic>),
    );

    final results = await Future.wait<dynamic>([
      _safeGet<List<Milestone>>(
        '/projects/$projectId/milestones',
        fallback: const <Milestone>[],
        parser: (data) => _parseList(data, Milestone.fromJson),
      ),
      _safeGet<Map<String, dynamic>>(
        '/owner/projects/$projectId/finance/summary',
        fallback: const <String, dynamic>{},
        parser: (data) =>
            data is Map<String, dynamic> ? data : const <String, dynamic>{},
      ),
      _safeGet<List<MilestoneClaim>>(
        '/projects/$projectId/claims',
        fallback: const <MilestoneClaim>[],
        parser: (data) => _parseList(data, MilestoneClaim.fromJson),
      ),
      _safeGet<List<ProjectDocument>>(
        '/projects/$projectId/documents',
        fallback: const <ProjectDocument>[],
        parser: (data) => _parseList(data, ProjectDocument.fromJson),
      ),
      _safeGet<List<VariationRequest>>(
        '/projects/$projectId/variations',
        fallback: const <VariationRequest>[],
        parser: (data) => _parseList(data, VariationRequest.fromJson),
      ),
      _safeGet<DigitalHandover?>(
        '/projects/$projectId/handover',
        fallback: null,
        parser: (data) => data is Map<String, dynamic>
            ? DigitalHandover.fromJson(data)
            : null,
      ),
      _safeGet<List<OwnerDecisionItem>>(
        '/projects/$projectId/decisions',
        fallback: const <OwnerDecisionItem>[],
        parser: (data) => _parseList(data, OwnerDecisionItem.fromJson),
      ),
    ]);

    final milestones = results[0] as List<Milestone>;
    final financeJson = results[1] as Map<String, dynamic>;
    final claims = results[2] as List<MilestoneClaim>;
    final documents = results[3] as List<ProjectDocument>;
    final variations = results[4] as List<VariationRequest>;
    final handover = results[5] as DigitalHandover?;
    final decisions = results[6] as List<OwnerDecisionItem>;

    final acceptedMilestones = milestones
        .where((m) => m.status == MilestoneStatus.accepted)
        .length;
    Milestone? currentStage;
    for (final ms in milestones) {
      if (ms.status != MilestoneStatus.accepted) {
        currentStage = ms;
        break;
      }
    }
    currentStage ??= milestones.isNotEmpty ? milestones.last : null;

    final pendingClaimsCount =
        (financeJson['pendingClaimsCount'] as num?)?.toInt() ??
        claims
            .where(
              (c) =>
                  c.status == ClaimStatus.submitted ||
                  c.status == ClaimStatus.clarificationRequested ||
                  c.status == ClaimStatus.approved,
            )
            .length;

    final pendingDocumentsCount = documents.where((doc) {
      return doc.revisions.any(
        (rev) =>
            rev.isPublishedToOwner &&
            !rev.isSuperseded &&
            rev.requiresAcknowledgement &&
            !rev.isAcknowledgedByOwner,
      );
    }).length;

    final pendingVariationsCount = variations
        .where(
          (v) =>
              v.status == VariationStatus.assessed ||
              v.status == VariationStatus.assessmentPending ||
              v.status == VariationStatus.clarificationRequested,
        )
        .length;

    final pendingDecisionsCount = decisions
        .where((d) => d.decisionResult == DecisionResult.pending)
        .length;

    final verifiedPaidTotal =
        Money.tryFromJson(financeJson['totalVerifiedPaidMinorUnits']) ??
        Money.zero();
    final approvedContract =
        Money.tryFromJson(financeJson['approvedContractMinorUnits']) ??
        project.approvedContract;
    final remainingBalance =
        Money.tryFromJson(financeJson['remainingContractBalanceMinorUnits']) ??
        (approvedContract >= verifiedPaidTotal
            ? approvedContract - verifiedPaidTotal
            : Money.zero());

    return ProjectWorkspaceSummary(
      project: project,
      verifiedPaidTotal: verifiedPaidTotal,
      pendingRemittanceTotal:
          Money.tryFromJson(financeJson['pendingVerificationTotalMinorUnits']) ??
          Money.zero(),
      remainingBalance: remainingBalance,
      totalMilestones: milestones.length,
      acceptedMilestones: acceptedMilestones,
      currentStageId: currentStage?.id,
      currentStageTitle: currentStage?.title,
      currentStagePercent: currentStage?.reportedPercentComplete ?? 0,
      pendingClaimsCount: pendingClaimsCount,
      pendingDocumentsCount: pendingDocumentsCount,
      pendingDecisionsCount: pendingDecisionsCount,
      pendingVariationsCount: pendingVariationsCount,
      unreadMessagesCount: 0,
      isHandoverReady:
          handover != null && handover.status != HandoverStatus.draft,
    );
  }

  Future<T> _safeGet<T>(
    String path, {
    required T fallback,
    required T Function(dynamic data) parser,
  }) async {
    try {
      return await _client.get<T>(path, parser: parser);
    } catch (_) {
      return fallback;
    }
  }

  List<T> _parseList<T>(
    dynamic data,
    T Function(Map<String, dynamic>) itemFromJson,
  ) {
    final rawList = data is List
        ? data
        : (data is Map<String, dynamic>
              ? data['items'] as List<dynamic>? ?? const []
              : const []);
    return rawList
        .whereType<Map<String, dynamic>>()
        .map(itemFromJson)
        .toList(growable: false);
  }
}
