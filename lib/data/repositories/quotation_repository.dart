import 'package:flutter/foundation.dart';

import '../../core/money/money.dart';
import '../models/quotation.dart';

/// Advisory quotation comparison summary (`OWN-AI-04`, `OWN-SCR-015`).
@immutable
final class QuotationComparisonSummary {
  const QuotationComparisonSummary({
    required this.projectId,
    required this.bidCount,
    this.lowestBid,
    this.highestBid,
    this.shortestDurationMonths,
    this.longestDurationMonths,
    required this.unpricedQuoteCount,
    this.advisoryHighlights = const [],
  });

  final String projectId;
  final int bidCount;
  final Money? lowestBid;
  final Money? highestBid;
  final int? shortestDurationMonths;
  final int? longestDurationMonths;
  final int unpricedQuoteCount;
  final List<String> advisoryHighlights;
}

/// Contract for Owner quotation inbox, comparison & commercial decisions (`OWN-SCR-015`, `016`).
abstract interface class QuotationRepository {
  Future<List<Quotation>> getQuotationsForProject(String projectId);

  Future<List<Quotation>> getAllOwnerQuotations();

  Future<Quotation?> getQuotationById(String quotationId);

  Future<List<QuotationLineItem>> getBoqLines(String quotationId);

  Future<QuotationComparisonSummary> compareQuotations(String projectId);

  Future<Quotation> postClarification({
    required String quotationId,
    required String senderName,
    required String message,
    String? attachmentName,
  });

  /// Accepts/awards a submitted quotation. Moves project to `awarded` (NOT `active`);
  /// activation occurs only after dual agreement confirmation (`OWN-SCR-017`).
  Future<Quotation> acceptQuotation({
    required String projectId,
    required String quotationId,
  });

  /// Requests a revised BOQ submission from the contractor with mandatory feedback.
  Future<Quotation> requestRevision({
    required String quotationId,
    required String reason,
    required String ownerName,
  });

  /// Rejects a contractor quotation with mandatory reason.
  Future<Quotation> rejectQuotation({
    required String projectId,
    required String quotationId,
    required String reason,
  });
}
