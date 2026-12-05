import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';

/// Opens a zoom-friendly document/photo preview modal bottom sheet for
/// project attachments and contractor quotation documents (`OWN-UC-013`, `020`).
Future<void> showDocumentPreviewSheet(
  BuildContext context, {
  required String title,
  required String type,
  int? sizeBytes,
  bool? isShared,
  String? path,
  String? subtitle,
}) {
  final isImage = type.toLowerCase() == 'image';
  final sizeLabel = _formatFileSize(sizeBytes);

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppTokens.radiusCard),
      ),
    ),
    builder: (sheetContext) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppTokens.space20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: isImage
                        ? AppColors.infoLight
                        : AppColors.primaryLight,
                    child: Icon(
                      isImage
                          ? Icons.image_outlined
                          : Icons.picture_as_pdf_outlined,
                      color: isImage ? AppColors.info : AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: AppTokens.space12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: AppTypography.cardTitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: AppTokens.space4),
                        Text(
                          subtitle ??
                              '${isImage ? 'Site Image' : 'Technical Document'}'
                                  '${sizeLabel != null ? ' · $sizeLabel' : ''}',
                          style: AppTypography.caption,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close',
                    onPressed: () => Navigator.of(sheetContext).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: AppTokens.space16),
              Container(
                height: 220,
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(AppTokens.radiusCard),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: InteractiveViewer(
                  minScale: 1.0,
                  maxScale: 3.0,
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(AppTokens.space16),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isImage
                                ? Icons.photo_size_select_actual_outlined
                                : Icons.description_outlined,
                            size: 48,
                            color: AppColors.navyLight,
                          ),
                          const SizedBox(height: AppTokens.space12),
                          Text(
                            title,
                            style: AppTypography.primaryBody.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          if (path != null && path.isNotEmpty) ...[
                            const SizedBox(height: AppTokens.space4),
                            Text(
                              path,
                              style: AppTypography.micro,
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                          const SizedBox(height: AppTokens.space8),
                          Text(
                            'Pinch to zoom preview · Verified attachment metadata',
                            style: AppTypography.caption,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              if (isShared != null) ...[
                const SizedBox(height: AppTokens.space12),
                Row(
                  children: [
                    Icon(
                      isShared
                          ? Icons.visibility_outlined
                          : Icons.lock_outline_rounded,
                      size: 16,
                      color: isShared ? AppColors.success : AppColors.textMuted,
                    ),
                    const SizedBox(width: AppTokens.space8),
                    Expanded(
                      child: Text(
                        isShared
                            ? 'Shared with invited contractors during tendering'
                            : 'Owner-private file (not shared unless selected in Tender Composer)',
                        style: AppTypography.caption,
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: AppTokens.space16),
              ElevatedButton(
                onPressed: () => Navigator.of(sheetContext).pop(),
                child: const Text('Done'),
              ),
            ],
          ),
        ),
      );
    },
  );
}

String? _formatFileSize(int? sizeBytes) {
  if (sizeBytes == null || sizeBytes <= 0) return null;
  if (sizeBytes >= 1024 * 1024) {
    return '${(sizeBytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
  if (sizeBytes >= 1024) {
    return '${(sizeBytes / 1024).round()} KB';
  }
  return '$sizeBytes B';
}
