import '../../core/network/api_client.dart';
import '../models/tender.dart';
import 'tender_repository.dart';

/// `.NET` ASP.NET Core API v2.4 implementation of [TenderRepository].
final class ApiTenderRepository implements TenderRepository {
  ApiTenderRepository(this._client);

  final ApiClient _client;

  @override
  Future<List<TenderInvitation>> getInvitationsForProject(String projectId) {
    return _client.get<List<TenderInvitation>>(
      '/owner/projects/$projectId/tenders/invitations',
      parser: (data) {
        final rawList = data is List
            ? data
            : (data as Map<String, dynamic>)['items'] as List<dynamic>? ??
                  const [];
        return rawList
            .whereType<Map<String, dynamic>>()
            .map(TenderInvitation.fromJson)
            .toList(growable: false);
      },
    );
  }

  @override
  Future<List<TenderInvitation>> getAllOwnerInvitations() {
    return _client.get<List<TenderInvitation>>(
      '/owner/tenders/invitations',
      parser: (data) {
        final rawList = data is List
            ? data
            : (data as Map<String, dynamic>)['items'] as List<dynamic>? ??
                  const [];
        return rawList
            .whereType<Map<String, dynamic>>()
            .map(TenderInvitation.fromJson)
            .toList(growable: false);
      },
    );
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
    return _client.post<List<TenderInvitation>>(
      '/owner/projects/${request.projectId}/tenders',
      data: request.toJson(),
      parser: (data) {
        final rawList = data is List
            ? data
            : (data as Map<String, dynamic>)['invitations'] as List<dynamic>? ??
                  const [];
        return rawList
            .whereType<Map<String, dynamic>>()
            .map(TenderInvitation.fromJson)
            .toList(growable: false);
      },
    );
  }

  @override
  Future<TenderInvitation> dispatchDirectRequest({
    required String projectId,
    required String contractorId,
    required Set<String> sharedAttachmentIds,
  }) {
    return _client.post<TenderInvitation>(
      '/owner/projects/$projectId/direct-requests',
      data: {
        'contractorId': contractorId,
        'sharedAttachmentIds': sharedAttachmentIds.toList(),
      },
      parser: (data) =>
          TenderInvitation.fromJson(data as Map<String, dynamic>),
    );
  }

  @override
  Future<List<TenderInvitation>> issueScopeAddendum({
    required String projectId,
    required String note,
    String? documentUrl,
  }) async {
    await _client.post<void>(
      '/owner/tenders/$projectId/addenda',
      data: {
        'noteText': note.trim(),
        if (documentUrl != null && documentUrl.trim().isNotEmpty)
          'docUrl': documentUrl.trim(),
      },
      parser: (_) {},
    );
    return getInvitationsForProject(projectId);
  }

  @override
  Future<TenderInvitation> cancelInvitation({
    required String invitationId,
    required String reason,
  }) {
    return _client.post<TenderInvitation>(
      '/owner/tenders/invitations/$invitationId/withdraw',
      data: {'reason': reason.trim()},
      parser: (data) =>
          TenderInvitation.fromJson(data as Map<String, dynamic>),
    );
  }
}
