import '../../core/money/money.dart';
import '../models/enums.dart';
import '../models/variation.dart';
import 'in_memory_owner_store.dart';
import 'variation_repository.dart';

/// Swappable in-memory [VariationRepository] backed by [InMemoryOwnerStore].
final class InMemoryVariationRepository implements VariationRepository {
  InMemoryVariationRepository(this._store);

  final InMemoryOwnerStore _store;

  @override
  Future<List<VariationRequest>> getVariations(String projectId) async {
    await _store.delay();
    return _store.variations
        .where((v) => v.projectId == projectId)
        .toList(growable: false);
  }

  @override
  Future<VariationRequest?> getVariationById(
    String projectId,
    String variationId,
  ) async {
    await _store.delay();
    return _store.variations
        .where((v) => v.projectId == projectId && v.id == variationId)
        .firstOrNull;
  }

  @override
  Future<VariationRequest> requestVariation({
    required String projectId,
    required String workItem,
    required String description,
    required String reason,
    Money? estimatedCost,
    int? estimatedDays,
  }) async {
    await _store.delay();
    if (workItem.trim().isEmpty ||
        description.trim().isEmpty ||
        reason.trim().isEmpty) {
      throw ArgumentError('Work item, description, and reason are required.');
    }

    final created = VariationRequest(
      id: _store.nextId('var'),
      projectId: projectId,
      originRole: 'Owner',
      workItem: workItem.trim(),
      description: description.trim(),
      reason: reason.trim(),
      status: VariationStatus.assessmentPending,
      assessedCostImpact: estimatedCost,
      assessedTimeImpactDays: estimatedDays,
      appliedToContract: false,
      createdAt: DateTime.now().toUtc(),
      rowVersion: 1,
    );
    _store.variations.insert(0, created);
    return created;
  }

  @override
  Future<VariationRequest> approveVariation({
    required String projectId,
    required String variationId,
    required int expectedVersion,
  }) async {
    await _store.delay();
    final idx = _store.variations.indexWhere(
      (v) => v.projectId == projectId && v.id == variationId,
    );
    if (idx < 0) {
      throw StateError('Variation $variationId not found.');
    }

    final current = _store.variations[idx];
    if (current.rowVersion != expectedVersion) {
      throw StateError('Variation version conflict. Please refresh.');
    }
    if (current.status != VariationStatus.assessed &&
        current.status != VariationStatus.proposed) {
      throw StateError(
        'Only assessed or contractor-proposed variations can be approved.',
      );
    }

    final applyNow = !current.appliedToContract;
    final updated = current.copyWith(
      status: VariationStatus.approved,
      appliedToContract: true,
      rowVersion: current.rowVersion + 1,
    );
    _store.variations[idx] = updated;

    // One-time contract baseline adjustment invariant.
    if (applyNow && current.assessedCostImpact != null) {
      final pIdx = _store.projects.indexWhere((p) => p.id == projectId);
      if (pIdx >= 0) {
        final project = _store.projects[pIdx];
        final base = project.approvedContract.isPositive
            ? project.approvedContract
            : project.originalContract;
        _store.projects[pIdx] = project.copyWith(
          approvedContract: base + current.assessedCostImpact!,
          rowVersion: project.rowVersion + 1,
          lastUpdated: DateTime.now().toUtc(),
        );
      }
    }
    return updated;
  }

  @override
  Future<VariationRequest> rejectVariation({
    required String projectId,
    required String variationId,
    required String reason,
    required int expectedVersion,
  }) async {
    await _store.delay();
    if (reason.trim().isEmpty) {
      throw ArgumentError('Rejection reason is required.');
    }
    final idx = _store.variations.indexWhere(
      (v) => v.projectId == projectId && v.id == variationId,
    );
    if (idx < 0) {
      throw StateError('Variation $variationId not found.');
    }
    final current = _store.variations[idx];
    if (current.rowVersion != expectedVersion) {
      throw StateError('Variation version conflict. Please refresh.');
    }
    final updated = current.copyWith(
      status: VariationStatus.rejected,
      ownerClarificationNotes: reason.trim(),
      rowVersion: current.rowVersion + 1,
    );
    _store.variations[idx] = updated;
    return updated;
  }

  @override
  Future<VariationRequest> requestClarification({
    required String projectId,
    required String variationId,
    required String note,
    required int expectedVersion,
  }) async {
    await _store.delay();
    if (note.trim().isEmpty) {
      throw ArgumentError('Clarification note is required.');
    }
    final idx = _store.variations.indexWhere(
      (v) => v.projectId == projectId && v.id == variationId,
    );
    if (idx < 0) {
      throw StateError('Variation $variationId not found.');
    }
    final current = _store.variations[idx];
    if (current.rowVersion != expectedVersion) {
      throw StateError('Variation version conflict. Please refresh.');
    }
    final updated = current.copyWith(
      status: VariationStatus.clarificationRequested,
      ownerClarificationNotes: note.trim(),
      rowVersion: current.rowVersion + 1,
    );
    _store.variations[idx] = updated;
    return updated;
  }

  @override
  Future<VariationRequest> withdrawVariation({
    required String projectId,
    required String variationId,
    required int expectedVersion,
  }) async {
    await _store.delay();
    final idx = _store.variations.indexWhere(
      (v) => v.projectId == projectId && v.id == variationId,
    );
    if (idx < 0) {
      throw StateError('Variation $variationId not found.');
    }
    final current = _store.variations[idx];
    if (current.rowVersion != expectedVersion) {
      throw StateError('Variation version conflict. Please refresh.');
    }
    if (current.originRole != 'Owner' ||
        current.status == VariationStatus.approved) {
      throw StateError(
        'Only non-approved Owner-initiated requests can be withdrawn.',
      );
    }
    final updated = current.copyWith(
      status: VariationStatus.withdrawn,
      rowVersion: current.rowVersion + 1,
    );
    _store.variations[idx] = updated;
    return updated;
  }
}
