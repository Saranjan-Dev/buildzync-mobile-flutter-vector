import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_routes.dart';
import '../../../core/formatting/formatters.dart';
import '../../../core/money/money.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/enums.dart';
import '../../../data/models/project.dart';
import '../../../data/repositories/project_repository.dart';
import '../../../shared/ai/pre_award_ai_widgets.dart';
import '../../../shared/widgets/state_views.dart';
import '../../projects/application/projects_provider.dart';
import '../../tenders/application/tenders_provider.dart';
import '../application/contractors_provider.dart';

const List<String> _directCategories = [
  'Residential',
  'Renovation',
  'Eco Villa',
  'Commercial',
];

const List<String> _directDistricts = [
  'Colombo',
  'Gampaha',
  'Kalutara',
  'Kandy',
  'Galle',
  'Matara',
  'Kurunegala',
  'Negombo',
];

/// `OWN-SCR-008` — Direct Contractor Quote Request & Draft Resume
/// (`/contractor/:id/direct-intake`).
class DirectContractorIntakeScreen extends ConsumerStatefulWidget {
  const DirectContractorIntakeScreen({
    super.key,
    required this.contractorId,
  });

  final String contractorId;

  @override
  ConsumerState<DirectContractorIntakeScreen> createState() =>
      _DirectContractorIntakeScreenState();
}

