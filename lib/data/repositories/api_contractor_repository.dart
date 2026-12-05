import '../../core/network/api_client.dart';
import '../../core/network/api_envelope.dart';
import '../models/contractor.dart';
import 'contractor_repository.dart';

/// `.NET` ASP.NET Core API v2.4 implementation of [ContractorRepository].
final class ApiContractorRepository implements ContractorRepository {
  ApiContractorRepository(this._client);

  final ApiClient _client;

  @override
  Future<List<Contractor>> searchContractors({
    String? query,
    String? category,
    String? district,
    bool savedOnly = false,
  }) async {
    if (savedOnly) {
      return _client.get<List<Contractor>>(
        '/owner/saved-contractors',
        parser: (data) {
          if (data is List) {
            return data
                .whereType<Map<String, dynamic>>()
                .map(Contractor.fromJson)
                .toList(growable: false);
          }
          return ListEnvelope<Contractor>.fromJson(
            data as Map<String, dynamic>,
            Contractor.fromJson,
          ).items;
        },
      );
    }

    return _client.get<List<Contractor>>(
      '/public/contractors',
      queryParameters: {
        if (query != null && query.trim().isNotEmpty) 'query': query.trim(),
        if (category != null && category != 'All') 'category': category,
        if (district != null && district.isNotEmpty) 'district': district,
      },
      parser: (data) {
        if (data is List) {
          return data
              .whereType<Map<String, dynamic>>()
              .map(Contractor.fromJson)
              .toList(growable: false);
        }
        return ListEnvelope<Contractor>.fromJson(
          data as Map<String, dynamic>,
          Contractor.fromJson,
        ).items;
      },
    );
  }

  @override
  Future<Contractor?> getContractorById(String contractorId) {
    return _client.get<Contractor?>(
      '/public/contractors/$contractorId',
      parser: (data) =>
          data is Map<String, dynamic> ? Contractor.fromJson(data) : null,
    );
  }

  @override
  Future<Contractor> toggleSaveContractor(String contractorId) async {
    final current = await getContractorById(contractorId);
    if (current == null) {
      throw StateError('Contractor $contractorId not found.');
    }
    if (current.isSaved) {
      await _client.delete<void>(
        '/owner/saved-contractors/$contractorId',
        parser: (_) {},
      );
      return current.copyWith(isSaved: false);
    }
    await _client.post<void>(
      '/owner/saved-contractors',
      data: {'organisationId': contractorId},
      parser: (_) {},
    );
    return current.copyWith(isSaved: true);
  }

  @override
  Future<List<ContractorMatchRecommendation>> getAiMatchRecommendations({
    String? district,
    String? category,
    String? scopeHint,
  }) {
    return _client.post<List<ContractorMatchRecommendation>>(
      '/owner/ai/match-contractors',
      data: {
        'district': ?district,
        'category': ?category,
        'scopeHint': ?scopeHint,
      },
      parser: (data) {
        final rawList = data is List
            ? data
            : (data as Map<String, dynamic>)['recommendations']
                      as List<dynamic>? ??
                  const [];
        return rawList
            .whereType<Map<String, dynamic>>()
            .map(ContractorMatchRecommendation.fromJson)
            .toList(growable: false);
      },
    );
  }
}
