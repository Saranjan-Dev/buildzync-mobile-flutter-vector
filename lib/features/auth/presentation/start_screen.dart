import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_routes.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/state/session_provider.dart';
import '../../../core/theme/app_theme.dart';
import 'widgets/auth_background.dart';
import 'widgets/auth_brand_emblem.dart';

/// `OWN-SCR-001` — Brand Splash & Start Screen (`/start`).
class StartScreen extends ConsumerWidget {
  const StartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localeCode = ref.watch(sessionProvider.select((s) => s.localeCode));
    final strings = AppStrings.of(localeCode);

    return AuthBackground(
      centerContent: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Center(child: AuthBrandEmblem()),
          const SizedBox(height: AppTokens.space24),
          Text(
            strings.brandTagline,
            textAlign: TextAlign.center,
            style: AppTypography.displayHero.copyWith(color: AppColors.navy),
          ),
          const SizedBox(height: AppTokens.space12),
          Text(
            strings.startSubtitle,
            textAlign: TextAlign.center,
            style: AppTypography.secondaryBody,
          ),
          const SizedBox(height: AppTokens.space32),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppTokens.space16),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(
                        AppTokens.radiusInput,
                      ),
                    ),
                    child: const Icon(
                      Icons.verified_user_outlined,
                      color: AppColors.primaryDark,
                    ),
                  ),
                  const SizedBox(width: AppTokens.space12),
                  Expanded(
                    child: Text(
                      strings.welcomeHighlightVerified,
                      style: AppTypography.secondaryBody.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppTokens.space24),
          ElevatedButton(
            key: const Key('start_get_started_button'),
            onPressed: () => context.go(AppRoutes.language),
            child: Text(strings.getStarted),
          ),
          const SizedBox(height: AppTokens.space12),
          TextButton(
            key: const Key('start_skip_welcome_button'),
            onPressed: () => context.go(AppRoutes.welcome),
            child: Text(strings.skipToWelcome),
          ),
        ],
      ),
    );
  }
}
