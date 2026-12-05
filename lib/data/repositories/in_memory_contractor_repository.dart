import '../models/contractor.dart';
import 'contractor_repository.dart';
import 'in_memory_owner_store.dart';

/// Swappable in-memory [ContractorRepository] implementation backed by [InMemoryOwnerStore].
final class InMemoryContractorRepository implements ContractorRepository {
  InMemoryContractorRepository(this._store);

  final InMemoryOwnerStore _store;

  @override
  Future<List<Contractor>> searchContractors({
    String? query,
    String? category,
    String? district,
    bool savedOnly = false,
  }) async {
    await _store.delay();
    final normalizedQuery = query?.trim().toLowerCase() ?? '';
    final normalizedCategory = category?.trim().toLowerCase() ?? '';
    final normalizedDistrict = district?.trim().toLowerCase() ?? '';

    final filtered = _store.contractors.where((contractor) {
      if (savedOnly && !contractor.isSaved) return false;

      if (normalizedCategory.isNotEmpty && normalizedCategory != 'all') {
        final hasService = contractor.services.any(
          (service) => service.toLowerCase() == normalizedCategory,
        );
        if (!hasService) return false;
      }

      if (normalizedDistrict.isNotEmpty &&
          contractor.location.toLowerCase() != normalizedDistrict) {
        return false;
      }

      if (normalizedQuery.isNotEmpty) {
        final matchesName = contractor.name.toLowerCase().contains(
          normalizedQuery,
        );
        final matchesLocation = contractor.location.toLowerCase().contains(
          normalizedQuery,
        );
        final matchesCida = contractor.cidaGrade.toLowerCase().contains(
          normalizedQuery,
        );
        final matchesService = contractor.services.any(
          (service) => service.toLowerCase().contains(normalizedQuery),
        );
        if (!matchesName &&
            !matchesLocation &&
            !matchesCida &&
            !matchesService) {
          return false;
        }
      }
      return true;
    }).toList();

    return List<Contractor>.unmodifiable(filtered);
  }

  @override
  Future<Contractor?> getContractorById(String contractorId) async {
    await _store.delay();
    for (final contractor in _store.contractors) {
      if (contractor.id == contractorId) return contractor;
    }
    return null;
  }

  @override
  Future<Contractor> toggleSaveContractor(String contractorId) async {
    await _store.delay();
    final index = _store.contractors.indexWhere((c) => c.id == contractorId);
    if (index == -1) {
      throw StateError('Contractor $contractorId not found.');
    }
    final updated = _store.contractors[index].copyWith(
      isSaved: !_store.contractors[index].isSaved,
    );
    _store.contractors[index] = updated;
    return updated;
  }

  @override
  Future<List<ContractorMatchRecommendation>> getAiMatchRecommendations({
    String? district,
    String? category,
    String? scopeHint,
  }) async {
    await _store.delay();
    final targetDistrict = district?.trim().toLowerCase() ?? '';
    final targetCategory = category?.trim().toLowerCase() ?? '';

    final recommendations = <ContractorMatchRecommendation>[];
    for (final contractor in _store.contractors) {
      var score = 76;
      final highlights = <String>[];

      if (targetDistrict.isNotEmpty &&
          contractor.location.toLowerCase() == targetDistrict) {
        score += 10;
        highlights.add('Local presence in ${contractor.location}');
      }
      if (targetCategory.isNotEmpty &&
          contractor.services.any(
            (s) => s.toLowerCase() == targetCategory,
          )) {
        score += 8;
        highlights.add('Specializes in $category');
      }
      if (contractor.rating >= 4.8) {
        score += 4;
        highlights.add('Top rated (${contractor.rating.toStringAsFixed(1)}★)');
      }
      if (highlights.isEmpty) {
        highlights.add(
          '${contractor.cidaGrade} · ${contractor.onTimeRate} on-time delivery',
        );
      }

      recommendations.add(
        ContractorMatchRecommendation(
          contractorId: contractor.id,
          matchScore: score.clamp(60, 98),
          rationale:
              'Advisory match based on ${contractor.cidaGrade} verification, ${contractor.onTimeRate} schedule adherence, and ${contractor.location} coverage.',
          highlights: highlights,
        ),
      );
    }

    recommendations.sort((a, b) => b.matchScore.compareTo(a.matchScore));
    return List<ContractorMatchRecommendation>.unmodifiable(recommendations);
  }
}