class _DirectContractorIntakeScreenState
    extends ConsumerState<DirectContractorIntakeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _addressController = TextEditingController();
  final _sizeController = TextEditingController();
  final _scopeController = TextEditingController();
  final _budgetController = TextEditingController(text: '24000000');
  final _durationController = TextEditingController(text: '12');

  bool _useSavedDraft = true;
  String? _selectedDraftId;
  bool _expandDraftEditor = false;
  String _selectedCategory = _directCategories.first;
  String _selectedDistrict = _directDistricts.first;
  bool _isBudgetDisclosed = true;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _titleController.dispose();
    _addressController.dispose();
    _sizeController.dispose();
    _scopeController.dispose();
    _budgetController.dispose();
    _durationController.dispose();
    super.dispose();
  }

  int _parsePositiveInt(String raw) {
    final cleaned = raw.replaceAll(RegExp(r'[^0-9]'), '');
    return int.tryParse(cleaned) ?? 0;
  }

  void _hydrateFromDraft(Project draft) {
    _titleController.text = draft.title;
    _addressController.text = draft.privateSiteAddress;
    _sizeController.text = draft.sizeDescription;
    _scopeController.text = draft.scopeSummary;
    if (_directCategories.contains(draft.category)) {
      _selectedCategory = draft.category;
    }
    if (_directDistricts.contains(draft.district)) {
      _selectedDistrict = draft.district;
    }
    if (draft.ownerBudget.isPositive) {
      _budgetController.text = draft.ownerBudget.wholeMajorUnits.toString();
    }
    _durationController.text = (draft.requestedDurationMonths ?? 12).toString();
    _isBudgetDisclosed = draft.isBudgetDisclosed;
  }

  Future<void> _submitSavedDraft(Project draft) async {
    setState(() => _isSubmitting = true);
    try {
      var targetProject = draft;
      if (_expandDraftEditor) {
        if (!(_formKey.currentState?.validate() ?? false)) {
          setState(() => _isSubmitting = false);
          return;
        }
        final budgetVal = _parsePositiveInt(_budgetController.text);
        final durationVal = _parsePositiveInt(_durationController.text);
        if (budgetVal <= 0 || durationVal <= 0) {
          throw ArgumentError('Target budget and duration must be positive.');
        }
        targetProject = await ref
            .read(projectsListProvider.notifier)
            .saveBasicDraft(
              ProjectBasicDraftInput(
                projectId: draft.id,
                title: _titleController.text.trim(),
                category: _selectedCategory,
                district: _selectedDistrict,
                privateSiteAddress: _addressController.text.trim(),
                sizeDescription: _sizeController.text.trim(),
                scopeSummary: _scopeController.text.trim(),
                attachments: draft.attachments,
              ),
            );
        targetProject = await ref
            .read(projectsListProvider.notifier)
            .saveFinanceDraft(
              ProjectFinanceDraftInput(
                projectId: draft.id,
                ownerBudget: Money.fromMajorUnits(budgetVal),
                isBudgetDisclosed: _isBudgetDisclosed,
                requestedStartDate: draft.requestedStartDate,
                requestedDurationMonths: durationVal,
              ),
            );
      }

      if (targetProject.status == ProjectStatus.draft) {
        await ref
            .read(projectsListProvider.notifier)
            .markTenderReady(targetProject.id);
      }

      final sharedIds = targetProject.attachments
          .where((a) => a.isSharedWithContractors)
          .map((a) => a.id)
          .toSet();

      await ref
          .read(tenderActionsProvider.notifier)
          .dispatchDirectRequest(
            projectId: targetProject.id,
            contractorId: widget.contractorId,
            sharedAttachmentIds: sharedIds,
          );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Direct private quotation request sent.'),
        ),
      );
      context.go(AppRoutes.tenderTrackingPath(targetProject.id));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _submitNewDirectBrief() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final budgetVal = _parsePositiveInt(_budgetController.text);
    final durationVal = _parsePositiveInt(_durationController.text);
    if (budgetVal <= 0 || durationVal <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter valid positive LKR budget and duration.'),
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final created = await ref
          .read(projectsListProvider.notifier)
          .saveBasicDraft(
            ProjectBasicDraftInput(
              title: _titleController.text.trim(),
              category: _selectedCategory,
              district: _selectedDistrict,
              privateSiteAddress: _addressController.text.trim(),
              sizeDescription: _sizeController.text.trim(),
              scopeSummary: _scopeController.text.trim(),
            ),
          );
      await ref
          .read(projectsListProvider.notifier)
          .saveFinanceDraft(
            ProjectFinanceDraftInput(
              projectId: created.id,
              ownerBudget: Money.fromMajorUnits(budgetVal),
              isBudgetDisclosed: _isBudgetDisclosed,
              requestedStartDate: DateTime.now().add(const Duration(days: 30)),
              requestedDurationMonths: durationVal,
            ),
          );
      await ref
          .read(projectsListProvider.notifier)
          .markTenderReady(created.id);
      await ref
          .read(tenderActionsProvider.notifier)
          .dispatchDirectRequest(
            projectId: created.id,
            contractorId: widget.contractorId,
            sharedAttachmentIds: const {},
          );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Direct quotation request dispatched to contractor.'),
        ),
      );
      context.go(AppRoutes.tenderTrackingPath(created.id));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final contractorAsync = ref.watch(
      contractorDetailProvider(widget.contractorId),
    );
    final projectsAsync = ref.watch(projectsListProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Direct Quote Request')),
      body: contractorAsync.when(
        loading: () =>
            const LoadingStateView(message: 'Loading contractor details...'),
        error: (err, _) => ErrorStateView(message: err.toString()),
        data: (firm) {
          if (firm == null) {
            return const EmptyStateView(
              icon: Icons.business_outlined,
              title: 'Contractor not found',
              message: 'The selected firm could not be loaded.',
            );
          }

          final drafts = (projectsAsync.valueOrNull ?? const <Project>[])
              .where(
                (p) =>
                    p.status == ProjectStatus.draft ||
                    p.status == ProjectStatus.tenderReady,
              )
              .toList();

          if (drafts.isEmpty && _useSavedDraft) {
            _useSavedDraft = false;
          } else if (drafts.isNotEmpty && _selectedDraftId == null) {
            _selectedDraftId = drafts.first.id;
            _hydrateFromDraft(drafts.first);
          }

          final selectedDraft = drafts
              .where((d) => d.id == _selectedDraftId)
              .firstOrNull;
          final budgetMoney = Money.fromMajorUnits(
            _parsePositiveInt(_budgetController.text),
          );

          return ListView(
            padding: const EdgeInsets.all(AppTokens.space16),
            children: [
              Card(
                color: AppColors.primaryLight,
                child: Padding(
                  padding: const EdgeInsets.all(AppTokens.space16),
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: AppColors.surface,
                        child: Text(
                          firm.name.isNotEmpty ? firm.name[0] : 'C',
                          style: AppTypography.cardTitle.copyWith(
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppTokens.space12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(firm.name, style: AppTypography.cardTitle),
                            const SizedBox(height: 2),
                            Text(
                              '${firm.location} · ${firm.verificationBadge}',
                              style: AppTypography.caption,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppTokens.space12),
              if (drafts.isNotEmpty) ...[
                SegmentedButton<bool>(
                  key: const Key('direct_intake_mode_toggle'),
                  segments: const [
                    ButtonSegment<bool>(
                      value: true,
                      label: Text('Use Saved Draft'),
                      icon: Icon(Icons.folder_open_rounded, size: 16),
                    ),
                    ButtonSegment<bool>(
                      value: false,
                      label: Text('New Brief'),
                      icon: Icon(Icons.add_circle_outline_rounded, size: 16),
                    ),
                  ],
                  selected: {_useSavedDraft},
                  onSelectionChanged: (sel) {
                    setState(() {
                      _useSavedDraft = sel.first;
                      if (_useSavedDraft && selectedDraft != null) {
                        _hydrateFromDraft(selectedDraft);
                      } else if (!_useSavedDraft) {
                        _titleController.clear();
                        _addressController.clear();
                        _sizeController.clear();
                        _scopeController.clear();
                      }
                    });
                  },
                ),
                const SizedBox(height: AppTokens.space16),
              ],
              if (_useSavedDraft && drafts.isNotEmpty) ...[
                const Text('Select Project Draft', style: AppTypography.sectionHeading),
                const SizedBox(height: AppTokens.space8),
                ...drafts.map((draft) {
                  final selected = draft.id == _selectedDraftId;
                  return Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppTokens.radiusCard),
                      side: BorderSide(
                        color: selected
                            ? AppColors.primary
                            : AppColors.cardBorder,
                        width: selected ? 1.5 : 1,
                      ),
                    ),
                    child: ListTile(
                      key: Key('direct_draft_${draft.id}'),
                      leading: Icon(
                        selected
                            ? Icons.radio_button_checked
                            : Icons.radio_button_off,
                        color: selected
                            ? AppColors.primary
                            : AppColors.textMuted,
                      ),
                      title: Text(draft.title, style: AppTypography.cardTitle),
                      subtitle: Text(
                        '${draft.district} · ${CurrencyFormatter.formatLkr(draft.ownerBudget)} · ${draft.requestedDurationMonths ?? 0} mo',
                        style: AppTypography.caption,
                      ),
                      onTap: () {
                        setState(() {
                          _selectedDraftId = draft.id;
                          _hydrateFromDraft(draft);
                        });
                      },
                    ),
                  );
                }),
                const SizedBox(height: AppTokens.space8),
                SwitchListTile(
                  key: const Key('direct_expand_draft_editor'),
                  value: _expandDraftEditor,
                  activeThumbColor: AppColors.primary,
                  title: const Text(
                    'Review / Edit Draft Scope Before Sending',
                    style: AppTypography.secondaryBody,
                  ),
                  onChanged: (v) => setState(() => _expandDraftEditor = v),
                ),
              ],
              if (!_useSavedDraft || _expandDraftEditor) ...[
                Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: AppTokens.space8),
                      TextFormField(
                        key: const Key('direct_title_field'),
                        controller: _titleController,
                        decoration: const InputDecoration(
                          labelText: 'Project Title *',
                          hintText: 'e.g., Nawala Two-Storey Residence',
                        ),
                        validator: (v) => (v == null || v.trim().length < 3)
                            ? 'Enter a project title.'
                            : null,
                      ),
                      const SizedBox(height: AppTokens.space12),
                      DropdownButtonFormField<String>(
                        initialValue: _selectedCategory,
                        decoration: const InputDecoration(labelText: 'Category'),
                        items: _directCategories
                            .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _selectedCategory = v);
                        },
                      ),
                      const SizedBox(height: AppTokens.space12),
                      DropdownButtonFormField<String>(
                        initialValue: _selectedDistrict,
                        decoration: const InputDecoration(labelText: 'District'),
                        items: _directDistricts
                            .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _selectedDistrict = v);
                        },
                      ),
                      const SizedBox(height: AppTokens.space12),
                      TextFormField(
                        key: const Key('direct_address_field'),
                        controller: _addressController,
                        decoration: const InputDecoration(
                          labelText: 'Private Site Address *',
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Enter site address.'
                            : null,
                      ),
                      const SizedBox(height: AppTokens.space12),
                      TextFormField(
                        key: const Key('direct_size_field'),
                        controller: _sizeController,
                        decoration: const InputDecoration(
                          labelText: 'Size / Scale (sq ft)',
                          hintText: 'e.g., 2,400 sq ft',
                        ),
                        onChanged: (_) => setState(() {}),
                      ),
                      const SizedBox(height: AppTokens.space12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Scope of Work *',
                            style: AppTypography.formLabel,
                          ),
                          AiScopeWriterButton(
                            buttonKey: const Key('direct_ai_scope_button'),
                            initialHint: _scopeController.text,
                            onApplyScope: (text) =>
                                setState(() => _scopeController.text = text),
                          ),
                        ],
                      ),
                      TextFormField(
                        key: const Key('direct_scope_field'),
                        controller: _scopeController,
                        maxLines: 4,
                        decoration: const InputDecoration(
                          hintText: 'Describe structural and finishing scope...',
                        ),
                        validator: (v) => (v == null || v.trim().length < 12)
                            ? 'Provide at least 12 characters.'
                            : null,
                      ),
                      const SizedBox(height: AppTokens.space12),
                      TextFormField(
                        key: const Key('direct_budget_field'),
                        controller: _budgetController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Target Budget (LKR) *',
                          prefixText: 'LKR ',
                        ),
                        onChanged: (_) => setState(() {}),
                      ),
                      const SizedBox(height: AppTokens.space8),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        value: _isBudgetDisclosed,
                        activeThumbColor: AppColors.primary,
                        title: const Text(
                          'Disclose Target Budget to Contractor',
                          style: AppTypography.secondaryBody,
                        ),
                        onChanged: (v) => setState(() => _isBudgetDisclosed = v),
                      ),
                      TextFormField(
                        key: const Key('direct_duration_field'),
                        controller: _durationController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Expected Duration (Months) *',
                        ),
                      ),
                      const SizedBox(height: AppTokens.space12),
                      AiBudgetSanityCard(
                        district: _selectedDistrict,
                        category: _selectedCategory,
                        sizeDescription: _sizeController.text,
                        ownerBudget: budgetMoney,
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: AppTokens.space20),
              ElevatedButton.icon(
                key: const Key('direct_dispatch_button'),
                onPressed: _isSubmitting
                    ? null
                    : () {
                        if (_useSavedDraft && selectedDraft != null) {
                          _submitSavedDraft(selectedDraft);
                        } else {
                          _submitNewDirectBrief();
                        }
                      },
                icon: const Icon(Icons.send_rounded),
                label: Text(
                  _isSubmitting
                      ? 'Sending Direct Request...'
                      : 'Send Direct Quote Request',
                ),
              ),
              const SizedBox(height: AppTokens.space24),
            ],
          );
        },
      ),
    );
  }
}
