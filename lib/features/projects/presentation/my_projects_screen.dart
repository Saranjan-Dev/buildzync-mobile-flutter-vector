import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_routes.dart';
import '../../../core/formatting/formatters.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/enums.dart';
import '../../../data/models/project.dart';
import '../../../shared/widgets/state_views.dart';
import '../../../shared/widgets/status_pill.dart';
import '../application/projects_provider.dart';

enum _PortfolioFilter {
  all('All'),
  draft('Draft'),
  tendering('Tendering'),
  active('Active'),
  completed('Completed');

  const _PortfolioFilter(this.label);
  final String label;
}

/// `OWN-SCR-009` — My Projects Portfolio (`/my-projects`).
class MyProjectsScreen extends ConsumerStatefulWidget {
  const MyProjectsScreen({super.key});

  @override
  ConsumerState<MyProjectsScreen> createState() => _MyProjectsScreenState();
}

class _MyProjectsScreenState extends ConsumerState<MyProjectsScreen> {
  final TextEditingController _searchController = TextEditingController();
  _PortfolioFilter _selectedFilter = _PortfolioFilter.all;
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool _matchesFilter(Project project, _PortfolioFilter filter) {
    return switch (filter) {
      _PortfolioFilter.all => true,
      _PortfolioFilter.draft =>
        project.status == ProjectStatus.draft ||
            project.status == ProjectStatus.tenderReady,
      _PortfolioFilter.tendering =>
        project.status == ProjectStatus.tendering ||
            project.status == ProjectStatus.directRequest ||
            project.status == ProjectStatus.awarded,
      _PortfolioFilter.active =>
        project.status == ProjectStatus.active ||
            project.status == ProjectStatus.onHold,
      _PortfolioFilter.completed =>
        project.status == ProjectStatus.completed ||
            project.status == ProjectStatus.handedOver,
    };
  }

