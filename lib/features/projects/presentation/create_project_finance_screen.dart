import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_routes.dart';
import '../../../core/formatting/formatters.dart';
import '../../../core/money/money.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/project.dart';
import '../../../data/repositories/project_repository.dart';
import '../../../shared/widgets/state_views.dart';
import '../application/projects_provider.dart';

/// `OWN-SCR-011` — Project Intake Step 2: Budget & Timeline (`/project/:id/create/finance`).
class CreateProjectFinanceScreen extends ConsumerStatefulWidget {
  const CreateProjectFinanceScreen({super.key, required this.projectId});

  final String projectId;

  @override
  ConsumerState<CreateProjectFinanceScreen> createState() =>
      _CreateProjectFinanceScreenState();
}

class _CreateProjectFinanceScreenState
    extends ConsumerState<CreateProjectFinanceScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _budgetController = TextEditingController();
  final TextEditingController _durationController = TextEditingController();

  bool _isBudgetDisclosed = true;
  DateTime _requestedStartDate = DateTime.now().add(const Duration(days: 30));
  bool _hydrated = false;
  bool _isSaving = false;

  @override
  void dispose() {
    _budgetController.dispose();
    _durationController.dispose();
    super.dispose();
  }

  void _hydrate(Project project) {
    if (_hydrated) return;
    _hydrated = true;
    if (project.ownerBudget.isPositive) {
      _budgetController.text = project.ownerBudget.wholeMajorUnits.toString();
    }
    _isBudgetDisclosed = project.isBudgetDisclosed;
    _requestedStartDate = project.requestedStartDate;
    _durationController.text = (project.requestedDurationMonths ?? 10)
        .toString();
  }

  int? _parsePositiveInt(String raw) {
    final cleaned = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (cleaned.isEmpty) return null;
    return int.tryParse(cleaned);
  }

  Future<void> _pickStartDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _requestedStartDate.isBefore(now)
          ? now.add(const Duration(days: 7))
          : _requestedStartDate,
      firstDate: now,
      lastDate: DateTime(now.year + 4),
    );
    if (picked != null) {
      setState(() => _requestedStartDate = picked);
    }
  }

  Future<void> _save({required bool openReadiness}) async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final budgetMajor = _parsePositiveInt(_budgetController.text)!;
    final durationMonths = _parsePositiveInt(_durationController.text)!;

    setState(() => _isSaving = true);
    try {
      await ref
          .read(projectsListProvider.notifier)
          .saveFinanceDraft(
            ProjectFinanceDraftInput(
              projectId: widget.projectId,
              ownerBudget: Money.fromMajorUnits(budgetMajor),
              isBudgetDisclosed: _isBudgetDisclosed,
              requestedStartDate: _requestedStartDate,
              requestedDurationMonths: durationMonths,
            ),
          );

      if (!mounted) return;
      if (openReadiness) {
        context.push(AppRoutes.projectDraftReadinessPath(widget.projectId));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Budget & timeline saved to draft.')),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final projectAsync = ref.watch(projectDetailProvider(widget.projectId));

    return Scaffold(
      appBar: AppBar(title: const Text('Project Intake · Step 2 of 2')),
      body: projectAsync.when(
        loading: () => const LoadingStateView(message: 'Loading project...'),
        error: (error, _) => ErrorStateView(message: error.toString()),
        data: (project) {
          if (project == null) {
            return const EmptyStateView(
              icon: Icons.error_outline,
              title: 'Draft not found',
              message: 'Please create the basic project scope first.',
            );
          }
          _hydrate(project);

          final durationVal = _parsePositiveInt(_durationController.text) ?? 0;
          final estimatedCompletion = durationVal > 0
              ? DateTime(
                  _requestedStartDate.year,
                  _requestedStartDate.month + durationVal,
                  _requestedStartDate.day,
                )
              : null;

          final budgetVal = _parsePositiveInt(_budgetController.text) ?? 0;
          final advisoryLow = budgetVal > 0
              ? Money.fromMajorUnits((budgetVal * 0.92).round())
              : Money.fromMajorUnits(18000000);
          final advisoryHigh = budgetVal > 0
              ? Money.fromMajorUnits((budgetVal * 1.15).round())
              : Money.fromMajorUnits(26000000);

          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(AppTokens.space16),
              children: [
                Container(
                  padding: const EdgeInsets.all(AppTokens.space16),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(AppTokens.radiusCard),
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(project.title, style: AppTypography.cardTitle),
                      const SizedBox(height: AppTokens.space4),
                      Text(
                        '${project.category} · ${project.district}',
                        style: AppTypography.caption,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppTokens.space16),
                TextFormField(
                  key: const Key('create_finance_budget_field'),
                  controller: _budgetController,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    labelText: 'Target Budget (LKR) *',
                    hintText: 'e.g., 24000000',
                    prefixText: 'LKR ',
                    helperText: 'Enter whole LKR amount (> 0).',
                  ),
                  validator: (value) {
                    final parsed = _parsePositiveInt(value ?? '');
                    if (parsed == null || parsed <= 0) {
                      return 'Target budget must be greater than LKR 0.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppTokens.space12),
                Card(
                  child: SwitchListTile(
                    key: const Key('create_finance_disclosure_switch'),
                    value: _isBudgetDisclosed,
                    activeThumbColor: AppColors.primary,
                    title: const Text(
                      'Disclose Target Budget to Bidders',
                      style: AppTypography.primaryBody,
                    ),
                    subtitle: Text(
                      _isBudgetDisclosed
                          ? 'Invited contractors see your target LKR figure.'
                          : 'Blind Tender: target budget stays hidden so firms quote independently.',
                      style: AppTypography.caption,
                    ),
                    onChanged: (value) =>
                        setState(() => _isBudgetDisclosed = value),
                  ),
                ),
                const SizedBox(height: AppTokens.space16),
                Card(
                  child: ListTile(
                    key: const Key('create_finance_start_date_tile'),
                    leading: const Icon(
                      Icons.calendar_today_outlined,
                      color: AppColors.primary,
                    ),
                    title: const Text(
                      'Requested Start Date',
                      style: AppTypography.formLabel,
                    ),
                    subtitle: Text(
                      DateFormatter.formatDate(_requestedStartDate),
                      style: AppTypography.primaryBody.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    trailing: const Text('Change'),
                    onTap: _pickStartDate,
                  ),
                ),
                const SizedBox(height: AppTokens.space16),
                TextFormField(
                  key: const Key('create_finance_duration_field'),
                  controller: _durationController,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    labelText: 'Requested Duration (Months) *',
                    hintText: 'e.g., 12',
                    suffixText: 'months',
                  ),
                  validator: (value) {
                    final parsed = _parsePositiveInt(value ?? '');
                    if (parsed == null || parsed <= 0) {
                      return 'Duration must be at least 1 month.';
                    }
                    return null;
                  },
                ),
                if (estimatedCompletion != null) ...[
                  const SizedBox(height: AppTokens.space8),
                  Text(
                    'Estimated Target Completion: ${DateFormatter.formatDate(estimatedCompletion)}',
                    style: AppTypography.caption,
                  ),
                ],
                const SizedBox(height: AppTokens.space16),
                Card(
                  color: AppColors.infoLight,
                  child: Padding(
                    padding: const EdgeInsets.all(AppTokens.space16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.insights_rounded,
                              size: 18,
                              color: AppColors.info,
                            ),
                            const SizedBox(width: AppTokens.space8),
                            Text(
                              'AI Budget Sanity Check (Advisory)',
                              style: AppTypography.cardTitle.copyWith(
                                color: AppColors.navy,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppTokens.space8),
                        Text(
                          'Indicative market band for ${project.category} builds in ${project.district}: '
                          '${CurrencyFormatter.formatLkr(advisoryLow)} – ${CurrencyFormatter.formatLkr(advisoryHigh)}.',
                          style: AppTypography.secondaryBody,
                        ),
                        const SizedBox(height: AppTokens.space4),
                        const Text(
                          'Advisory guidance only — you retain full control of your target budget.',
                          style: AppTypography.micro,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppTokens.space24),
                ElevatedButton(
                  key: const Key('create_finance_readiness_button'),
                  onPressed: _isSaving
                      ? null
                      : () => _save(openReadiness: true),
                  child: Text(
                    _isSaving ? 'Saving...' : 'Review Draft Readiness',
                  ),
                ),
                const SizedBox(height: AppTokens.space12),
                OutlinedButton(
                  key: const Key('create_finance_save_draft_button'),
                  onPressed: _isSaving
                      ? null
                      : () => _save(openReadiness: false),
                  child: const Text('Save Draft'),
                ),
                const SizedBox(height: AppTokens.space24),
              ],
            ),
          );
        },
      ),
    );
  }
}
