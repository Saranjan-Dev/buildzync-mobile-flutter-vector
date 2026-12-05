import '../../core/network/api_client.dart';
import '../models/agreement.dart';
import 'agreement_repository.dart';

/// Live `.NET` ASP.NET Core Web API implementation of [AgreementRepository].
final class ApiAgreementRepository implements AgreementRepository {
  ApiAgreementRepository(this._client);

  final ApiClient _client;

  @override
  Future<Agreement> getOrPrepareAgreement({
    required String projectId,
    String? quotationId,
  }) async {
    final list = await _client.get<List<Map<String, dynamic>>>(
      '/projects/$projectId/agreements',
      parser: (data) {
        final rawList = data is List
            ? data
            : (data is Map<String, dynamic>
                  ? data['items'] as List<dynamic>? ?? const []
                  : const []);
        return rawList.whereType<Map<String, dynamic>>().toList(growable: false);
      },
    );

    if (list.isEmpty) {
      throw StateError('No agreement draft found for project $projectId.');
    }

    final selected = (quotationId != null && quotationId.isNotEmpty)
        ? list.firstWhere(
            (a) => a['quotationId'] == quotationId,
            orElse: () => list.first,
          )
        : list.first;

    final agreementId =
        selected['id'] as String? ?? selected['agreementId'] as String? ?? '';
    if (agreementId.isEmpty) {
      return Agreement.fromJson(selected);
    }

    return _getAgreementDetail(agreementId);
  }

  @override
  Future<Agreement> confirmAgreementAsOwner({
    required String projectId,
    required String agreementId,
    required int expectedVersion,
  }) async {
    final detail = await _getAgreementDetail(agreementId);
    final signatoryName =
        (detail.ownerFullName != null && detail.ownerFullName!.trim().isNotEmpty)
            ? detail.ownerFullName!.trim()
            : 'Project Owner';

    await _client.post<void>(
      '/owner/agreements/$agreementId/sign',
      data: {
        'signatoryName': signatoryName,
        'acceptedTerms': true,
        'expectedVersionNo': detail.version,
        if (detail.documentSha256 != null && detail.documentSha256!.isNotEmpty)
          'expectedDocumentSha256': detail.documentSha256,
      },
      parser: (_) {},
    );

    return _getAgreementDetail(agreementId);
  }

  @override
  Future<Agreement> returnAgreementForAmendment({
    required String projectId,
    required String agreementId,
    required String reason,
    required int expectedVersion,
  }) {
    return _client.post<Agreement>(
      '/agreements/$agreementId/return-for-amendment',
      data: {'reason': reason.trim()},
      parser: (data) => Agreement.fromJson(data as Map<String, dynamic>),
    );
  }

  Future<Agreement> _getAgreementDetail(String agreementId) {
    return _client.get<Agreement>(
      '/agreements/$agreementId',
      parser: (data) => Agreement.fromJson(data as Map<String, dynamic>),
    );
  }
}
