import 'package:flutter/foundation.dart';

import '../models/tender.dart';

/// Payload for dispatching a competitive private tender to 2–3 contractors (`OWN-SCR-013`).
@immutable
final class DispatchTenderRequest {
  const DispatchTenderRequest({
    required this.projectId,
    required this.contractorIds,
    this.sharedAttachmentIds = const {},
    this.responseWindowDays = 5,
  });

  final String projectId;
  final List<String> contractorIds;
  final Set<String> sharedAttachmentIds;
  final int responseWindowDays;

  Map<String, dynamic> toJson() => {
    'projectId': projectId,
    'contractorIds': contractorIds,
    'sharedAttachmentIds': sharedAttachmentIds.toList(),
    'responseWindowDays': responseWindowDays,
  };
}

/// Contract for private tender dispatch, addenda & tracking (`OWN-SCR-013`, `014`).
abstract interface class TenderRepository {
  Future<List<TenderInvitation>> getInvitationsForProject(String projectId);

  Future<List<TenderInvitation>> getAllOwnerInvitations();

  /// Dispatches a competitive tender enforcing 2–3 distinct verified contractors.
  Future<List<TenderInvitation>> dispatchCompetitiveTender(
    DispatchTenderRequest request,
  );

  /// Dispatches a direct private quotation request to exactly 1 contractor.
  Future<TenderInvitation> dispatchDirectRequest({
    required String projectId,
    required String contractorId,
    required Set<String> sharedAttachmentIds,
  });

  /// Broadcasts a scoped addendum to all active invitations for a project.
  Future<List<TenderInvitation>> issueScopeAddendum({
    required String projectId,
    required String note,
    String? documentUrl,
  });

  /// Lists all addenda for a tender round.
  Future<List<TenderAddendum>> getTenderAddenda(String tenderId);

  /// Cancels an open tender round prior to award.
  Future<void> cancelTender({
    required String projectId,
    required String tenderId,
    required String reason,
  });

  /// Cancels an invitation (or direct request) with a mandatory Owner reason.
  Future<TenderInvitation> cancelInvitation({
    required String invitationId,
    required String reason,
    String? projectId,
    String? tenderId,
  });
}
