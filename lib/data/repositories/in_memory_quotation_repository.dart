import '../../core/money/money.dart';
import '../models/enums.dart';
import '../models/quotation.dart';
import 'in_memory_owner_store.dart';
import 'quotation_repository.dart';

/// Swappable in-memory [QuotationRepository] implementation backed by [InMemoryOwnerStore].
final class InMemoryQuotationRepository implements QuotationRepository {
  InMemoryQuotationRepository(this._store);

  final InMemoryOwnerStore _store;

  @override
  Future<List<Quotation>> getQuotationsForProject(String projectId) async {
    await _store.delay();
    final list = _store.quotations
        .where((q) => q.projectId == projectId)
        .toList();
    list.sort((a, b) => b.submittedAt.compareTo(a.submittedAt));
    return List<Quotation>.unmodifiable(list);
  }

  @override
  Future<List<Quotation>> getAllOwnerQuotations() async {
    await _store.delay();
    return List<Quotation>.unmodifiable(_store.quotations);
  }

  @override
  Future<Quotation?> getQuotationById(String quotationId) async {
    await _store.delay();
    for (final quote in _store.quotations) {
      if (quote.id == quotationId) return quote;
    }
    return null;
  }

  @override
  Future<List<QuotationLineItem>> getBoqLines(String quotationId) async {
    final quote = await getQuotationById(quotationId);
    return quote?.lineItems ?? const [];
  }

  @override
  Future<QuotationComparisonSummary> compareQuotations(String projectId) async {
    await _store.delay();
    final quotes = await getQuotationsForProject(projectId);
    if (quotes.isEmpty) {
      return QuotationComparisonSummary(
        projectId: projectId,
        bidCount: 0,
        unpricedQuoteCount: 0,
        advisoryHighlights: const ['No contractor quotations received yet.'],
      );
    }

    Money? lowest;
    Money? highest;
    int? shortest;
    int? longest;
    var unpricedCount = 0;

    for (final quote in quotes) {
      if (lowest == null || quote.totalAmount < lowest) {
        lowest = quote.totalAmount;
      }
      if (highest == null || quote.totalAmount > highest) {
        highest = quote.totalAmount;
      }
      if (shortest == null || quote.durationMonths < shortest) {
        shortest = quote.durationMonths;
      }
      if (longest == null || quote.durationMonths > longest) {
        longest = quote.durationMonths;
      }
      if (quote.hasUnpricedItems) {
        unpricedCount += 1;
      }
    }

    final highlights = <String>[];
    if (quotes.length >= 2 && lowest != null && highest != null) {
      final spread = highest - lowest;
      highlights.add(
        'Commercial spread across ${quotes.length} bids: ${spread.wholeMajorUnits} LKR difference between lowest and highest total.',
      );
    }
    if (unpricedCount > 0) {
      highlights.add(
        '$unpricedCount quotation(s) contain unpriced (null) BOQ items — verify exclusions before awarding.',
      );
    }
    if (shortest != null && longest != null && shortest != longest) {
      highlights.add(
        'Proposed duration ranges from $shortest to $longest months.',
      );
    }
    if (highlights.isEmpty) {
      highlights.add(
        'Single quotation ready for itemized BOQ & exclusion verification.',
      );
    }

    return QuotationComparisonSummary(
      projectId: projectId,
      bidCount: quotes.length,
      lowestBid: lowest,
      highestBid: highest,
      shortestDurationMonths: shortest,
      longestDurationMonths: longest,
      unpricedQuoteCount: unpricedCount,
      advisoryHighlights: highlights,
    );
  }

  @override
  Future<Quotation> postClarification({
    required String quotationId,
    required String senderName,
    required String message,
    String? attachmentName,
  }) async {
    await _store.delay();
    final trimmedMessage = message.trim();
    if (trimmedMessage.isEmpty) {
      throw ArgumentError('Clarification message cannot be empty.');
    }

    final index = _store.quotations.indexWhere((q) => q.id == quotationId);
    if (index == -1) {
      throw StateError('Quotation $quotationId not found.');
    }

    final quote = _store.quotations[index];
    final entry = QuotationClarification(
      id: _store.nextId('clar'),
      senderRole: 'Owner',
      senderName: senderName.trim().isEmpty ? 'Project Owner' : senderName,
      message: trimmedMessage,
      attachmentName: attachmentName,
      scopeVersion: quote.scopeVersion,
      timestamp: DateTime.now().toUtc(),
    );

    final updated = quote.copyWith(
      clarifications: [...quote.clarifications, entry],
    );
    _store.quotations[index] = updated;
    return updated;
  }

