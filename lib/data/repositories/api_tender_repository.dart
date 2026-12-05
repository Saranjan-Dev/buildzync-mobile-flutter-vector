import '../../core/network/api_client.dart';
import '../models/enums.dart';
import '../models/tender.dart';
import 'tender_repository.dart';

/// Live `.NET` ASP.NET Core Web API implementation of [TenderRepository].
final class ApiTenderRepository implements TenderRepository {
  ApiTenderRepository(this._client);

  final ApiClient _client;

  @override
  Future<List<TenderInvitation>> getInvitationsForProject(
    String projectId,
  ) async {
    final tenderSummaries = await _listProjectTenderSummaries(projectId);
    if (tenderSummaries.isEmpty) return const [];

    final allInvitations = <TenderInvitation>[];
    for (final summary in tenderSummaries) {
      final tenderId = summary['id'] as String? ?? '';
      if (tenderId.isEmpty) continue;
      final detail = await _getTenderDetailRaw(projectId, tenderId);
      allInvitations.addAll(_extractInvitationsFromDetail(projectId, detail));
    }
    return List<TenderInvitation>.unmodifiable(allInvitations);
  }

  @override
  Future<List<TenderInvitation>> getAllOwnerInvitations() async {
    final projects = await _client.get<List<Map<String, dynamic>>>(
      '/owner/projects',
      parser: (data) {
        final rawList = data is List
            ? data
            : (data is Map<String, dynamic>
                  ? data['items'] as List<dynamic>? ?? const []
                  : const []);
        return rawList.whereType<Map<String, dynamic>>().toList(growable: false);
      },
    );

    if (projects.isEmpty) return const [];

    final aggregated = <TenderInvitation>[];
    for (final proj in projects) {
      final projectId = proj['id'] as String? ?? '';
      if (projectId.isEmpty) continue;
      final status = ProjectStatus.fromJson(proj['status']);
      if (status == ProjectStatus.draft || status == ProjectStatus.tenderReady) {
        continue;
      }
      try {
        final invites = await getInvitationsForProject(projectId);
        aggregated.addAll(invites);
      } catch (_) {
        // Isolate per-project fetch failures so dashboard never crashes.
      }
    }
    return List<TenderInvitation>.unmodifiable(aggregated);
  }

  @override
  Future<List<TenderInvitation>> dispatchCompetitiveTender(
    DispatchTenderRequest request,
  ) {
    final uniqueIds = request.contractorIds.toSet().toList();
    if (uniqueIds.length < 2 || uniqueIds.length > 3) {
      throw ArgumentError(
        'Competitive private tenders require between 2 and 3 distinct contractors.',
      );
    }

    final deadline = DateTime.now().toUtc().add(
      Duration(days: request.responseWindowDays),
    );
    final sharedMap = <String, List<String>>{
      for (final orgId in uniqueIds)
        orgId: request.sharedAttachmentIds.toList(),
    };

    return _client.post<List<TenderInvitation>>(
      '/owner/projects/${request.projectId}/tenders',
      data: {
        'kind': 'Competitive',
        'contractorOrgIds': uniqueIds,
        'submissionDeadlineAt': deadline.toIso8601String(),
        'discloseBudget': true,
        'sharedAttachmentIdsByContractor': sharedMap,
      },
      parser: (data) => _extractInvitationsFromDetail(
        request.projectId,
        data is Map<String, dynamic> ? data : const <String, dynamic>{},
      ),
    );
  }

  @override
  Future<TenderInvitation> dispatchDirectRequest({
    required String projectId,
    required String contractorId,
    required Set<String> sharedAttachmentIds,
  }) {
    final deadline = DateTime.now().toUtc().add(const Duration(days: 7));
    return _client.post<TenderInvitation>(
      '/owner/projects/$projectId/tenders',
      data: {
        'kind': 'DirectQuotation',
        'contractorOrgIds': [contractorId],
        'submissionDeadlineAt': deadline.toIso8601String(),
        'discloseBudget': true,
        'sharedAttachmentIdsByContractor': {
          contractorId: sharedAttachmentIds.toList(),
        },
      },
      parser: (data) {
        final detail = data is Map<String, dynamic>
            ? data
            : const <String, dynamic>{};
        final list = _extractInvitationsFromDetail(projectId, detail);
        if (list.isEmpty) {
          throw StateError('No invitation returned from tender creation.');
        }
        return list.first;
      },
    );
  }

  @override
  Future<List<TenderInvitation>> issueScopeAddendum({
    required String projectId,
    required String note,
    String? documentUrl,
  }) async {
    final tenders = await _listProjectTenderSummaries(projectId);
    final openTender = tenders.firstWhere(
      (t) => normalizeEnumToken(t['status']?.toString() ?? '') == 'open',
      orElse: () => tenders.isNotEmpty
          ? tenders.first
          : throw StateError('No tender found for project $projectId.'),
    );
    final tenderId = openTender['id'] as String? ?? '';

    await _client.post<void>(
      '/owner/tenders/$tenderId/addenda',
      data: {
        'noteText': note.trim(),
        if (documentUrl != null && documentUrl.trim().isNotEmpty)
          'attachmentUrl': documentUrl.trim(),
      },
      parser: (_) {},
    );
    return getInvitationsForProject(projectId);
  }

