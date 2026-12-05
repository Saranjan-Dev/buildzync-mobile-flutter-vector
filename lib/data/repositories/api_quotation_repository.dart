import '../../core/money/money.dart';
import '../../core/network/api_client.dart';
import '../models/enums.dart';
import '../models/quotation.dart';
import 'quotation_repository.dart';

/// Live `.NET` ASP.NET Core Web API implementation of [QuotationRepository].
final class ApiQuotationRepository implements QuotationRepository {
  ApiQuotationRepository(this._client);

  final ApiClient _client;

  @override
  Future<List<Quotation>> getQuotationsForProject(String projectId) async {
    final tenders = await _listProjectTenders(projectId);
    if (tenders.isEmpty) return const [];

    final allQuotes = <Quotation>[];
    for (final tender in tenders) {
      final tenderId = tender['id'] as String? ?? '';
      if (tenderId.isEmpty) continue;
      final quotes = await _client.get<List<Quotation>>(
        '/owner/projects/$projectId/tenders/$tenderId/quotes',
        parser: (data) {
          final rawList = data is List
              ? data
              : (data is Map<String, dynamic>
                    ? data['items'] as List<dynamic>? ?? const []
                    : const []);
          return rawList
              .whereType<Map<String, dynamic>>()
              .map(Quotation.fromJson)
              .toList(growable: false);
        },
      );
      allQuotes.addAll(quotes);
    }
    allQuotes.sort((a, b) => b.submittedAt.compareTo(a.submittedAt));
    return List<Quotation>.unmodifiable(allQuotes);
  }

  @override
  Future<List<Quotation>> getAllOwnerQuotations() async {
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

    final allQuotes = <Quotation>[];
    for (final proj in projects) {
      final projectId = proj['id'] as String? ?? '';
      if (projectId.isEmpty) continue;
      final status = ProjectStatus.fromJson(proj['status']);
      if (status == ProjectStatus.draft || status == ProjectStatus.tenderReady) {
        continue;
      }
      try {
        final quotes = await getQuotationsForProject(projectId);
        allQuotes.addAll(quotes);
      } catch (_) {
        // Isolate per-project fetch failures so dashboard never crashes.
      }
    }
    return List<Quotation>.unmodifiable(allQuotes);
  }

  @override
  Future<Quotation?> getQuotationById(String quotationId) async {
    final quote = await _client.get<Quotation?>(
      '/owner/quotations/$quotationId',
      parser: (data) =>
          data is Map<String, dynamic> ? Quotation.fromJson(data) : null,
    );
    if (quote == null) return null;
    if (quote.lineItems.isEmpty) {
      try {
        final lines = await getBoqLines(quotationId);
        if (lines.isNotEmpty) {
          return quote.copyWith(lineItems: lines);
        }
      } catch (_) {
        // Fallback safely if boq-lines fails.
      }
    }
    return quote;
  }

  @override
  Future<List<QuotationLineItem>> getBoqLines(String quotationId) {
    return _client.get<List<QuotationLineItem>>(
      '/quotations/$quotationId/boq-lines',
      parser: (data) {
        final rawList = data is List
            ? data
            : (data is Map<String, dynamic>
                  ? data['items'] as List<dynamic>? ?? const []
                  : const []);
        return rawList
            .whereType<Map<String, dynamic>>()
            .map(QuotationLineItem.fromJson)
            .toList(growable: false);
      },
    );
  }

  @override
  Future<QuotationComparisonSummary> compareQuotations(
    String projectId,
  ) async {
    final tenders = await _listProjectTenders(projectId);
    if (tenders.isNotEmpty) {
      final tenderId = tenders.first['id'] as String? ?? '';
      if (tenderId.isNotEmpty) {
        try {
          final matrix = await _client.get<Map<String, dynamic>>(
            '/owner/projects/$projectId/tenders/$tenderId/bids-comparison',
            parser: (data) =>
                data is Map<String, dynamic> ? data : const <String, dynamic>{},
          );
          final bidders = (matrix['bidders'] as List<dynamic>? ?? const [])
              .whereType<Map<String, dynamic>>()
              .toList(growable: false);
          if (bidders.isNotEmpty) {
            return _summarizeBidders(projectId, bidders);
          }
        } catch (_) {
          // Fall back to client-side summary over quotes list.
        }
      }
    }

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

    return QuotationComparisonSummary(
      projectId: projectId,
      bidCount: quotes.length,
      lowestBid: lowest,
      highestBid: highest,
      shortestDurationMonths: shortest,
      longestDurationMonths: longest,
      unpricedQuoteCount: unpricedCount,
      advisoryHighlights: [
        if (unpricedCount > 0)
          '$unpricedCount quotation(s) include unpriced BOQ items.',
      ],
    );
  }

