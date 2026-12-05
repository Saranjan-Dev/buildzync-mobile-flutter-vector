import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_routes.dart';
import '../../../core/state/session_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/contractor.dart';
import '../../../data/repositories/contractor_repository.dart';
import '../../../shared/widgets/state_views.dart';
import '../application/contractors_provider.dart';

const List<String> _directoryCategories = [
  'All',
  'Residential',
  'Eco Villas',
  'Renovations',
  'Commercial',
];

/// `OWN-SCR-006` — Contractor Directory (`/explore`).
class ContractorDirectoryScreen extends ConsumerStatefulWidget {
  const ContractorDirectoryScreen({super.key});

  @override
  ConsumerState<ContractorDirectoryScreen> createState() =>
      _ContractorDirectoryScreenState();
}

class _ContractorDirectoryScreenState
    extends ConsumerState<ContractorDirectoryScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _handleBookmarkTap(Contractor contractor) {
    final session = ref.read(sessionProvider);
    if (!session.isAuthenticated) {
      ref.read(sessionProvider.notifier).setIntendedRoute(AppRoutes.explore);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Sign in to bookmark contractors to your shortlist.'),
          action: SnackBarAction(
            label: 'Sign In',
            onPressed: () => context.push(AppRoutes.authPath(mode: 'login')),
          ),
        ),
      );
      return;
    }
    ref.read(contractorsListProvider.notifier).toggleSave(contractor.id);
  }

  @override
  Widget build(BuildContext context) {
    final filter = ref.watch(contractorFilterProvider);
    final contractorsAsync = ref.watch(contractorsListProvider);
    final recommendationsAsync = ref.watch(aiMatchRecommendationsProvider);
    final recommendations =
        recommendationsAsync.valueOrNull ??
        const <String, ContractorMatchRecommendation>{};

    return contractorsAsync.when(
      loading: () =>
          const LoadingStateView(message: 'Loading verified contractors...'),
      error: (error, _) => ErrorStateView(
        message: error.toString(),
        onRetry: () => ref.read(contractorsListProvider.notifier).refresh(),
      ),
      data: (contractors) {
        return RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () => ref.read(contractorsListProvider.notifier).refresh(),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppTokens.space16,
              AppTokens.space16,
              AppTokens.space16,
              AppTokens.space32,
            ),
            children: [
              TextField(
                key: const Key('directory_search_field'),
                controller: _searchController,
                onChanged: (value) =>
                    ref.read(contractorFilterProvider.notifier).setQuery(value),
                decoration: InputDecoration(
                  hintText: 'Search verified builders, district, or CIDA...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: filter.query.isNotEmpty
                      ? IconButton(
                          tooltip: 'Clear search',
                          onPressed: () {
                            _searchController.clear();
                            ref
                                .read(contractorFilterProvider.notifier)
                                .setQuery('');
                          },
                          icon: const Icon(Icons.close_rounded),
                        )
                      : null,
                ),
              ),
              const SizedBox(height: AppTokens.space12),
              _AiMatchmakerBanner(
                enabled: filter.aiMatchmakerEnabled,
                onToggle: () => ref
                    .read(contractorFilterProvider.notifier)
                    .toggleAiMatchmaker(),
              ),
              const SizedBox(height: AppTokens.space12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: AppTokens.space8),
                      child: FilterChip(
                        key: const Key('directory_saved_filter_chip'),
                        selected: filter.savedOnly,
                        selectedColor: AppColors.primaryLight,
                        checkmarkColor: AppColors.primaryDark,
                        avatar: Icon(
                          filter.savedOnly
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_outline_rounded,
                          size: 16,
                          color: filter.savedOnly
                              ? AppColors.primaryDark
                              : AppColors.textSecondary,
                        ),
                        label: const Text('Saved Only'),
                        onSelected: (selected) => ref
                            .read(contractorFilterProvider.notifier)
                            .setSavedOnly(selected),
                      ),
                    ),
                    ..._directoryCategories.map((category) {
                      final isSelected =
                          !filter.savedOnly &&
                          filter.selectedCategory == category;
                      return Padding(
                        padding: const EdgeInsets.only(right: AppTokens.space8),
                        child: FilterChip(
                          key: Key('directory_category_$category'),
                          selected: isSelected,
                          selectedColor: AppColors.primaryLight,
                          checkmarkColor: AppColors.primaryDark,
                          label: Text(category),
                          onSelected: (_) => ref
                              .read(contractorFilterProvider.notifier)
                              .setCategory(category),
                        ),
                      );
                    }),
                  ],
                ),
              ),
              const SizedBox(height: AppTokens.space12),
              if (contractors.isEmpty)
                EmptyStateView(
                  icon: Icons.engineering_outlined,
                  title: 'No matching contractors',
                  message:
                      'Try clearing your search or switching category filters.',
                  actionLabel: 'Reset Filters',
                  onAction: () {
                    _searchController.clear();
                    ref.read(contractorFilterProvider.notifier).setQuery('');
                    ref
                        .read(contractorFilterProvider.notifier)
                        .setCategory('All');
                  },
                )
              else
                ...contractors.map(
                  (contractor) => _ContractorCard(
                    contractor: contractor,
                    recommendation: filter.aiMatchmakerEnabled
                        ? recommendations[contractor.id]
                        : null,
                    onBookmarkTap: () => _handleBookmarkTap(contractor),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _AiMatchmakerBanner extends StatelessWidget {
  const _AiMatchmakerBanner({
    required this.enabled,
    required this.onToggle,
  });

  final bool enabled;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppTokens.space12),
      decoration: BoxDecoration(
        color: enabled ? AppColors.primaryLight : AppColors.infoLight,
        borderRadius: BorderRadius.circular(AppTokens.radiusCard),
        border: Border.all(
          color: enabled
              ? AppColors.primary.withValues(alpha: 0.35)
              : AppColors.info.withValues(alpha: 0.25),
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: enabled ? AppColors.primary : AppColors.info,
            child: const Icon(
              Icons.auto_awesome_rounded,
              size: 18,
              color: AppColors.textOnDark,
            ),
          ),
          const SizedBox(width: AppTokens.space12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'AI Contractor Matchmaker',
                  style: AppTypography.primaryBody,
                ),
                SizedBox(height: 2),
                Text(
                  'Advisory relevance ranking across verified public firms',
                  style: AppTypography.caption,
                ),
              ],
            ),
          ),
          Switch(
            key: const Key('directory_ai_matchmaker_switch'),
            value: enabled,
            activeThumbColor: AppColors.primary,
            onChanged: (_) => onToggle(),
          ),
        ],
      ),
    );
  }
}

