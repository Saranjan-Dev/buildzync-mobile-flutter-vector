import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_routes.dart';
import '../../../core/localization/app_locale.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/state/session_provider.dart';
import '../../../core/theme/app_theme.dart';
import 'widgets/auth_background.dart';
import 'widgets/auth_brand_emblem.dart';

/// `OWN-SCR-002` — Trilingual Language Selection Screen (`/language`).
class LanguageSelectionScreen extends ConsumerWidget {
  const LanguageSelectionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localeCode = ref.watch(sessionProvider.select((s) => s.localeCode));
    final selectedLocale = AppLocale.fromCode(localeCode);
    final strings = AppStrings.of(localeCode);

    return AuthBackground(
      centerContent: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Center(child: AuthBrandEmblem(compact: true)),
          const SizedBox(height: AppTokens.space24),
          Text(
            strings.chooseLanguageTitle,
            textAlign: TextAlign.center,
            style: AppTypography.mainScreenHeading,
          ),
          const SizedBox(height: AppTokens.space8),
          Text(
            strings.chooseLanguageSubtitle,
            textAlign: TextAlign.center,
            style: AppTypography.secondaryBody,
          ),
          const SizedBox(height: AppTokens.space24),
          for (final locale in AppLocale.values) ...[
            _LanguageOptionCard(
              locale: locale,
              isSelected: locale == selectedLocale,
              onTap: () {
                ref.read(sessionProvider.notifier).setLocale(locale.code);
              },
            ),
            const SizedBox(height: AppTokens.space12),
          ],
          const SizedBox(height: AppTokens.space16),
          ElevatedButton(
            key: const Key('language_continue_button'),
            onPressed: () => context.go(AppRoutes.welcome),
            child: Text(strings.continueLabel),
          ),
        ],
      ),
    );
  }
}

class _LanguageOptionCard extends StatelessWidget {
  const _LanguageOptionCard({
    required this.locale,
    required this.isSelected,
    required this.onTap,
  });

  final AppLocale locale;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      key: Key('language_option_${locale.code}'),
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppTokens.radiusCard),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.all(AppTokens.space16),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryLight.withValues(alpha: 0.45) : AppColors.surface,
          borderRadius: BorderRadius.circular(AppTokens.radiusCard),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.cardBorder,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary : AppColors.neutralLight,
                borderRadius: BorderRadius.circular(AppTokens.radiusInput),
              ),
              child: Text(
                locale.shortCode,
                style: AppTypography.buttonLabel.copyWith(
                  color: isSelected
                      ? AppColors.textOnDark
                      : AppColors.textPrimary,
                ),
              ),
            ),
            const SizedBox(width: AppTokens.space16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    locale.displayLabel,
                    style: AppTypography.cardTitle.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(locale.subtitle, style: AppTypography.caption),
                ],
              ),
            ),
            Icon(
              isSelected
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked,
              color: isSelected ? AppColors.primary : AppColors.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}
