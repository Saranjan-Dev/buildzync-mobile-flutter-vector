/// Centralized spacing, radius, sizing, and font-size tokens for BuildZync Owner.
///
/// Font-size scale follows `BZ-RULE-FLUTTER-TYPO-001` (`flutter_rules.md` §8).
abstract final class AppTokens {
  // Mandatory semantic font sizes (sp)
  static const double fontSizeDisplay = 32.0;
  static const double fontSizeMainHeading = 25.0;
  static const double fontSizeSectionHeading = 20.0;
  static const double fontSizeCardTitle = 17.5;
  static const double fontSizePrimaryBody = 15.5;
  static const double fontSizeSecondaryBody = 14.5;
  static const double fontSizeButton = 15.5;
  static const double fontSizeInput = 15.5;
  static const double fontSizeFormLabel = 14.5;
  static const double fontSizeNavigation = 13.5;
  static const double fontSizeCaption = 13.0;
  static const double fontSizeBadge = 12.5;
  static const double fontSizeMicro = 12.0;

  // Spacing scale (4dp base unit)
  static const double space4 = 4.0;
  static const double space8 = 8.0;
  static const double space12 = 12.0;
  static const double space16 = 16.0;
  static const double space20 = 20.0;
  static const double space24 = 24.0;
  static const double space32 = 32.0;

  // Border radius tokens
  static const double radiusButton = 11.0;
  static const double radiusInput = 12.0;
  static const double radiusCard = 16.0;
  static const double radiusAppBarBottom = 20.0;
  static const double radiusFull = 9999.0;

  // Component geometry tokens
  static const double appBarHeight = 60.0;
  static const double buttonMinHeight = 48.0;
  static const double screenHorizontalPadding = 16.0;
}
