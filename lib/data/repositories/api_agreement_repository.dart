import '../../core/network/api_client.dart';
import '../models/agreement.dart';
import 'agreement_repository.dart';

/// `.NET` ASP.NET Core API v2.4 implementation of [AgreementRepository].
final class ApiAgreementRepository implements AgreementRepository {
  ApiAgreementRepository(this._client);

  final ApiClient _client;

  @override
  Future<Agreement> getOrPrepareAgreement({
    required String projectId,
    String? quotationId,
  }) {
    final query = quotationId != null && quotationId.isNotEmpty
        ? '?quotationId=$quotationId'
        : '';
    return _client.get<Agreement>(
      '/owner/projects/$projectId/agreement$query',
      parser: (data) => Agreement.fromJson(data as Map<String, dynamic>),
    );
  }

  @override
  Future<Agreement> confirmAgreementAsOwner({
    required String projectId,
    required String agreementId,
    required int expectedVersion,
  }) {
    return _client.post<Agreement>(
      '/owner/projects/$projectId/agreements/$agreementId/confirm',
      data: {'expectedVersion': expectedVersion},
      parser: (data) => Agreement.fromJson(data as Map<String, dynamic>),
    );
  }

  @override
  Future<Agreement> returnAgreementForAmendment({
    required String projectId,
    required String agreementId,
    required String reason,
    required int expectedVersion,
  }) {
    return _client.post<Agreement>(
      '/owner/projects/$projectId/agreements/$agreementId/return',
      data: {
        'reason': reason.trim(),
        'expectedVersion': expectedVersion,
      },
      parser: (data) => Agreement.fromJson(data as Map<String, dynamic>),
    );
  }
}
