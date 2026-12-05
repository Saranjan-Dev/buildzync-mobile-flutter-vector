import '../../core/money/money.dart';
import '../models/agreement.dart';
import '../models/enums.dart';
import 'agreement_repository.dart';
import 'in_memory_owner_store.dart';

/// Swappable in-memory [AgreementRepository] backed by [InMemoryOwnerStore].
final class InMemoryAgreementRepository implements AgreementRepository {
  InMemoryAgreementRepository(this._store);

  final InMemoryOwnerStore _store;

  @override
  Future<Agreement> getOrPrepareAgreement({
    required String projectId,
    String? quotationId,
  }) async {
    await _store.delay();

    for (final existing in _store.agreements) {
      if (existing.projectId == projectId &&
          (quotationId == null ||
              quotationId.isEmpty ||
              existing.quotationId == quotationId)) {
        return existing;
      }
    }

    final projectIndex = _store.projects.indexWhere((p) => p.id == projectId);
    if (projectIndex < 0) {
      throw StateError('Project $projectId not found.');
    }
    final project = _store.projects[projectIndex];

    final quote = _store.quotations.where((q) {
      if (quotationId != null && quotationId.isNotEmpty) {
        return q.id == quotationId;
      }
      return q.projectId == projectId && q.status == QuotationStatus.selected;
    }).firstOrNull;

    final contractorId =
        quote?.contractorId ?? project.awardedContractorId ?? 'org_apex';
    final contractorName =
        quote?.contractorName ??
        project.awardedContractorName ??
        'Awarded Contractor';
    final agreedTotal = quote?.totalAmount ??
        (project.approvedContract.isPositive
            ? project.approvedContract
            : project.ownerBudget);

    final prepared = Agreement(
      id: _store.nextId('agr'),
      projectId: projectId,
      quotationId: quote?.id ?? 'direct_${project.id}',
      quoteVersion: quote?.version ?? 1,
      contractorId: contractorId,
      contractorName: contractorName,
      version: 1,
      agreedTotal: agreedTotal.isPositive ? agreedTotal : Money.zero(),
      agreementDocumentName:
          'BuildZync_Contract_Agreement_${project.id}_v1.pdf',
      ownerConfirmed: false,
      // Contractor PM has already pre-confirmed the awarded quote version in this
      // local flow so Owner digital confirmation completes the dual-sign-off gate.
      contractorConfirmed: true,
      contractorConfirmedAt: DateTime.now().toUtc().subtract(
        const Duration(hours: 2),
      ),
      isActivated: project.status == ProjectStatus.active,
      rowVersion: 1,
    );

    _store.agreements.add(prepared);
    return prepared;
  }

  @override
  Future<Agreement> confirmAgreementAsOwner({
    required String projectId,
    required String agreementId,
    required int expectedVersion,
  }) async {
    await _store.delay();
    final idx = _store.agreements.indexWhere(
      (a) => a.id == agreementId && a.projectId == projectId,
    );
    if (idx < 0) {
      throw StateError('Agreement $agreementId not found.');
    }
    final current = _store.agreements[idx];
    if (current.rowVersion != expectedVersion) {
      throw StateError(
        'Agreement was updated concurrently. Please reload and review the latest version.',
      );
    }

    final now = DateTime.now().toUtc();
    final bothConfirmed = current.contractorConfirmed;
    final updated = current.copyWith(
      ownerConfirmed: true,
      ownerConfirmedAt: now,
      isActivated: bothConfirmed,
      rowVersion: current.rowVersion + 1,
    );
    _store.agreements[idx] = updated;

    // Authoritative Project -> ACTIVE promotion ONLY when both parties confirmed.
    if (updated.isBothPartiesConfirmed) {
      final pIdx = _store.projects.indexWhere((p) => p.id == projectId);
      if (pIdx >= 0) {
        final project = _store.projects[pIdx];
        _store.projects[pIdx] = project.copyWith(
          status: ProjectStatus.active,
          awardedContractorId: updated.contractorId,
          awardedContractorName: updated.contractorName,
          originalContract: project.originalContract.isPositive
              ? project.originalContract
              : updated.agreedTotal,
          approvedContract: updated.agreedTotal,
          rowVersion: project.rowVersion + 1,
          lastUpdated: now,
        );
      }
    }

    return updated;
  }

  @override
  Future<Agreement> returnAgreementForAmendment({
    required String projectId,
    required String agreementId,
    required String reason,
    required int expectedVersion,
  }) async {
    await _store.delay();
    final trimmed = reason.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('Amendment reason is required.');
    }
    final idx = _store.agreements.indexWhere(
      (a) => a.id == agreementId && a.projectId == projectId,
    );
    if (idx < 0) {
      throw StateError('Agreement $agreementId not found.');
    }
    final current = _store.agreements[idx];
    if (current.rowVersion != expectedVersion) {
      throw StateError('Agreement version mismatch. Please reload.');
    }

    final revised = Agreement(
      id: current.id,
      projectId: current.projectId,
      quotationId: current.quotationId,
      quoteVersion: current.quoteVersion,
      contractorId: current.contractorId,
      contractorName: current.contractorName,
      version: current.version + 1,
      agreedTotal: current.agreedTotal,
      agreementDocumentName:
          'BuildZync_Contract_Agreement_${current.projectId}_v${current.version + 1}.pdf',
      ownerConfirmed: false,
      contractorConfirmed: false,
      isActivated: false,
      declineReason: trimmed,
      rowVersion: current.rowVersion + 1,
    );
    _store.agreements[idx] = revised;
    return revised;
  }
}
