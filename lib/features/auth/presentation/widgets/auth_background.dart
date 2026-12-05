import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';

/// Shared keyboard-safe, tablet-centered scaffold background for onboarding & auth.
class AuthBackground extends StatelessWidget {
  const AuthBackground({
    super.key,
    required this.child,
    this.appBar,
    this.centerContent = false,
  });

  final Widget child;
  final PreferredSizeWidget? appBar;
  final bool centerContent;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: appBar,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              padding: const EdgeInsets.symmetric(
                horizontal: AppTokens.screenHorizontalPadding,
                vertical: AppTokens.space24,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - (AppTokens.space24 * 2),
                ),
                child: Center(
                  heightFactor: centerContent ? null : 1.0,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: child,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