  @override
  Widget build(BuildContext context) {
    final projectsAsync = ref.watch(projectsListProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('my_projects_create_fab'),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.textOnDark,
        onPressed: () => context.push(AppRoutes.projectCreateBasicPath()),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Create Project'),
      ),
      body: projectsAsync.when(
        loading: () => const LoadingStateView(message: 'Loading projects...'),
        error: (error, _) => ErrorStateView(
          message: error.toString(),
          onRetry: () => ref.read(projectsListProvider.notifier).refresh(),
        ),
        data: (projects) {
          final filtered = projects.where((project) {
            if (!_matchesFilter(project, _selectedFilter)) return false;
            if (_searchQuery.trim().isEmpty) return true;
            final q = _searchQuery.trim().toLowerCase();
            return project.title.toLowerCase().contains(q) ||
                project.district.toLowerCase().contains(q) ||
                project.category.toLowerCase().contains(q);
          }).toList();

          return RefreshIndicator(
            color: AppColors.primary,
            onRefresh: () => ref.read(projectsListProvider.notifier).refresh(),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppTokens.space16,
                AppTokens.space16,
                AppTokens.space16,
                88,
              ),
              children: [
                TextField(
                  key: const Key('my_projects_search_field'),
                  controller: _searchController,
                  onChanged: (value) => setState(() => _searchQuery = value),
                  decoration: InputDecoration(
                    hintText: 'Search by project title, district, or type...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            tooltip: 'Clear',
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                            icon: const Icon(Icons.close_rounded),
                          )
                        : null,
                  ),
                ),
                const SizedBox(height: AppTokens.space12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _PortfolioFilter.values.map((filter) {
                      final count = projects
                          .where((p) => _matchesFilter(p, filter))
                          .length;
                      final selected = _selectedFilter == filter;
                      return Padding(
                        padding: const EdgeInsets.only(right: AppTokens.space8),
                        child: FilterChip(
                          key: Key('projects_filter_${filter.name}'),
                          selected: selected,
                          selectedColor: AppColors.primaryLight,
                          checkmarkColor: AppColors.primaryDark,
                          label: Text('${filter.label} ($count)'),
                          onSelected: (_) =>
                              setState(() => _selectedFilter = filter),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: AppTokens.space12),
                if (filtered.isEmpty)
                  EmptyStateView(
                    icon: Icons.folder_open_outlined,
                    title: 'No matching projects',
                    message:
                        'Try a different filter or start a new project brief.',
                    actionLabel: 'Create Project',
                    onAction: () =>
                        context.push(AppRoutes.projectCreateBasicPath()),
                  )
                else
                  ...filtered.map(
                    (project) => _PortfolioProjectCard(project: project),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _PortfolioProjectCard extends StatelessWidget {
  const _PortfolioProjectCard({required this.project});

  final Project project;

  String _ctaLabelForStatus(ProjectStatus status) {
    return switch (status) {
      ProjectStatus.draft || ProjectStatus.tenderReady => 'Review Readiness',
      ProjectStatus.tendering || ProjectStatus.directRequest => 'Track Bids',
      ProjectStatus.awarded => 'Review Agreement',
      ProjectStatus.active || ProjectStatus.onHold => 'Open Workspace',
      ProjectStatus.completed || ProjectStatus.handedOver => 'View Summary',
    };
  }

  @override
  Widget build(BuildContext context) {
    final targetRoute = resolveProjectRoute(project);
    final budgetText = project.isConfirmed && project.approvedContract.isPositive
        ? 'Contract: ${CurrencyFormatter.formatLkr(project.approvedContract)}'
        : (project.ownerBudget.isPositive
              ? (project.isBudgetDisclosed
                    ? 'Target Budget: ${CurrencyFormatter.formatLkr(project.ownerBudget)}'
                    : 'Target Budget: Blind Tender (Undisclosed)')
              : 'Target Budget: Not set yet');

    return Card(
      key: Key('project_card_${project.id}'),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTokens.radiusCard),
        onTap: () => context.push(targetRoute),
        child: Padding(
          padding: const EdgeInsets.all(AppTokens.space16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(project.title, style: AppTypography.cardTitle),
                        const SizedBox(height: AppTokens.space4),
                        Text(
                          '${project.category} · ${project.district}'
                          '${project.sizeDescription.isNotEmpty ? ' · ${project.sizeDescription}' : ''}',
                          style: AppTypography.caption,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppTokens.space8),
                  StatusPill.forProjectStatus(project.status),
                ],
              ),
              const SizedBox(height: AppTokens.space12),
              Text(
                project.scopeSummary,
                style: AppTypography.secondaryBody,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: AppTokens.space12),
              Text(
                budgetText,
                style: AppTypography.primaryBody.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (project.awardedContractorName != null) ...[
                const SizedBox(height: AppTokens.space4),
                Text(
                  'Contractor: ${project.awardedContractorName}',
                  style: AppTypography.caption,
                ),
              ],
              if (project.status == ProjectStatus.active) ...[
                const SizedBox(height: AppTokens.space12),
                LinearProgressIndicator(
                  value: (project.acceptedProgressPercent / 100).clamp(0.0, 1.0),
                  backgroundColor: AppColors.neutralLight,
                  color: AppColors.success,
                  minHeight: 7,
                  borderRadius: BorderRadius.circular(AppTokens.radiusFull),
                ),
                const SizedBox(height: AppTokens.space4),
                Text(
                  'Reported ${project.reportedProgressPercent}% · Accepted ${project.acceptedProgressPercent}%',
                  style: AppTypography.caption,
                ),
              ],
              const SizedBox(height: AppTokens.space12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Updated ${DateFormatter.formatDate(project.lastUpdated)}',
                    style: AppTypography.micro,
                  ),
                  Wrap(
                    spacing: AppTokens.space8,
                    children: [
                      if (project.status == ProjectStatus.tendering ||
                          project.status == ProjectStatus.directRequest)
                        OutlinedButton(
                          onPressed: () => context.push(
                            AppRoutes.quotationInboxPath(project.id),
                          ),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 36),
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppTokens.space12,
                            ),
                          ),
                          child: const Text('Quotes'),
                        ),
                      ElevatedButton(
                        onPressed: () => context.push(targetRoute),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(0, 36),
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppTokens.space12,
                          ),
                        ),
                        child: Text(_ctaLabelForStatus(project.status)),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