  @override
  Future<Quotation> postClarification({
    required String quotationId,
    required String senderName,
    required String message,
    String? attachmentName,
  }) async {
    final current = await getQuotationById(quotationId);
    if (current == null) {
      throw StateError('Quotation $quotationId not found.');
    }
    try {
      await _client.post<void>(
        '/projects/${current.projectId}/messages',
        data: {
          'text': '[Quotation Clarification v${current.version}] ${message.trim()}',
          if (attachmentName != null && attachmentName.trim().isNotEmpty)
            'attachmentUrl': attachmentName.trim(),
        },
        parser: (_) {},
      );
    } catch (_) {
      // Pre-award project messages may be gated until agreement activation.
    }
    return (await getQuotationById(quotationId)) ?? current;
  }

  @override
  Future<Quotation> acceptQuotation({
    required String projectId,
    required String quotationId,
  }) async {
    var tenderId = (await getQuotationById(quotationId))?.tenderRoundId ?? '';
    if (tenderId.isEmpty) {
      final tenders = await _listProjectTenders(projectId);
      if (tenders.isNotEmpty) {
        tenderId = tenders.first['id'] as String? ?? '';
      }
    }
    if (tenderId.isEmpty) {
      throw StateError('No tender round found for quotation $quotationId.');
    }

    await _client.post<void>(
      '/owner/projects/$projectId/tenders/$tenderId/quotes/$quotationId/award',
      data: const <String, dynamic>{},
      parser: (_) {},
    );

    final refreshed = await getQuotationById(quotationId);
    if (refreshed == null) {
      throw StateError('Quotation $quotationId not found after award.');
    }
    return refreshed;
  }

  @override
  Future<Quotation> requestRevision({
    required String quotationId,
    required String reason,
    required String ownerName,
  }) {
    return _client.post<Quotation>(
      '/owner/quotations/$quotationId/request-revision',
      data: {'reason': reason.trim()},
      parser: (data) => Quotation.fromJson(data as Map<String, dynamic>),
    );
  }

  @override
  Future<Quotation> rejectQuotation({
    required String projectId,
    required String quotationId,
    required String reason,
  }) {
    return _client.post<Quotation>(
      '/owner/quotations/$quotationId/reject',
      data: {'reason': reason.trim()},
      parser: (data) => Quotation.fromJson(data as Map<String, dynamic>),
    );
  }

  Future<List<Map<String, dynamic>>> _listProjectTenders(String projectId) {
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

  QuotationComparisonSummary _summarizeBidders(
    String projectId,
    List<Map<String, dynamic>> bidders,
  ) {
    Money? lowest;
    Money? highest;
    int? shortest;
    int? longest;
    var unpricedCount = 0;

    for (final bidder in bidders) {
      final total =
          Money.tryFromJson(bidder['totalBidMinorUnits']) ?? Money.zero();
      final duration = (bidder['proposedDurationMonths'] as num?)?.toInt() ?? 0;
      final unpriced = (bidder['unpricedLineCount'] as num?)?.toInt() ?? 0;
      if (lowest == null || total < lowest) lowest = total;
      if (highest == null || total > highest) highest = total;
      if (shortest == null || duration < shortest) shortest = duration;
      if (longest == null || duration > longest) longest = duration;
      if (unpriced > 0) unpricedCount += 1;
    }

    return QuotationComparisonSummary(
      projectId: projectId,
      bidCount: bidders.length,
      lowestBid: lowest,
      highestBid: highest,
      shortestDurationMonths: shortest,
      longestDurationMonths: longest,
      unpricedQuoteCount: unpricedCount,
      advisoryHighlights: [
        if (unpricedCount > 0)
          '$unpricedCount quotation(s) include unpriced BOQ items.',
      ],
    );
  }
}
