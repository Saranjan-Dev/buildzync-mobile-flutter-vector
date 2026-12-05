import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/contractor.dart';
import '../../../data/repositories/contractor_repository.dart';
import '../../../data/repositories/repository_providers.dart';

@immutable
final class ContractorFilterState {
  const ContractorFilterState({
    this.query = '',
    this.selectedCategory = 'All',
    this.savedOnly = false,
    this.aiMatchmakerEnabled = false,
  });

  final String query;
  final String selectedCategory;
  final bool savedOnly;
  final bool aiMatchmakerEnabled;

  ContractorFilterState copyWith({
    String? query,
    String? selectedCategory,
    bool? savedOnly,
    bool? aiMatchmakerEnabled,
  }) {
    return ContractorFilterState(
      query: query ?? this.query,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      savedOnly: savedOnly ?? this.savedOnly,
      aiMatchmakerEnabled: aiMatchmakerEnabled ?? this.aiMatchmakerEnabled,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ContractorFilterState &&
          runtimeType == other.runtimeType &&
          query == other.query &&
          selectedCategory == other.selectedCategory &&
          savedOnly == other.savedOnly &&
          aiMatchmakerEnabled == other.aiMatchmakerEnabled;

  @override
  int get hashCode =>
      Object.hash(query, selectedCategory, savedOnly, aiMatchmakerEnabled);
}

final class ContractorFilterNotifier extends Notifier<ContractorFilterState> {
  @override
  ContractorFilterState build() => const ContractorFilterState();

  void setQuery(String query) {
    state = state.copyWith(query: query);
  }

  void setCategory(String category) {
    state = state.copyWith(selectedCategory: category, savedOnly: false);
  }

  void setSavedOnly(bool savedOnly) {
    state = state.copyWith(savedOnly: savedOnly);
  }

  void toggleAiMatchmaker() {
    state = state.copyWith(aiMatchmakerEnabled: !state.aiMatchmakerEnabled);
  }
}

final contractorFilterProvider =
    NotifierProvider<ContractorFilterNotifier, ContractorFilterState>(
      ContractorFilterNotifier.new,
    );

final class ContractorsListNotifier extends AsyncNotifier<List<Contractor>> {
  @override
  Future<List<Contractor>> build() {
    final filter = ref.watch(contractorFilterProvider);
    return ref
        .watch(contractorRepositoryProvider)
        .searchContractors(
          query: filter.query,
          category: filter.selectedCategory,
          savedOnly: filter.savedOnly,
        );
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    final filter = ref.read(contractorFilterProvider);
    state = await AsyncValue.guard(
      () => ref
          .read(contractorRepositoryProvider)
          .searchContractors(
            query: filter.query,
            category: filter.selectedCategory,
            savedOnly: filter.savedOnly,
          ),
    );
  }

  Future<void> toggleSave(String contractorId) async {
    await ref
        .read(contractorRepositoryProvider)
        .toggleSaveContractor(contractorId);
    ref.invalidateSelf();
    ref.invalidate(contractorDetailProvider(contractorId));
  }
}

final contractorsListProvider =
    AsyncNotifierProvider<ContractorsListNotifier, List<Contractor>>(
      ContractorsListNotifier.new,
    );

final contractorDetailProvider = FutureProvider.family<Contractor?, String>((
  ref,
  contractorId,
) {
  return ref
      .watch(contractorRepositoryProvider)
      .getContractorById(contractorId);
});

final aiMatchRecommendationsProvider =
    FutureProvider<Map<String, ContractorMatchRecommendation>>((ref) async {
      final filter = ref.watch(contractorFilterProvider);
      if (!filter.aiMatchmakerEnabled) {
        return const {};
      }
      final recs = await ref
          .watch(contractorRepositoryProvider)
          .getAiMatchRecommendations(
            category: filter.selectedCategory == 'All'
                ? null
                : filter.selectedCategory,
            scopeHint: filter.query,
          );
      return {for (final rec in recs) rec.contractorId: rec};
    });
