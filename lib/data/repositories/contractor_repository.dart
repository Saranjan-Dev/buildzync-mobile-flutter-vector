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
    final rawHighlights = json['highlights'] as List<dynamic>? ?? const [];
    return ContractorMatchRecommendation(
      contractorId: json['contractorId'] as String? ?? '',
      matchScore: (json['matchScore'] as num?)?.toInt() ?? 0,
      rationale: json['rationale'] as String? ?? '',
      highlights: rawHighlights.map((e) => e.toString()).toList(growable: false),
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
