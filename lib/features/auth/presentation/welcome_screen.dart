import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_routes.dart';
import '../../../core/localization/app_locale.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/state/session_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../application/auth_notifier.dart';
import 'widgets/auth_background.dart';
import 'widgets/auth_brand_emblem.dart';

/// `OWN-SCR-003` — Welcome & Guest Entry Gate (`/welcome`).
class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localeCode = ref.watch(sessionProvider.select((s) => s.localeCode));
    final activeLocale = AppLocale.fromCode(localeCode);
    final strings = AppStrings.of(localeCode);

    return AuthBackground(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                strings.appTitle,
                style: AppTypography.cardTitle.copyWith(color: AppColors.navy),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  OutlinedButton.icon(
                    key: const Key('welcome_language_shortcut'),
                    onPressed: () => context.push(AppRoutes.language),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 38),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppTokens.space12,
                        vertical: AppTokens.space8,
                      ),
                    ),
                    icon: const Icon(Icons.translate_rounded, size: 16),
                    label: Text(activeLocale.shortCode),
                  ),
                  const SizedBox(width: AppTokens.space8),
                  IconButton(
                    key: const Key('welcome_account_shortcut'),
                    tooltip: strings.languageButtonLabel,
                    onPressed: () {
                      ref.read(authNotifierProvider.notifier).enterGuestMode();
                      context.push(AppRoutes.account);
                    },
                    icon: const Icon(Icons.settings_outlined),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppTokens.space24),
          const Center(child: AuthBrandEmblem(compact: true)),
          const SizedBox(height: AppTokens.space20),
          Text(
            strings.welcomeTitle,
            textAlign: TextAlign.center,
            style: AppTypography.mainScreenHeading,
          ),
          const SizedBox(height: AppTokens.space8),
          Text(
            strings.welcomeSubtitle,
            textAlign: TextAlign.center,
            style: AppTypography.secondaryBody,
          ),
          const SizedBox(height: AppTokens.space24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppTokens.space16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    strings.welcomeHighlightsTitle,
                    style: AppTypography.cardTitle,
                  ),
                  const SizedBox(height: AppTokens.space12),
                  _HighlightRow(
                    icon: Icons.verified_outlined,
                    iconColor: AppColors.success,
                    text: strings.welcomeHighlightVerified,
                  ),
                  const SizedBox(height: AppTokens.space12),
                  _HighlightRow(
                    icon: Icons.fact_check_outlined,
                    iconColor: AppColors.primary,
                    text: strings.welcomeHighlightMilestones,
                  ),
                  const SizedBox(height: AppTokens.space12),
                  _HighlightRow(
                    icon: Icons.balance_outlined,
                    iconColor: AppColors.blue,
                    text: strings.welcomeHighlightBoq,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppTokens.space24),
          ElevatedButton.icon(
            key: const Key('welcome_explore_button'),
            onPressed: () {
              ref.read(authNotifierProvider.notifier).enterGuestMode();
              context.go(AppRoutes.explore);
            },
            icon: const Icon(Icons.explore_outlined),
            label: Text(strings.exploreContractors),
          ),
          const SizedBox(height: AppTokens.space12),
          OutlinedButton(
            key: const Key('welcome_sign_in_button'),
            onPressed: () =>
                context.push(AppRoutes.authPath(mode: 'login')),
            child: Text(strings.signIn),
          ),
          const SizedBox(height: AppTokens.space8),
          TextButton(
            key: const Key('welcome_create_account_button'),
            onPressed: () =>
                context.push(AppRoutes.authPath(mode: 'register')),
            child: Text(strings.createAccount),
          ),
        ],
      ),
    );
  }
}

class _HighlightRow extends StatelessWidget {
  const _HighlightRow({
    required this.icon,
    required this.iconColor,
    required this.text,
  });

  final IconData icon;
  final Color iconColor;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: iconColor),
        const SizedBox(width: AppTokens.space12),
        Expanded(
          child: Text(
            text,
            style: AppTypography.secondaryBody.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
