import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';

/// Navigation or action shortcut displayed on foundation placeholder screens.
final class PlaceholderRouteLink {
  const PlaceholderRouteLink({
    required this.label,
    this.location,
    this.onPressed,
    this.isPrimary = false,
    this.useGo = false,
  }) : assert(
         location != null || onPressed != null,
         'Either location or onPressed must be provided.',
       );

  final String label;
  final String? location;
  final VoidCallback? onPressed;
  final bool isPrimary;
  final bool useGo;
}

/// Clean foundation placeholder matching BuildZync Material 3 design tokens.
class FeaturePlaceholderScreen extends StatelessWidget {
  const FeaturePlaceholderScreen({
    super.key,
    required this.screenId,
    required this.title,
    required this.subtitle,
    this.routeParams = const {},
    this.showAppBar = true,
    this.links = const [],
  });

  final String screenId;
  final String title;
  final String subtitle;
  final Map<String, String> routeParams;
  final bool showAppBar;
  final List<PlaceholderRouteLink> links;

  @override
  Widget build(BuildContext context) {
    final content = SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          horizontal: AppTokens.screenHorizontalPadding,
          vertical: AppTokens.space20,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppTokens.space20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppTokens.space12,
                            vertical: AppTokens.space4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primaryLight,
                            borderRadius: BorderRadius.circular(
                              AppTokens.radiusFull,
                            ),
                          ),
                          child: Text(
                            screenId,
                            style: AppTypography.badge.copyWith(
                              color: AppColors.primaryDark,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppTokens.space12),
                        Text(title, style: AppTypography.mainScreenHeading),
                        const SizedBox(height: AppTokens.space8),
                        Text(subtitle, style: AppTypography.secondaryBody),
                        if (routeParams.isNotEmpty) ...[
                          const SizedBox(height: AppTokens.space16),
                          const Divider(color: AppColors.cardBorder),
                          const SizedBox(height: AppTokens.space12),
                          Text(
                            'Route Parameters',
                            style: AppTypography.formLabel,
                          ),
                          const SizedBox(height: AppTokens.space8),
                          for (final entry in routeParams.entries)
                            Padding(
                              padding: const EdgeInsets.only(
                                bottom: AppTokens.space4,
                              ),
                              child: Row(
                                children: [
                                  Text(
                                    '${entry.key}: ',
                                    style: AppTypography.caption,
                                  ),
                                  Expanded(
                                    child: Text(
                                      entry.value,
                                      style: AppTypography.primaryBody,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ],
                    ),
                  ),
                ),
                if (links.isNotEmpty) ...[
                  const SizedBox(height: AppTokens.space16),
                  for (final link in links)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppTokens.space12),
                      child: link.isPrimary
                          ? ElevatedButton(
                              onPressed: () => _navigate(context, link),
                              child: Text(link.label),
                            )
                          : OutlinedButton(
                              onPressed: () => _navigate(context, link),
                              child: Text(link.label),
                            ),
                    ),
                ],
              ],
            ),
          ),
        ),
      ),
    );

    if (!showAppBar) {
      return ColoredBox(color: AppColors.background, child: content);
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.sectionHeading.copyWith(
            color: AppColors.textOnDark,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: content,
    );
  }

  void _navigate(BuildContext context, PlaceholderRouteLink link) {
    if (link.onPressed != null) {
      link.onPressed!();
      return;
    }
    final target = link.location;
    if (target == null) return;
    if (link.useGo) {
      context.go(target);
    } else {
      context.push(target);
    }
  }
}
