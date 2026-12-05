import '../../core/network/api_client.dart';
import '../../core/network/api_envelope.dart';
import '../models/contractor.dart';
import 'contractor_repository.dart';

/// Live `.NET` ASP.NET Core Web API implementation of [ContractorRepository].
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
    final savedList = await _fetchSavedIdsSafe();

    if (savedOnly) {
      return _client.get<List<Contractor>>(
        '/owner/saved-contractors',
        parser: (data) => _parseContractorList(data, savedIds: savedList),
      );
    }

    return _client.get<List<Contractor>>(
      '/public/contractors',
      queryParameters: {
        if (query != null && query.trim().isNotEmpty) 'search': query.trim(),
        if (category != null && category != 'All') 'category': category,
        if (district != null && district.isNotEmpty) 'district': district,
      },
      parser: (data) => _parseContractorList(data, savedIds: savedList),
    );
  }

  @override
  Future<Contractor?> getContractorById(String contractorId) async {
    final savedList = await _fetchSavedIdsSafe();
    final contractor = await _client.get<Contractor?>(
      '/public/contractors/$contractorId',
      parser: (data) =>
          data is Map<String, dynamic> ? Contractor.fromJson(data) : null,
    );
    if (contractor == null) return null;
    if (savedList.contains(contractor.id)) {
      return contractor.copyWith(isSaved: true);
    }
    return contractor;
  }

  @override
  Future<Contractor> toggleSaveContractor(String contractorId) async {
    final savedList = await _fetchSavedIdsSafe();
    final isCurrentlySaved = savedList.contains(contractorId);

    if (isCurrentlySaved) {
      await _client.delete<void>(
        '/owner/saved-contractors/$contractorId',
        parser: (_) {},
      );
    } else {
      await _client.post<void>(
        '/owner/saved-contractors',
        data: {'organisationId': contractorId},
        parser: (_) {},
      );
    }

    final refreshed = await _client.get<Contractor?>(
      '/public/contractors/$contractorId',
      parser: (data) =>
          data is Map<String, dynamic> ? Contractor.fromJson(data) : null,
    );
    if (refreshed == null) {
      throw StateError('Contractor $contractorId not found.');
    }
    return refreshed.copyWith(isSaved: !isCurrentlySaved);
  }

  @override
  Future<List<ContractorMatchRecommendation>> getAiMatchRecommendations({
    String? district,
    String? category,
    String? scopeHint,
  }) {
    final effectiveDistrict = (district != null && district.trim().isNotEmpty)
        ? district.trim()
        : 'Colombo';
    final mappedProjectType = _mapProjectType(category);
    return _client.post<List<ContractorMatchRecommendation>>(
      '/owner/ai/match-contractors',
      data: {
        'district': effectiveDistrict,
        'projectType': ?mappedProjectType,
        if (scopeHint != null && scopeHint.trim().isNotEmpty)
          'scopeKeywords': scopeHint.trim(),
        'maxResults': 5,
      },
      parser: (data) {
        final rawList = data is List
            ? data
            : (data is Map<String, dynamic>
                  ? (data['matches'] as List<dynamic>? ??
                        data['recommendations'] as List<dynamic>? ??
                        const [])
                  : const []);
        return rawList
            .whereType<Map<String, dynamic>>()
            .map(ContractorMatchRecommendation.fromJson)
            .toList(growable: false);
      },
    );
  }

  Future<Set<String>> _fetchSavedIdsSafe() async {
    try {
      return await _client.get<Set<String>>(
        '/owner/saved-contractors',
        parser: (data) {
          final rawList = data is List
              ? data
              : (data is Map<String, dynamic>
                    ? data['items'] as List<dynamic>? ?? const []
                    : const []);
          return rawList
              .whereType<Map<String, dynamic>>()
              .map(
                (e) =>
                    e['organisationId'] as String? ??
                    e['id'] as String? ??
                    '',
              )
              .where((id) => id.isNotEmpty)
              .toSet();
        },
      );
    } catch (_) {
      return const <String>{};
    }
  }

  List<Contractor> _parseContractorList(
    dynamic data, {
    required Set<String> savedIds,
  }) {
    final items = data is List
        ? data
              .whereType<Map<String, dynamic>>()
              .map(Contractor.fromJson)
              .toList(growable: false)
        : (data is Map<String, dynamic>
              ? ListEnvelope<Contractor>.fromJson(
                  data,
                  Contractor.fromJson,
                ).items
              : const <Contractor>[]);

    if (savedIds.isEmpty) return items;
    return items
        .map(
          (c) => savedIds.contains(c.id) ? c.copyWith(isSaved: true) : c,
        )
        .toList(growable: false);
  }

  String? _mapProjectType(String? category) {
    if (category == null || category.trim().isEmpty || category == 'All') {
      return null;
    }
    return switch (category.trim()) {
      'Eco Villa' || 'Villa' => 'Villa',
      'Commercial' => 'Commercial',
      'Industrial' => 'Industrial',
      'Renovation' => 'Renovation',
      'Residential' => 'Residential',
      _ => null,
    };
  }
}
