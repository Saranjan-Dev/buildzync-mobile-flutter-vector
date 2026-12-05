import '../../core/network/api_client.dart';
import '../../core/network/api_exception.dart';
import '../models/handover.dart';
import 'handover_repository.dart';

/// Live `.NET` ASP.NET Core Web API implementation of [HandoverRepository].
final class ApiHandoverRepository implements HandoverRepository {
  ApiHandoverRepository(this._client);

  final ApiClient _client;

  @override
  Future<DigitalHandover?> getHandover(String projectId) async {
    try {
      return await _client.get<DigitalHandover?>(
        '/projects/$projectId/handover',
        parser: (data) => data is Map<String, dynamic>
            ? DigitalHandover.fromJson(data)
            : null,
      );
    } on NotFoundException {
      return null;
    }
  }

  @override
  Future<DigitalHandover> acknowledgeHandover({
    required String projectId,
    required String handoverId,
    required int expectedVersion,
  }) {
    return _client.post<DigitalHandover>(
      '/owner/projects/$projectId/handover/accept',
      data: {'expectedRowVersion': expectedVersion},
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
        'returnReason': reason.trim(),
        'expectedRowVersion': expectedVersion,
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
  }) async {
    final current = await getHandover(projectId);
    if (current == null) {
      throw StateError('Handover $handoverId not found.');
    }
    return current.copyWith(
      ownerRating: rating,
      ownerReviewComment: comment.trim(),
      ownerReviewedAt: DateTime.now().toUtc(),
    );
  }
}
