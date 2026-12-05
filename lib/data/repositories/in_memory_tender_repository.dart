import '../models/enums.dart';
import '../models/tender.dart';
import 'in_memory_owner_store.dart';
import 'tender_repository.dart';

/// Swappable in-memory [TenderRepository] implementation backed by [InMemoryOwnerStore].
final class InMemoryTenderRepository implements TenderRepository {
  InMemoryTenderRepository(this._store);

  final InMemoryOwnerStore _store;

  @override
  Future<List<TenderInvitation>> getInvitationsForProject(
    String projectId,
  ) async {
    await _store.delay();
    final list = _store.invitations
        .where((inv) => inv.projectId == projectId)
        .toList();
    return List<TenderInvitation>.unmodifiable(list);
  }

  @override
  Future<List<TenderInvitation>> getAllOwnerInvitations() async {
    await _store.delay();
    return List<TenderInvitation>.unmodifiable(_store.invitations);
  }

  @override
  Future<List<TenderInvitation>> dispatchCompetitiveTender(
    DispatchTenderRequest request,
  ) async {
    await _store.delay();
    final uniqueIds = request.contractorIds.toSet().toList();
    if (uniqueIds.length < 2 || uniqueIds.length > 3) {
      throw ArgumentError(
        'Competitive private tenders require between 2 and 3 distinct contractors.',
      );
    }

    final projectIndex = _store.projects.indexWhere(
      (p) => p.id == request.projectId,
    );
    if (projectIndex == -1) {
      throw StateError('Project ${request.projectId} not found.');
    }

    final project = _store.projects[projectIndex];
    final updatedAttachments = project.attachments
        .map(
          (attachment) => attachment.copyWith(
            isSharedWithContractors: request.sharedAttachmentIds.contains(
              attachment.id,
            ),
          ),
        )
        .toList(growable: false);

    final now = DateTime.now().toUtc();
    _store.projects[projectIndex] = project.copyWith(
      status: ProjectStatus.tendering,
      attachments: updatedAttachments,
      rowVersion: project.rowVersion + 1,
      lastUpdated: now,
    );

    // Replace previous draft/non-cancelled invitations for this project cleanly
    _store.invitations.removeWhere(
      (inv) =>
          inv.projectId == request.projectId &&
          inv.status != InvitationStatus.cancelled,
    );

    final created = <TenderInvitation>[];
    for (final contractorId in uniqueIds) {
      final contractor = _store.contractors.firstWhere(
        (c) => c.id == contractorId,
        orElse: () =>
            throw StateError('Contractor $contractorId not found.'),
      );
      final invitation = TenderInvitation(
        id: _store.nextId('inv'),
        projectId: project.id,
        contractorId: contractor.id,
        contractorName: contractor.name,
        contractorLocation: contractor.location,
        scopeVersion: project.scopeVersion,
        sentAt: now,
        expiresAt: now.add(Duration(days: request.responseWindowDays)),
        status: InvitationStatus.pendingResponse,
        isDirectRequest: false,
      );
      _store.invitations.add(invitation);
      created.add(invitation);
    }

    return List<TenderInvitation>.unmodifiable(created);
  }

  @override
  Future<TenderInvitation> dispatchDirectRequest({
    required String projectId,
    required String contractorId,
    required Set<String> sharedAttachmentIds,
  }) async {
    await _store.delay();
    final projectIndex = _store.projects.indexWhere((p) => p.id == projectId);
    if (projectIndex == -1) {
      throw StateError('Project $projectId not found.');
    }

    final contractor = _store.contractors.firstWhere(
      (c) => c.id == contractorId,
      orElse: () => throw StateError('Contractor $contractorId not found.'),
    );

    final project = _store.projects[projectIndex];
    final updatedAttachments = project.attachments
        .map(
          (attachment) => attachment.copyWith(
            isSharedWithContractors: sharedAttachmentIds.contains(
              attachment.id,
            ),
          ),
        )
        .toList(growable: false);

    final now = DateTime.now().toUtc();
    _store.projects[projectIndex] = project.copyWith(
      status: ProjectStatus.directRequest,
      attachments: updatedAttachments,
      rowVersion: project.rowVersion + 1,
      lastUpdated: now,
    );

    final invitation = TenderInvitation(
      id: _store.nextId('inv'),
      projectId: projectId,
      contractorId: contractor.id,
      contractorName: contractor.name,
      contractorLocation: contractor.location,
      scopeVersion: project.scopeVersion,
      sentAt: now,
      expiresAt: now.add(const Duration(days: 5)),
      status: InvitationStatus.pendingResponse,
      isDirectRequest: true,
    );
    _store.invitations.add(invitation);
    return invitation;
  }

