import '../../core/money/money.dart';
import '../../core/network/api_client.dart';
import '../models/variation.dart';
import 'variation_repository.dart';

/// `.NET` ASP.NET Core API v2.4 implementation of [VariationRepository].
final class ApiVariationRepository implements VariationRepository {
  ApiVariationRepository(this._client);

  final ApiClient _client;

  @override
  Future<List<VariationRequest>> getVariations(String projectId) {
    return _client.get<List<VariationRequest>>(
      '/projects/$projectId/variations',
      parser: (data) {
        final rawList = data is List
            ? data
            : (data as Map<String, dynamic>)['items'] as List<dynamic>? ??
                  const [];
        return rawList
            .whereType<Map<String, dynamic>>()
            .map(VariationRequest.fromJson)
            .toList(growable: false);
      },
    );
  }

  @override
  Future<VariationRequest?> getVariationById(
    String projectId,
    String variationId,
  ) {
    return _client.get<VariationRequest?>(
      '/projects/$projectId/variations/$variationId',
      parser: (data) => data is Map<String, dynamic>
          ? VariationRequest.fromJson(data)
          : null,
    );
  }

  @override
  Future<VariationRequest> requestVariation({
    required String projectId,
    required String workItem,
    required String description,
    required String reason,
    Money? estimatedCost,
    int? estimatedDays,
  }) {
    return _client.post<VariationRequest>(
      '/owner/projects/$projectId/variations',
      data: {
        'workItem': workItem.trim(),
        'description': description.trim(),
        'reason': reason.trim(),
        if (estimatedCost != null)
          'estimatedCostMinorUnits': estimatedCost.toJson(),
        'estimatedDays': ?estimatedDays,
      },
      parser: (data) =>
          VariationRequest.fromJson(data as Map<String, dynamic>),
    );
  }

  @override
  Future<VariationRequest> approveVariation({
    required String projectId,
    required String variationId,
    required int expectedVersion,
  }) {
    return _client.post<VariationRequest>(
      '/projects/$projectId/variations/$variationId/approve',
      data: {'expectedVersion': expectedVersion},
      parser: (data) =>
          VariationRequest.fromJson(data as Map<String, dynamic>),
    );
  }

  @override
  Future<VariationRequest> rejectVariation({
    required String projectId,
    required String variationId,
    required String reason,
    required int expectedVersion,
  }) {
    return _client.post<VariationRequest>(
      '/projects/$projectId/variations/$variationId/reject',
      data: {
        'rejectionReason': reason.trim(),
        'expectedVersion': expectedVersion,
      },
      parser: (data) =>
          VariationRequest.fromJson(data as Map<String, dynamic>),
    );
  }

  @override
  Future<VariationRequest> requestClarification({
    required String projectId,
    required String variationId,
    required String note,
    required int expectedVersion,
  }) {
    return _client.post<VariationRequest>(
      '/projects/$projectId/variations/$variationId/clarification',
      data: {
        'note': note.trim(),
        'expectedVersion': expectedVersion,
      },
      parser: (data) =>
          VariationRequest.fromJson(data as Map<String, dynamic>),
    );
  }

  @override
  Future<VariationRequest> withdrawVariation({
    required String projectId,
    required String variationId,
    required int expectedVersion,
  }) {
    return _client.post<VariationRequest>(
      '/projects/$projectId/variations/$variationId/withdraw',
      data: {'expectedVersion': expectedVersion},
      parser: (data) =>
          VariationRequest.fromJson(data as Map<String, dynamic>),
    );
  }
}
