import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../data/models/contractor.dart';
import '../../../../data/models/review.dart';
import '../../application/reviews_provider.dart';

/// Opens the post-handover Verified Contractor Review modal bottom sheet wired
/// to `POST /api/v1/owner/projects/{projectId}/review`.
Future<ContractorReview?> showSubmitContractorReviewSheet(
  BuildContext context,
  WidgetRef ref, {
  required String projectId,
  String? organisationId,
  String? contractorName,
}) async {
  final commentController = TextEditingController();
  final formKey = GlobalKey<FormState>();
  var selectedRating = 5;
  int? punctualityRating;
  int? qualityRating;
  int? budgetRating;
  var isSubmitting = false;
  String? errorMessage;

  final result = await showModalBottomSheet<ContractorReview>(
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
        builder: (sheetContext, setModalState) {
          return SafeArea(
            top: false,
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                AppTokens.space20,
                AppTokens.space20,
                AppTokens.space20,
                MediaQuery.of(sheetContext).viewInsets.bottom +
                    AppTokens.space24,
              ),
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      contractorName != null && contractorName.isNotEmpty
                          ? 'Review $contractorName'
                          : 'Contractor Review Portal',
                      style: AppTypography.sectionHeading,
                    ),
                    const SizedBox(height: AppTokens.space4),
                    const Text(
                      'Verified Owner reviews are published only after handover acknowledgement or project completion.',
                      style: AppTypography.caption,
                    ),
                    if (errorMessage != null) ...[
                      const SizedBox(height: AppTokens.space12),
                      Container(
                        key: const Key('handover_review_error_banner'),
                        padding: const EdgeInsets.all(AppTokens.space12),
                        decoration: BoxDecoration(
                          color: AppColors.errorLight,
                          borderRadius: BorderRadius.circular(
                            AppTokens.radiusInput,
                          ),
                          border: Border.all(
                            color: AppColors.error.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.error_outline_rounded,
                              size: 18,
                              color: AppColors.error,
                            ),
                            const SizedBox(width: AppTokens.space8),
                            Expanded(
                              child: Text(
                                errorMessage!,
                                style: AppTypography.caption.copyWith(
                                  color: AppColors.error,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: AppTokens.space16),
                    Text(
                      'Overall Rating ($selectedRating / 5 — ${_ratingLabel(selectedRating)})',
                      textAlign: TextAlign.center,
                      style: AppTypography.cardTitle,
                    ),
                    const SizedBox(height: AppTokens.space4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(5, (index) {
                        final starValue = index + 1;
                        return IconButton(
                          key: Key('review_star_$starValue'),
                          onPressed: isSubmitting
                              ? null
                              : () => setModalState(
                                    () => selectedRating = starValue,
                                  ),
                          icon: Icon(
                            selectedRating >= starValue
                                ? Icons.star_rounded
                                : Icons.star_border_rounded,
                            color: AppColors.warning,
                            size: 34,
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: AppTokens.space12),
                    const Text(
                      'Optional Category Ratings',
                      style: AppTypography.caption,
                    ),
                    const SizedBox(height: AppTokens.space8),
                    _OptionalRatingRow(
                      label: 'Schedule & Punctuality',
                      value: punctualityRating,
                      disabled: isSubmitting,
                      onChanged: (v) =>
                          setModalState(() => punctualityRating = v),
                    ),
                    _OptionalRatingRow(
                      label: 'Workmanship Quality',
                      value: qualityRating,
                      disabled: isSubmitting,
                      onChanged: (v) => setModalState(() => qualityRating = v),
                    ),
                    _OptionalRatingRow(
                      label: 'Budget Adherence',
                      value: budgetRating,
                      disabled: isSubmitting,
                      onChanged: (v) => setModalState(() => budgetRating = v),
                    ),
                    const SizedBox(height: AppTokens.space12),
                    TextFormField(
                      key: const Key('handover_review_comment_field'),
                      controller: commentController,
                      enabled: !isSubmitting,
                      maxLines: 3,
                      maxLength: 4000,
                      decoration: const InputDecoration(
                        labelText: 'Your Verified Review *',
                        hintText:
                            'Share workmanship quality, schedule adherence, and communication feedback.',
                      ),
                      validator: (v) {
                        final trimmed = v?.trim() ?? '';
                        if (trimmed.isEmpty) {
                          return 'Please write a brief review.';
                        }
                        if (trimmed.length < 5) {
                          return 'Please provide at least 5 characters.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppTokens.space16),
                    ElevatedButton(
                      key: const Key('handover_review_submit_button'),
                      onPressed: isSubmitting
                          ? null
                          : () async {
                              if (!(formKey.currentState?.validate() ??
                                  false)) {
                                return;
                              }
                              setModalState(() {
                                isSubmitting = true;
                                errorMessage = null;
                              });
                              try {
                                final created = await ref
                                    .read(reviewActionsProvider.notifier)
                                    .submitReview(
                                      projectId: projectId,
                                      organisationId: organisationId,
                                      request: SubmitContractorReviewRequest(
                                        rating: selectedRating,
                                        punctualityRating: punctualityRating,
                                        qualityRating: qualityRating,
                                        budgetRating: budgetRating,
                                        comment: commentController.text,
                                      ),
                                    );
                                if (!sheetContext.mounted) return;
                                Navigator.of(sheetContext).pop(created);
                              } catch (e) {
                                final msg = e is ApiException
                                    ? e.message
                                    : e.toString();
                                if (sheetContext.mounted) {
                                  setModalState(() {
                                    isSubmitting = false;
                                    errorMessage = msg;
                                  });
                                }
                              }
                            },
                      child: Text(
                        isSubmitting
                            ? 'Publishing...'
                            : 'Publish Verified Review',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    },
  );
  commentController.dispose();
  return result;
}

String _ratingLabel(int rating) {
  return switch (rating) {
    1 => 'Poor',
    2 => 'Fair',
    3 => 'Good',
    4 => 'Very Good',
    _ => 'Excellent',
  };
}

class _OptionalRatingRow extends StatelessWidget {
  const _OptionalRatingRow({
    required this.label,
    required this.value,
    required this.disabled,
    required this.onChanged,
  });

  final String label;
  final int? value;
  final bool disabled;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTokens.space4),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: AppTypography.secondaryBody),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(5, (index) {
              final star = index + 1;
              final active = value != null && value! >= star;
              return InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: disabled
                    ? null
                    : () => onChanged(value == star ? null : star),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
                  child: Icon(
                    active ? Icons.star_rounded : Icons.star_border_rounded,
                    size: 20,
                    color: active ? AppColors.warning : AppColors.textMuted,
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
