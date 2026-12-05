import '../../core/money/money.dart';
import '../../core/network/api_client.dart';
import '../models/quotation.dart';
import 'quotation_repository.dart';

/// `.NET` ASP.NET Core API v2.4 implementation of [QuotationRepository].
final class ApiQuotationRepository implements QuotationRepository {
  ApiQuotationRepository(this._client);

  final ApiClient _client;

  @override
  Future<List<Quotation>> getQuotationsForProject(String projectId) {
    return _client.get<List<Quotation>>(
      '/owner/projects/$projectId/tenders/quotes',
      parser: (data) {
        final rawList = data is List
            ? data
            : (data as Map<String, dynamic>)['items'] as List<dynamic>? ??
                  const [];
        return rawList
            .whereType<Map<String, dynamic>>()
            .map(Quotation.fromJson)
            .toList(growable: false);
      },
    );
  }

  @override
  Future<List<Quotation>> getAllOwnerQuotations() {
    return _client.get<List<Quotation>>(
      '/owner/quotations',
      parser: (data) {
        final rawList = data is List
            ? data
            : (data as Map<String, dynamic>)['items'] as List<dynamic>? ??
                  const [];
        return rawList
            .whereType<Map<String, dynamic>>()
            .map(Quotation.fromJson)
            .toList(growable: false);
      },
    );
  }

  @override
  Future<Quotation?> getQuotationById(String quotationId) {
    return _client.get<Quotation?>(
      '/owner/quotations/$quotationId',
      parser: (data) =>
          data is Map<String, dynamic> ? Quotation.fromJson(data) : null,
    );
  }

  @override
  Future<QuotationComparisonSummary> compareQuotations(String projectId) async {
    final quotes = await getQuotationsForProject(projectId);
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
    await _client.post<void>(
      '/tender-clarifications',
      data: {
        'quotationId': quotationId,
        'messageText': message.trim(),
        'attachmentName': ?attachmentName,
      },
      parser: (_) {},
    );
    final refreshed = await getQuotationById(quotationId);
    if (refreshed == null) {
      throw StateError('Quotation $quotationId not found after clarification.');
    }
    return refreshed;
  }

  @override
  Future<Quotation> acceptQuotation({
    required String projectId,
    required String quotationId,
  }) async {
    await _client.post<void>(
      '/owner/projects/$projectId/tenders/current/quotes/$quotationId/award',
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
  }) async {
    await _client.post<void>(
      '/owner/quotations/$quotationId/request-revision',
      data: {'reason': reason.trim()},
      parser: (_) {},
    );
    final refreshed = await getQuotationById(quotationId);
    if (refreshed == null) {
      throw StateError('Quotation $quotationId not found after revision.');
    }
    return refreshed;
  }

  @override
  Future<Quotation> rejectQuotation({
    required String projectId,
    required String quotationId,
    required String reason,
  }) async {
    await _client.post<void>(
      '/owner/projects/$projectId/quotations/$quotationId/reject',
      data: {'reason': reason.trim()},
      parser: (_) {},
    );
    final refreshed = await getQuotationById(quotationId);
    if (refreshed == null) {
      throw StateError('Quotation $quotationId not found after rejection.');
    }
    return refreshed;
  }
}
