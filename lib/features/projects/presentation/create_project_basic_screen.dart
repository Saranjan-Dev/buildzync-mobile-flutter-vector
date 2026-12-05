import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/project.dart';
import '../../../data/repositories/project_repository.dart';
import '../../../shared/widgets/document_preview_sheet.dart';
import '../../../shared/widgets/state_views.dart';
import '../application/projects_provider.dart';

const List<String> _projectCategories = [
  'Residential',
  'Renovation',
  'Eco Villa',
  'Commercial',
];

const List<String> _sriLankanDistricts = [
  'Colombo',
  'Gampaha',
  'Kalutara',
  'Kandy',
  'Galle',
  'Matara',
  'Kurunegala',
  'Negombo',
  'Ratnapura',
  'Anuradhapura',
];

/// `OWN-SCR-010` — Project Intake Step 1: Basic Scope & Media (`/project/:id/create/basic`).
class CreateProjectBasicScreen extends ConsumerStatefulWidget {
  const CreateProjectBasicScreen({super.key, required this.projectId});

  final String projectId;

  @override
  ConsumerState<CreateProjectBasicScreen> createState() =>
      _CreateProjectBasicScreenState();
}

class _CreateProjectBasicScreenState
    extends ConsumerState<CreateProjectBasicScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _sizeController = TextEditingController();
  final TextEditingController _scopeController = TextEditingController();

  String _selectedCategory = _projectCategories.first;
  String _selectedDistrict = _sriLankanDistricts.first;
  List<ProjectAttachment> _attachments = [];
  bool _hydrated = false;
  bool _isSaving = false;

  @override
  void dispose() {
    _titleController.dispose();
    _addressController.dispose();
    _sizeController.dispose();
    _scopeController.dispose();
    super.dispose();
  }

  void _hydrateFromProject(Project project) {
    if (_hydrated) return;
    _hydrated = true;
    _titleController.text = project.title;
    _addressController.text = project.privateSiteAddress;
    _sizeController.text = project.sizeDescription;
    _scopeController.text = project.scopeSummary;
    if (_projectCategories.contains(project.category)) {
      _selectedCategory = project.category;
    }
    if (_sriLankanDistricts.contains(project.district)) {
      _selectedDistrict = project.district;
    }
    _attachments = List<ProjectAttachment>.from(project.attachments);
  }

  Future<void> _save({required bool continueToFinance}) async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isSaving = true);
    try {
      final saved = await ref
          .read(projectsListProvider.notifier)
          .saveBasicDraft(
            ProjectBasicDraftInput(
              projectId: widget.projectId == 'new' ? null : widget.projectId,
              title: _titleController.text.trim(),
              category: _selectedCategory,
              district: _selectedDistrict,
              privateSiteAddress: _addressController.text.trim(),
              sizeDescription: _sizeController.text.trim(),
              scopeSummary: _scopeController.text.trim(),
              attachments: _attachments,
            ),
          );

      if (!mounted) return;
      if (continueToFinance) {
        context.push(AppRoutes.projectCreateFinancePath(saved.id));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Project draft saved.')),
        );
        context.go(AppRoutes.projectDraftReadinessPath(saved.id));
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

  void _openAiScopeWriterSheet() {
    final hintController = TextEditingController(
      text: _sizeController.text.trim().isEmpty
          ? 'Two-storey modern family house with 3 bedrooms and solar provision'
          : _sizeController.text.trim(),
    );
    var voiceLanguage = 'EN';

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppTokens.radiusCard),
        ),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                AppTokens.space20,
                AppTokens.space20,
                AppTokens.space20,
                MediaQuery.of(context).viewInsets.bottom + AppTokens.space20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.auto_awesome_rounded,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: AppTokens.space8),
                      const Expanded(
                        child: Text(
                          'AI Scope Writer (Advisory Draft)',
                          style: AppTypography.cardTitle,
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(sheetContext).pop(),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppTokens.space8),
                  const Text(
                    'Describe your build or choose voice language. Generated text inserts as an editable draft for your review.',
                    style: AppTypography.caption,
                  ),
                  const SizedBox(height: AppTokens.space12),
                  Wrap(
                    spacing: AppTokens.space8,
                    children: ['EN', 'தமிழ்', 'සිංහල'].map((lang) {
                      return ChoiceChip(
                        label: Text(lang),
                        selected: voiceLanguage == lang,
                        onSelected: (_) =>
                            setModalState(() => voiceLanguage = lang),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: AppTokens.space12),
                  TextField(
                    controller: hintController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Brief notes / dictated points',
                      hintText:
                          'e.g., 2,400 sq ft, 3 bedrooms, courtyard, waterproofing',
                    ),
                  ),
                  const SizedBox(height: AppTokens.space16),
                  ElevatedButton.icon(
                    onPressed: () {
                      final note = hintController.text.trim();
                      final generated =
                          '$_selectedCategory construction in $_selectedDistrict (${note.isEmpty ? 'standard residential brief' : note}). '
                          'Includes substructure & foundation works, reinforced concrete frame, masonry walling, waterproofing, concealed MEP rough-in, tiling, sanitaryware, and turnkey finishes per approved drawings.';
                      _scopeController.text = generated;
                      Navigator.of(sheetContext).pop();
                      ScaffoldMessenger.of(this.context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Advisory scope inserted — review and edit before saving.',
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.edit_note_rounded, size: 18),
                    label: const Text('Insert Editable Draft'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _addAttachment({required bool isImage}) {
    final nextIndex = _attachments.length + 1;
    final name = isImage
        ? 'Site_Condition_Photo_$nextIndex.jpg'
        : 'Architectural_Plan_Sheet_$nextIndex.pdf';
    setState(() {
      _attachments = [
        ..._attachments,
        ProjectAttachment(
          id: 'att_${DateTime.now().millisecondsSinceEpoch}_$nextIndex',
          name: name,
          type: isImage ? 'image' : 'document',
          path: isImage ? 'uploads/images/$name' : 'uploads/docs/$name',
          sizeBytes: isImage ? 840000 : 1420000,
          isSharedWithContractors: true,
        ),
      ];
    });
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.projectId != 'new';
    final projectAsync = isEditing
        ? ref.watch(projectDetailProvider(widget.projectId))
        : const AsyncData<Project?>(null);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Project Intake · Step 1 of 2'),
      ),
      body: projectAsync.when(
        loading: () => const LoadingStateView(message: 'Loading draft...'),
        error: (error, _) => ErrorStateView(message: error.toString()),
        data: (existingProject) {
          if (existingProject != null) {
            _hydrateFromProject(existingProject);
          }

          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(AppTokens.space16),
              children: [
                _StepIndicatorCard(
                  stepNumber: 1,
                  title: 'Basic Scope & Supporting Media',
                  subtitle:
                      'Exact street address remains hidden from bidders until contract award.',
                ),
                const SizedBox(height: AppTokens.space16),
                TextFormField(
                  key: const Key('create_basic_title_field'),
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: 'Project Title *',
                    hintText: 'e.g., Nawala Two-Storey Residence',
                  ),
                  validator: (value) {
                    if (value == null || value.trim().length < 3) {
                      return 'Enter a descriptive project title.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppTokens.space16),
                const Text('Project Category *', style: AppTypography.formLabel),
                const SizedBox(height: AppTokens.space8),
                Wrap(
                  spacing: AppTokens.space8,
                  runSpacing: AppTokens.space8,
                  children: _projectCategories.map((category) {
                    return ChoiceChip(
                      key: Key('create_basic_category_$category'),
                      label: Text(category),
                      selected: _selectedCategory == category,
                      selectedColor: AppColors.primaryLight,
                      onSelected: (_) =>
                          setState(() => _selectedCategory = category),
                    );
                  }).toList(),
                ),
                const SizedBox(height: AppTokens.space16),
                DropdownButtonFormField<String>(
                  key: const Key('create_basic_district_dropdown'),
                  initialValue: _selectedDistrict,
                  decoration: const InputDecoration(labelText: 'District *'),
                  items: _sriLankanDistricts
                      .map(
                        (district) => DropdownMenuItem(
                          value: district,
                          child: Text(district),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _selectedDistrict = value);
                    }
                  },
                ),
                const SizedBox(height: AppTokens.space16),
                TextFormField(
                  key: const Key('create_basic_address_field'),
                  controller: _addressController,
                  decoration: const InputDecoration(
                    labelText: 'Private Site Address *',
                    hintText: 'Street / Lane (kept private during tendering)',
                    helperText:
                        'Only district is shown to bidders prior to contract award.',
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Enter the site address.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppTokens.space16),
                TextFormField(
                  key: const Key('create_basic_size_field'),
                  controller: _sizeController,
                  decoration: const InputDecoration(
                    labelText: 'Approximate Size / Scale',
                    hintText: 'e.g., 2,400 sq ft · 3 Bedrooms · 2 Storeys',
                  ),
                ),
                const SizedBox(height: AppTokens.space16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Construction Scope *',
                      style: AppTypography.formLabel,
                    ),
                    TextButton.icon(
                      key: const Key('create_basic_ai_scope_button'),
                      onPressed: _openAiScopeWriterSheet,
                      icon: const Icon(Icons.auto_awesome_rounded, size: 16),
                      label: const Text('AI Scope Writer'),
                    ),
                  ],
                ),
                TextFormField(
                  key: const Key('create_basic_scope_field'),
                  controller: _scopeController,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    hintText:
                        'Outline structural works, finishes, MEP, or special requirements...',
                  ),
                  validator: (value) {
                    if (value == null || value.trim().length < 12) {
                      return 'Provide at least 12 characters describing your scope.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppTokens.space20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Drawings & Site Photos',
                      style: AppTypography.cardTitle,
                    ),
                    Wrap(
                      spacing: AppTokens.space8,
                      children: [
                        OutlinedButton.icon(
                          onPressed: () => _addAttachment(isImage: true),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 36),
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppTokens.space12,
                            ),
                          ),
                          icon: const Icon(Icons.add_a_photo_outlined, size: 16),
                          label: const Text('Photo'),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => _addAttachment(isImage: false),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 36),
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppTokens.space12,
                            ),
                          ),
                          icon: const Icon(Icons.upload_file_outlined, size: 16),
                          label: const Text('PDF/DWG'),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: AppTokens.space8),
                if (_attachments.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(AppTokens.space12),
                      child: Text(
                        'No files attached yet. Adding floor plans or site photos helps contractors price accurately.',
                        style: AppTypography.caption,
                      ),
                    ),
                  )
                else
                  ..._attachments.map(
                    (attachment) => Card(
                      child: ListTile(
                        leading: Icon(
                          attachment.type == 'image'
                              ? Icons.image_outlined
                              : Icons.picture_as_pdf_outlined,
                          color: AppColors.primary,
                        ),
                        title: Text(
                          attachment.name,
                          style: AppTypography.primaryBody,
                        ),
                        subtitle: Text(
                          'Tap to preview',
                          style: AppTypography.caption,
                        ),
                        onTap: () => showDocumentPreviewSheet(
                          context,
                          title: attachment.name,
                          type: attachment.type,
                          sizeBytes: attachment.sizeBytes,
                          isShared: attachment.isSharedWithContractors,
                          path: attachment.path,
                        ),
                        trailing: IconButton(
                          tooltip: 'Remove',
                          icon: const Icon(Icons.delete_outline_rounded),
                          onPressed: () {
                            setState(() {
                              _attachments = _attachments
                                  .where((a) => a.id != attachment.id)
                                  .toList();
                            });
                          },
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: AppTokens.space24),
                ElevatedButton(
                  key: const Key('create_basic_continue_button'),
                  onPressed: _isSaving
                      ? null
                      : () => _save(continueToFinance: true),
                  child: Text(
                    _isSaving
                        ? 'Saving...'
                        : 'Continue to Budget & Timeline',
                  ),
                ),
                const SizedBox(height: AppTokens.space12),
                OutlinedButton(
                  key: const Key('create_basic_save_draft_button'),
                  onPressed: _isSaving
                      ? null
                      : () => _save(continueToFinance: false),
                  child: const Text('Save Draft & View Readiness'),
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

class _StepIndicatorCard extends StatelessWidget {
  const _StepIndicatorCard({
    required this.stepNumber,
    required this.title,
    required this.subtitle,
  });

  final int stepNumber;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppTokens.space16),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(AppTokens.radiusCard),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: AppColors.primary,
            child: Text(
              '$stepNumber',
              style: AppTypography.buttonLabel.copyWith(
                color: AppColors.textOnDark,
              ),
            ),
          ),
          const SizedBox(width: AppTokens.space12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTypography.cardTitle),
                const SizedBox(height: 2),
                Text(subtitle, style: AppTypography.caption),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
