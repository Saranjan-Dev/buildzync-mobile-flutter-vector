/// Supported UI locales for the BuildZync Project Owner app.
enum AppLocale {
  en(
    code: 'en',
    shortCode: 'EN',
    nativeName: 'English',
    displayLabel: 'English (EN)',
    subtitle: 'Default workspace language',
  ),
  ta(
    code: 'ta',
    shortCode: 'TA',
    nativeName: 'தமிழ்',
    displayLabel: 'தமிழ் (TA)',
    subtitle: 'தமிழ் இடைமுகம்',
  ),
  si(
    code: 'si',
    shortCode: 'SI',
    nativeName: 'සිංහල',
    displayLabel: 'සිංහල (SI)',
    subtitle: 'සිංහල අතුරුමුහුණත',
  );

  const AppLocale({
    required this.code,
    required this.shortCode,
    required this.nativeName,
    required this.displayLabel,
    required this.subtitle,
  });

  final String code;
  final String shortCode;
  final String nativeName;
  final String displayLabel;
  final String subtitle;

  static AppLocale fromCode(String? code) {
    return switch (code) {
      'ta' => AppLocale.ta,
      'si' => AppLocale.si,
      _ => AppLocale.en,
    };
  }
}
