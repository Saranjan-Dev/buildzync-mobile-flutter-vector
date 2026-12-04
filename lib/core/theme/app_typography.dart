import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_tokens.dart';

/// Centralized typography hierarchy adhering to `BZ-RULE-FLUTTER-TYPO-001`.
///
/// Widgets must consume these semantic roles or `Theme.of(context).textTheme`
/// instead of hardcoding raw `fontSize` values.
abstract final class AppTypography {
  static const String fontFamily = 'Inter';

  static const List<String> fontFamilyFallback = [
    'Roboto',
    'Noto Sans Tamil',
    'Noto Sans Sinhala',
    'sans-serif',
  ];

  static const TextStyle displayHero = TextStyle(
    fontFamily: fontFamily,
    fontFamilyFallback: fontFamilyFallback,
    fontSize: AppTokens.fontSizeDisplay,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.3,
    height: 1.2,
    color: AppColors.textPrimary,
  );

  static const TextStyle mainScreenHeading = TextStyle(
    fontFamily: fontFamily,
    fontFamilyFallback: fontFamilyFallback,
    fontSize: AppTokens.fontSizeMainHeading,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.25,
    height: 1.25,
    color: AppColors.textPrimary,
  );

  static const TextStyle sectionHeading = TextStyle(
    fontFamily: fontFamily,
    fontFamilyFallback: fontFamilyFallback,
    fontSize: AppTokens.fontSizeSectionHeading,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.2,
    height: 1.3,
    color: AppColors.textPrimary,
  );

  static const TextStyle cardTitle = TextStyle(
    fontFamily: fontFamily,
    fontFamilyFallback: fontFamilyFallback,
    fontSize: AppTokens.fontSizeCardTitle,
    fontWeight: FontWeight.w700,
    height: 1.35,
    color: AppColors.textPrimary,
  );

  static const TextStyle primaryBody = TextStyle(
    fontFamily: fontFamily,
    fontFamilyFallback: fontFamilyFallback,
    fontSize: AppTokens.fontSizePrimaryBody,
    fontWeight: FontWeight.w400,
    height: 1.45,
    color: AppColors.textPrimary,
  );

  static const TextStyle secondaryBody = TextStyle(
    fontFamily: fontFamily,
    fontFamilyFallback: fontFamilyFallback,
    fontSize: AppTokens.fontSizeSecondaryBody,
    fontWeight: FontWeight.w400,
    height: 1.45,
    color: AppColors.textSecondary,
  );

  static const TextStyle buttonLabel = TextStyle(
    fontFamily: fontFamily,
    fontFamilyFallback: fontFamilyFallback,
    fontSize: AppTokens.fontSizeButton,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.1,
    height: 1.25,
  );

  static const TextStyle inputText = TextStyle(
    fontFamily: fontFamily,
    fontFamilyFallback: fontFamilyFallback,
    fontSize: AppTokens.fontSizeInput,
    fontWeight: FontWeight.w400,
    height: 1.4,
    color: AppColors.textPrimary,
  );

  static const TextStyle formLabel = TextStyle(
    fontFamily: fontFamily,
    fontFamilyFallback: fontFamilyFallback,
    fontSize: AppTokens.fontSizeFormLabel,
    fontWeight: FontWeight.w500,
    height: 1.35,
    color: AppColors.textSecondary,
  );

  static const TextStyle navigationLabel = TextStyle(
    fontFamily: fontFamily,
    fontFamilyFallback: fontFamilyFallback,
    fontSize: AppTokens.fontSizeNavigation,
    fontWeight: FontWeight.w600,
    height: 1.25,
  );

  static const TextStyle caption = TextStyle(
    fontFamily: fontFamily,
    fontFamilyFallback: fontFamilyFallback,
    fontSize: AppTokens.fontSizeCaption,
    fontWeight: FontWeight.w400,
    height: 1.35,
    color: AppColors.textMuted,
  );

  static const TextStyle badge = TextStyle(
    fontFamily: fontFamily,
    fontFamilyFallback: fontFamilyFallback,
    fontSize: AppTokens.fontSizeBadge,
    fontWeight: FontWeight.w600,
    height: 1.2,
  );

  static const TextStyle micro = TextStyle(
    fontFamily: fontFamily,
    fontFamilyFallback: fontFamilyFallback,
    fontSize: AppTokens.fontSizeMicro,
    fontWeight: FontWeight.w500,
    height: 1.25,
    color: AppColors.textMuted,
  );

  static TextTheme get textTheme => const TextTheme(
    displayLarge: displayHero,
    headlineLarge: mainScreenHeading,
    headlineMedium: sectionHeading,
    titleLarge: sectionHeading,
    titleMedium: cardTitle,
    titleSmall: navigationLabel,
    bodyLarge: primaryBody,
    bodyMedium: secondaryBody,
    bodySmall: caption,
    labelLarge: buttonLabel,
    labelMedium: badge,
    labelSmall: micro,
  );
}