  @override
  Future<List<TenderAddendum>> getTenderAddenda(String tenderId) {
    return _client.get<List<TenderAddendum>>(
      '/tenders/$tenderId/addenda',
      parser: (data) {
        final rawList = data is List
            ? data
            : (data is Map<String, dynamic>
                  ? data['items'] as List<dynamic>? ?? const []
                  : const []);
        return rawList
            .whereType<Map<String, dynamic>>()
            .map(TenderAddendum.fromJson)
            .toList(growable: false);
      },
    );
  }

  @override
  Future<void> cancelTender({
    required String projectId,
    required String tenderId,
    required String reason,
  }) {
    return _client.post<void>(
      '/owner/projects/$projectId/tenders/$tenderId/cancel',
      data: {'reason': reason.trim()},
      parser: (_) {},
    );
  }

  @override
  Future<TenderInvitation> cancelInvitation({
    required String invitationId,
    required String reason,
    String? projectId,
    String? tenderId,
  }) async {
    var resolvedProjectId = projectId;
    var resolvedTenderId = tenderId;

    if (resolvedProjectId == null ||
        resolvedProjectId.isEmpty ||
        resolvedTenderId == null ||
        resolvedTenderId.isEmpty) {
      final candidates = (resolvedProjectId != null &&
              resolvedProjectId.isNotEmpty)
          ? await getInvitationsForProject(resolvedProjectId)
          : await getAllOwnerInvitations();
      final match = candidates
          .where((i) => i.id == invitationId)
          .firstOrNull;
      if (match != null) {
        resolvedProjectId = match.projectId;
        resolvedTenderId = match.tenderRoundId;
      }
    }

    if (resolvedProjectId == null ||
        resolvedProjectId.isEmpty ||
        resolvedTenderId == null ||
        resolvedTenderId.isEmpty) {
      throw StateError(
        'Could not resolve project/tender for invitation $invitationId.',
      );
    }

    await _client.post<void>(
      '/owner/projects/$resolvedProjectId/tenders/$resolvedTenderId/invitations/$invitationId/withdraw',
      data: {'reason': reason.trim()},
      parser: (_) {},
    );

    final refreshed = await getInvitationsForProject(resolvedProjectId);
    return refreshed.firstWhere(
      (i) => i.id == invitationId,
      orElse: () => TenderInvitation(
        id: invitationId,
        tenderRoundId: resolvedTenderId!,
        projectId: resolvedProjectId!,
        contractorId: '',
        contractorName: '',
        contractorLocation: '',
        scopeVersion: 1,
        sentAt: DateTime.now().toUtc(),
        expiresAt: DateTime.now().toUtc(),
        status: InvitationStatus.cancelled,
        cancellationReason: reason.trim(),
      ),
    );
  }

  Future<List<Map<String, dynamic>>> _listProjectTenderSummaries(
    String projectId,
  ) {
    return _client.get<List<Map<String, dynamic>>>(
      '/owner/projects/$projectId/tenders',
      parser: (data) {
        final rawList = data is List
            ? data
            : (data is Map<String, dynamic>
                  ? data['items'] as List<dynamic>? ?? const []
                  : const []);
        return rawList.whereType<Map<String, dynamic>>().toList(growable: false);
      },
    );
  }

  Future<Map<String, dynamic>> _getTenderDetailRaw(
    String projectId,
    String tenderId,
  ) {
    return _client.get<Map<String, dynamic>>(
      '/owner/projects/$projectId/tenders/$tenderId',
      parser: (data) =>
          data is Map<String, dynamic> ? data : const <String, dynamic>{},
    );
  }

  List<TenderInvitation> _extractInvitationsFromDetail(
    String projectId,
    Map<String, dynamic> detail,
  ) {
    final tenderId = detail['id'] as String? ?? '';
    final scopeVersion = (detail['scopeVersion'] as num?)?.toInt() ?? 1;
    final kindToken = normalizeEnumToken(detail['kind']?.toString() ?? '');
    final isDirect = kindToken == 'directquotation';
    final rawAddenda = detail['addenda'] as List<dynamic>? ?? const [];
    final addenda = rawAddenda
        .whereType<Map<String, dynamic>>()
        .map(TenderAddendum.fromJson)
        .toList(growable: false);
    final rawInvitations = detail['invitations'] as List<dynamic>? ?? const [];

    return rawInvitations
        .whereType<Map<String, dynamic>>()
        .map((invJson) {
          final parsed = TenderInvitation.fromJson(invJson);
          return parsed.copyWith(
            tenderRoundId:
                parsed.tenderRoundId.isNotEmpty ? parsed.tenderRoundId : tenderId,
            projectId:
                parsed.projectId.isNotEmpty ? parsed.projectId : projectId,
            scopeVersion: scopeVersion,
            isDirectRequest: isDirect,
            addenda: addenda,
          );
        })
        .toList(growable: false);
  }
}