  @override
  Future<List<TenderInvitation>> issueScopeAddendum({
    required String projectId,
    required String note,
    String? documentUrl,
  }) async {
    await _store.delay();
    final trimmedNote = note.trim();
    if (trimmedNote.isEmpty) {
      throw ArgumentError('Addendum note cannot be empty.');
    }

    final projectIndex = _store.projects.indexWhere((p) => p.id == projectId);
    if (projectIndex == -1) {
      throw StateError('Project $projectId not found.');
    }

    final project = _store.projects[projectIndex];
    final nextScopeVersion = project.scopeVersion + 1;
    final now = DateTime.now().toUtc();

    _store.projects[projectIndex] = project.copyWith(
      scopeVersion: nextScopeVersion,
      rowVersion: project.rowVersion + 1,
      lastUpdated: now,
    );

    final addendum = TenderAddendum(
      id: _store.nextId('add'),
      version: nextScopeVersion,
      note: trimmedNote,
      documentUrl: documentUrl?.trim().isEmpty == true
          ? null
          : documentUrl?.trim(),
      issuedAt: now,
    );

    final updated = <TenderInvitation>[];
    for (var i = 0; i < _store.invitations.length; i++) {
      final inv = _store.invitations[i];
      if (inv.projectId != projectId) continue;
      final isActive =
          inv.status != InvitationStatus.cancelled &&
          inv.status != InvitationStatus.declined &&
          inv.status != InvitationStatus.expired;
      if (isActive) {
        final nextInv = TenderInvitation(
          id: inv.id,
          projectId: inv.projectId,
          contractorId: inv.contractorId,
          contractorName: inv.contractorName,
          contractorLocation: inv.contractorLocation,
          scopeVersion: nextScopeVersion,
          sentAt: inv.sentAt,
          expiresAt: inv.expiresAt,
          status: inv.status,
          isDirectRequest: inv.isDirectRequest,
          declineReason: inv.declineReason,
          cancellationReason: inv.cancellationReason,
          addenda: [...inv.addenda, addendum],
        );
        _store.invitations[i] = nextInv;
        updated.add(nextInv);
      } else {
        updated.add(inv);
      }
    }

    return List<TenderInvitation>.unmodifiable(updated);
  }

  @override
  Future<List<TenderAddendum>> getTenderAddenda(String tenderId) async {
    await _store.delay();
    for (final inv in _store.invitations) {
      if (inv.tenderRoundId == tenderId || inv.projectId == tenderId) {
        return inv.addenda;
      }
    }
    return const [];
  }

  @override
  Future<void> cancelTender({
    required String projectId,
    required String tenderId,
    required String reason,
  }) async {
    await _store.delay();
    for (var i = 0; i < _store.invitations.length; i++) {
      final inv = _store.invitations[i];
      if (inv.projectId == projectId) {
        _store.invitations[i] = inv.copyWith(
          status: InvitationStatus.cancelled,
          cancellationReason: reason.trim(),
        );
      }
    }
  }

  @override
  Future<TenderInvitation> cancelInvitation({
    required String invitationId,
    required String reason,
    String? projectId,
    String? tenderId,
  }) async {
    await _store.delay();
    final trimmedReason = reason.trim();
    if (trimmedReason.isEmpty) {
      throw ArgumentError('Cancellation reason is required.');
    }

    final index = _store.invitations.indexWhere((i) => i.id == invitationId);
    if (index == -1) {
      throw StateError('Invitation $invitationId not found.');
    }

    final existing = _store.invitations[index];
    final cancelled = existing.copyWith(
      status: InvitationStatus.cancelled,
      cancellationReason: trimmedReason,
    );
    _store.invitations[index] = cancelled;

    final remainingActive = _store.invitations.any(
      (inv) =>
          inv.projectId == existing.projectId &&
          inv.status != InvitationStatus.cancelled &&
          inv.status != InvitationStatus.declined &&
          inv.status != InvitationStatus.expired,
    );

    if (existing.isDirectRequest || !remainingActive) {
      final projectIndex = _store.projects.indexWhere(
        (p) => p.id == existing.projectId,
      );
      if (projectIndex != -1) {
        final project = _store.projects[projectIndex];
        if (project.status == ProjectStatus.tendering ||
            project.status == ProjectStatus.directRequest) {
          _store.projects[projectIndex] = project.copyWith(
            status: ProjectStatus.draft,
            rowVersion: project.rowVersion + 1,
            lastUpdated: DateTime.now().toUtc(),
          );
        }
      }
    }

    return cancelled;
  }
}
