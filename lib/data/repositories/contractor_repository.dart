import 'package:flutter/foundation.dart';

import '../models/contractor.dart';

/// Advisory AI Matchmaker ranking entry (`OWN-AI-01`, `OWN-SCR-006`).
@immutable
final class ContractorMatchRecommendation {
  const ContractorMatchRecommendation({
    required this.contractorId,
    required this.matchScore,
    required this.rationale,
    this.highlights = const [],
  });

  final String contractorId;
  final int matchScore;
  final String rationale;
  final List<String> highlights;

  factory ContractorMatchRecommendation.fromJson(Map<String, dynamic> json) {
    final rawHighlights =
        json['highlights'] as List<dynamic>? ??
        json['matchReasons'] as List<dynamic>? ??
        const [];
    final highlights =
        rawHighlights.map((e) => e.toString()).toList(growable: false);
    final explicitRationale = json['rationale'] as String?;
    return ContractorMatchRecommendation(
      contractorId:
          json['contractorId'] as String? ?? json['orgId'] as String? ?? '',
      matchScore:
          (json['matchScore'] as num?)?.toInt() ??
          (json['relevanceScore'] as num?)?.toInt() ??
          0,
      rationale: (explicitRationale != null && explicitRationale.isNotEmpty)
          ? explicitRationale
          : highlights.join(' · '),
      highlights: highlights,
    );
  }
}

/// Contract for public & Owner contractor discovery (`OWN-SCR-006`, `007`).
abstract interface class ContractorRepository {
  Future<List<Contractor>> searchContractors({
    String? query,
    String? category,
    String? district,
    bool savedOnly = false,
  });

  Future<Contractor?> getContractorById(String contractorId);

  Future<Contractor> toggleSaveContractor(String contractorId);

  Future<List<ContractorMatchRecommendation>> getAiMatchRecommendations({
    String? district,
    String? category,
    String? scopeHint,
  });
}