class _ContractorCard extends StatelessWidget {
  const _ContractorCard({
    required this.contractor,
    required this.onBookmarkTap,
    this.recommendation,
  });

  final Contractor contractor;
  final VoidCallback onBookmarkTap;
  final ContractorMatchRecommendation? recommendation;

  @override
  Widget build(BuildContext context) {
    return Card(
      key: Key('contractor_card_${contractor.id}'),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTokens.radiusCard),
        onTap: () => context.push(AppRoutes.contractorProfilePath(contractor.id)),
        child: Padding(
          padding: const EdgeInsets.all(AppTokens.space16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: AppColors.navy,
                    child: Text(
                      contractor.cidaGrade.isNotEmpty
                          ? contractor.cidaGrade
                          : 'BZ',
                      style: AppTypography.badge.copyWith(
                        color: AppColors.textOnDark,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppTokens.space12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(contractor.name, style: AppTypography.cardTitle),
                        const SizedBox(height: AppTokens.space4),
                        Row(
                          children: [
                            const Icon(
                              Icons.location_on_outlined,
                              size: 14,
                              color: AppColors.textMuted,
                            ),
                            const SizedBox(width: AppTokens.space4),
                            Flexible(
                              child: Text(
                                '${contractor.location} · ${contractor.experienceYears}',
                                style: AppTypography.caption,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    key: Key('bookmark_contractor_${contractor.id}'),
                    tooltip: contractor.isSaved
                        ? 'Remove bookmark'
                        : 'Save contractor',
                    onPressed: onBookmarkTap,
                    icon: Icon(
                      contractor.isSaved
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_outline_rounded,
                      color: contractor.isSaved
                          ? AppColors.primary
                          : AppColors.textMuted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppTokens.space8),
              Wrap(
                spacing: AppTokens.space8,
                runSpacing: AppTokens.space4,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppTokens.space8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.successLight,
                      borderRadius: BorderRadius.circular(AppTokens.radiusFull),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.verified_rounded,
                          size: 13,
                          color: AppColors.success,
                        ),
                        const SizedBox(width: AppTokens.space4),
                        Text(
                          contractor.verificationBadge,
                          style: AppTypography.micro.copyWith(
                            color: AppColors.successBadgeText,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppTokens.space8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.warningLight,
                      borderRadius: BorderRadius.circular(AppTokens.radiusFull),
                    ),
                    child: Text(
                      '★ ${contractor.rating.toStringAsFixed(1)} (${contractor.reviewCount})',
                      style: AppTypography.micro.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              if (recommendation != null) ...[
                const SizedBox(height: AppTokens.space12),
                Container(
                  padding: const EdgeInsets.all(AppTokens.space12),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(AppTokens.radiusInput),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'AI Match Score: ${recommendation!.matchScore}%',
                        style: AppTypography.badge.copyWith(
                          color: AppColors.primaryDark,
                        ),
                      ),
                      const SizedBox(height: AppTokens.space4),
                      Text(
                        recommendation!.rationale,
                        style: AppTypography.caption,
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: AppTokens.space12),
              Text(
                contractor.bio,
                style: AppTypography.secondaryBody,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: AppTokens.space12),
              Wrap(
                spacing: AppTokens.space8,
                runSpacing: AppTokens.space4,
                children: contractor.services
                    .map(
                      (service) => Chip(
                        label: Text(service, style: AppTypography.micro),
                        visualDensity: VisualDensity.compact,
                        backgroundColor: AppColors.background,
                      ),
                    )
                    .toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
