import '../../core/network/api_client.dart';
import '../models/handover.dart';
import 'handover_repository.dart';

/// `.NET` ASP.NET Core API v2.4 implementation of [HandoverRepository].
final class ApiHandoverRepository implements HandoverRepository {
  ApiHandoverRepository(this._client);

  final ApiClient _client;

  @override
  Future<DigitalHandover?> getHandover(String projectId) {
    return _client.get<DigitalHandover?>(
      '/owner/projects/$projectId/handover',
      parser: (data) =>
          data is Map<String, dynamic> ? DigitalHandover.fromJson(data) : null,
    );
  }

  @override
  Future<DigitalHandover> acknowledgeHandover({
    required String projectId,
    required String handoverId,
    required int expectedVersion,
  }) {
    return _client.post<DigitalHandover>(
      '/owner/projects/$projectId/handover/accept',
      data: {
        'handoverId': handoverId,
        'expectedVersion': expectedVersion,
      },
      parser: (data) => DigitalHandover.fromJson(data as Map<String, dynamic>),
    );
  }

  @override
  Future<DigitalHandover> returnHandoverForRectification({
    required String projectId,
    required String handoverId,
    required String reason,
    required int expectedVersion,
  }) {
    return _client.post<DigitalHandover>(
      '/owner/projects/$projectId/handover/return',
      data: {
        'handoverId': handoverId,
        'reason': reason.trim(),
        'expectedVersion': expectedVersion,
      },
      parser: (data) => DigitalHandover.fromJson(data as Map<String, dynamic>),
    );
  }

  @override
  Future<DigitalHandover> submitContractorReview({
    required String projectId,
    required String handoverId,
    required double rating,
    required String comment,
  }) {
    return _client.post<DigitalHandover>(
      '/owner/projects/$projectId/handover/review',
      data: {
        'handoverId': handoverId,
        'rating': rating,
        'comment': comment.trim(),
      },
      parser: (data) => DigitalHandover.fromJson(data as Map<String, dynamic>),
    );
  }
}
