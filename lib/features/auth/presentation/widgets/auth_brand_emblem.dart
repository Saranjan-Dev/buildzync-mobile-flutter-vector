import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';

/// Signature BuildZync monogram emblem used across Start, Language, Welcome, and Auth.
class AuthBrandEmblem extends StatelessWidget {
  const AuthBrandEmblem({
    super.key,
    this.compact = false,
    this.showOwnerBadge = true,
  });

  final bool compact;
  final bool showOwnerBadge;

  @override
  Widget build(BuildContext context) {
    final badgeSize = compact ? 52.0 : 76.0;
    final iconSize = compact ? 28.0 : 40.0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: badgeSize,
          height: badgeSize,
          decoration: BoxDecoration(
            color: AppColors.navy,
            borderRadius: BorderRadius.circular(
              compact ? AppTokens.radiusCard : 22,
            ),
            border: Border.all(
              color: AppColors.primary.withValues(alpha: 0.35),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.navy.withValues(alpha: 0.14),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(
                Icons.apartment_rounded,
                size: iconSize,
                color: AppColors.textOnDark,
              ),
              Positioned(
                right: compact ? 8 : 12,
                bottom: compact ? 8 : 12,
                child: Container(
                  width: compact ? 10 : 14,
                  height: compact ? 10 : 14,
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: compact ? AppTokens.space12 : AppTokens.space16),
        Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Build',
              style:
                  (compact
                          ? AppTypography.sectionHeading
                          : AppTypography.mainScreenHeading)
                      .copyWith(color: AppColors.navy),
            ),
            Text(
              'Zync',
              style:
                  (compact
                          ? AppTypography.sectionHeading
                          : AppTypography.mainScreenHeading)
                      .copyWith(color: AppColors.primary),
            ),
            if (showOwnerBadge) ...[
              const SizedBox(width: AppTokens.space8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTokens.space8,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(AppTokens.radiusFull),
                ),
                child: Text(
                  'OWNER',
                  style: AppTypography.micro.copyWith(
                    color: AppColors.primaryDark,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}
