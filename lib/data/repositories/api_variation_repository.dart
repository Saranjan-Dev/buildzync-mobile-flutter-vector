import '../../core/money/money.dart';
import '../../core/network/api_client.dart';
import '../models/variation.dart';
import 'variation_repository.dart';

/// Live `.NET` ASP.NET Core Web API implementation of [VariationRepository].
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
            : (data is Map<String, dynamic>
                  ? data['items'] as List<dynamic>? ?? const []
                  : const []);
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
    final combinedDesc = reason.trim().isNotEmpty
        ? '${description.trim()}\nReason: ${reason.trim()}'
        : description.trim();
    return _client.post<VariationRequest>(
      '/owner/projects/$projectId/variations',
      data: {
        'title': workItem.trim(),
        'description': combinedDesc,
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
      '/owner/projects/$projectId/variations/$variationId/approve',
      data: {'expectedRowVersion': expectedVersion},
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
        'expectedRowVersion': expectedVersion,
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
  }) async {
    await _client.post<void>(
      '/projects/$projectId/messages',
      data: {'text': '[Variation Clarification] ${note.trim()}'},
      parser: (_) {},
    );
    final refreshed = await getVariationById(projectId, variationId);
    if (refreshed == null) {
      throw StateError('Variation $variationId not found.');
    }
    return refreshed;
  }

  @override
  Future<VariationRequest> withdrawVariation({
    required String projectId,
    required String variationId,
    required int expectedVersion,
  }) {
    return rejectVariation(
      projectId: projectId,
      variationId: variationId,
      reason: 'Withdrawn by Project Owner',
      expectedVersion: expectedVersion,
    );
  }
}