  @override
  Future<Quotation> acceptQuotation({
    required String projectId,
    required String quotationId,
  }) async {
    await _store.delay();
    final index = _store.quotations.indexWhere(
      (q) => q.id == quotationId && q.projectId == projectId,
    );
    if (index == -1) {
      throw StateError('Quotation $quotationId not found for $projectId.');
    }

    final target = _store.quotations[index];
    if (target.status == QuotationStatus.rejected ||
        target.status == QuotationStatus.withdrawn ||
        target.status == QuotationStatus.expired) {
      throw StateError(
        'Quotation ${target.id} in status ${target.status.name} cannot be accepted.',
      );
    }

    final accepted = target.copyWith(status: QuotationStatus.selected);
    _store.quotations[index] = accepted;

    // Mark competing submitted bids on the same project as notSelected
    for (var i = 0; i < _store.quotations.length; i++) {
      final q = _store.quotations[i];
      if (q.projectId == projectId &&
          q.id != quotationId &&
          (q.status == QuotationStatus.submitted ||
              q.status == QuotationStatus.underReview ||
              q.status == QuotationStatus.revised ||
              q.status == QuotationStatus.preferred)) {
        _store.quotations[i] = q.copyWith(status: QuotationStatus.notSelected);
      }
    }

    // Per SOURCE_RULE: selecting a quotation moves Project to `awarded`,
    // NOT `active`. Dual agreement confirmation activates the project.
    final projectIndex = _store.projects.indexWhere((p) => p.id == projectId);
    if (projectIndex != -1) {
      final project = _store.projects[projectIndex];
      _store.projects[projectIndex] = project.copyWith(
        status: ProjectStatus.awarded,
        awardedContractorId: target.contractorId,
        awardedContractorName: target.contractorName,
        originalContract: target.totalAmount,
        approvedContract: target.totalAmount,
        rowVersion: project.rowVersion + 1,
        lastUpdated: DateTime.now().toUtc(),
      );
    }

    return accepted;
  }

  @override
  Future<Quotation> requestRevision({
    required String quotationId,
    required String reason,
    required String ownerName,
  }) async {
    await _store.delay();
    final trimmedReason = reason.trim();
    if (trimmedReason.isEmpty) {
      throw ArgumentError('Revision feedback is required.');
    }

    final index = _store.quotations.indexWhere((q) => q.id == quotationId);
    if (index == -1) {
      throw StateError('Quotation $quotationId not found.');
    }

    final target = _store.quotations[index];
    final revisionEntry = QuotationClarification(
      id: _store.nextId('clar'),
      senderRole: 'Owner',
      senderName: ownerName.trim().isEmpty ? 'Project Owner' : ownerName,
      message: '[Revision Requested] $trimmedReason',
      scopeVersion: target.scopeVersion,
      timestamp: DateTime.now().toUtc(),
    );

    final updated = target.copyWith(
      status: QuotationStatus.revisionRequested,
      clarifications: [...target.clarifications, revisionEntry],
    );
    _store.quotations[index] = updated;
    return updated;
  }

  @override
  Future<Quotation> rejectQuotation({
    required String projectId,
    required String quotationId,
    required String reason,
  }) async {
    await _store.delay();
    final trimmedReason = reason.trim();
    if (trimmedReason.isEmpty) {
      throw ArgumentError('Rejection reason is required.');
    }

    final index = _store.quotations.indexWhere(
      (q) => q.id == quotationId && q.projectId == projectId,
    );
    if (index == -1) {
      throw StateError('Quotation $quotationId not found for $projectId.');
    }

    final target = _store.quotations[index];
    final rejectionEntry = QuotationClarification(
      id: _store.nextId('clar'),
      senderRole: 'Owner',
      senderName: 'Project Owner',
      message: '[Quotation Rejected] $trimmedReason',
      scopeVersion: target.scopeVersion,
      timestamp: DateTime.now().toUtc(),
    );

    final updated = target.copyWith(
      status: QuotationStatus.rejected,
      clarifications: [...target.clarifications, rejectionEntry],
    );
    _store.quotations[index] = updated;
    return updated;
  }
}
