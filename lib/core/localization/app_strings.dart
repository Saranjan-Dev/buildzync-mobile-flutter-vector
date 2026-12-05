import 'app_locale.dart';

/// Trilingual localized copy (`en`, `ta`, `si`) for Owner onboarding, auth, and shell.
final class AppStrings {
  const AppStrings._({
    required this.appTitle,
    required this.brandTagline,
    required this.startSubtitle,
    required this.getStarted,
    required this.skipToWelcome,
    required this.chooseLanguageTitle,
    required this.chooseLanguageSubtitle,
    required this.continueLabel,
    required this.welcomeTitle,
    required this.welcomeSubtitle,
    required this.welcomeHighlightsTitle,
    required this.welcomeHighlightVerified,
    required this.welcomeHighlightMilestones,
    required this.welcomeHighlightBoq,
    required this.exploreContractors,
    required this.signIn,
    required this.createAccount,
    required this.languageButtonLabel,
    required this.authLoginTitle,
    required this.authLoginSubtitle,
    required this.authRegisterTitle,
    required this.authRegisterSubtitle,
    required this.authOtpTitle,
    required this.authOtpSubtitle,
    required this.authRecoveryTitle,
    required this.authRecoverySubtitle,
    required this.authResetPasswordTitle,
    required this.authResetPasswordSubtitle,
    required this.authGoogleOnboardingTitle,
    required this.authGoogleOnboardingSubtitle,
    required this.emailOrMobileLabel,
    required this.emailOrMobileHint,
    required this.fullNameLabel,
    required this.fullNameHint,
    required this.emailLabel,
    required this.emailHint,
    required this.phoneOptionalLabel,
    required this.phoneHint,
    required this.passwordLabel,
    required this.createPasswordLabel,
    required this.confirmPasswordLabel,
    required this.forgotPassword,
    required this.continueWithGoogle,
    required this.orDivider,
    required this.noAccountPrompt,
    required this.alreadyHaveAccountPrompt,
    required this.createAccountAndSendOtp,
    required this.otpCodeLabel,
    required this.otpSentTo,
    required this.verifyAndContinue,
    required this.resendCode,
    required this.resendInSeconds,
    required this.backToRegister,
    required this.sendRecoveryCode,
    required this.recoveryTokenLabel,
    required this.recoveryTokenHint,
    required this.newPasswordLabel,
    required this.completePasswordReset,
    required this.haveRecoveryTokenCta,
    required this.requestNewRecoveryTokenCta,
    required this.backToSignIn,
    required this.completeGoogleSetup,
    required this.googleConsentLabel,
    required this.useEmailPasswordInstead,
    required this.errorRequiredField,
    required this.errorInvalidEmail,
    required this.errorInvalidIdentifier,
    required this.errorNameTooShort,
    required this.errorPasswordTooShort,
    required this.errorPasswordTooShortStrong,
    required this.errorPasswordMismatch,
    required this.errorInvalidOtp,
    required this.errorInvalidPhone,
    required this.errorInvalidRecoveryToken,
    required this.errorConsentRequired,
    required this.shellHomeTitle,
    required this.shellExploreTitle,
    required this.shellProjectsTitle,
    required this.navHome,
    required this.navExplore,
    required this.navMyProjects,
    required this.signOut,
  });

  final String appTitle;
  final String brandTagline;
  final String startSubtitle;
  final String getStarted;
  final String skipToWelcome;
  final String chooseLanguageTitle;
  final String chooseLanguageSubtitle;
  final String continueLabel;
  final String welcomeTitle;
  final String welcomeSubtitle;
  final String welcomeHighlightsTitle;
  final String welcomeHighlightVerified;
  final String welcomeHighlightMilestones;
  final String welcomeHighlightBoq;
  final String exploreContractors;
  final String signIn;
  final String createAccount;
  final String languageButtonLabel;
  final String authLoginTitle;
  final String authLoginSubtitle;
  final String authRegisterTitle;
  final String authRegisterSubtitle;
  final String authOtpTitle;
  final String authOtpSubtitle;
  final String authRecoveryTitle;
  final String authRecoverySubtitle;
  final String authResetPasswordTitle;
  final String authResetPasswordSubtitle;
  final String authGoogleOnboardingTitle;
  final String authGoogleOnboardingSubtitle;
  final String emailOrMobileLabel;
  final String emailOrMobileHint;
  final String fullNameLabel;
  final String fullNameHint;
  final String emailLabel;
  final String emailHint;
  final String phoneOptionalLabel;
  final String phoneHint;
  final String passwordLabel;
  final String createPasswordLabel;
  final String confirmPasswordLabel;
  final String forgotPassword;
  final String continueWithGoogle;
  final String orDivider;
  final String noAccountPrompt;
  final String alreadyHaveAccountPrompt;
  final String createAccountAndSendOtp;
  final String otpCodeLabel;
  final String otpSentTo;
  final String verifyAndContinue;
  final String resendCode;
  final String resendInSeconds;
  final String backToRegister;
  final String sendRecoveryCode;
  final String recoveryTokenLabel;
  final String recoveryTokenHint;
  final String newPasswordLabel;
  final String completePasswordReset;
  final String haveRecoveryTokenCta;
  final String requestNewRecoveryTokenCta;
  final String backToSignIn;
  final String completeGoogleSetup;
  final String googleConsentLabel;
  final String useEmailPasswordInstead;
  final String errorRequiredField;
  final String errorInvalidEmail;
  final String errorInvalidIdentifier;
  final String errorNameTooShort;
  final String errorPasswordTooShort;
  final String errorPasswordTooShortStrong;
  final String errorPasswordMismatch;
  final String errorInvalidOtp;
  final String errorInvalidPhone;
  final String errorInvalidRecoveryToken;
  final String errorConsentRequired;
  final String shellHomeTitle;
  final String shellExploreTitle;
  final String shellProjectsTitle;
  final String navHome;
  final String navExplore;
  final String navMyProjects;
  final String signOut;

  static AppStrings of(String localeCode) {
    return switch (AppLocale.fromCode(localeCode)) {
      AppLocale.ta => _ta,
      AppLocale.si => _si,
      AppLocale.en => _en,
    };
  }

  static const AppStrings _en = AppStrings._(
    appTitle: 'BuildZync Owner',
    brandTagline: 'Plan. Build. Stay in control.',
    startSubtitle:
        'Verified CIDA contractors, structured tenders, and transparent milestone control for your build.',
    getStarted: 'Get Started',
    skipToWelcome: 'Skip to Welcome',
    chooseLanguageTitle: 'Choose Your Language',
    chooseLanguageSubtitle:
        'Select your preferred language. You can switch anytime in Account Settings.',
    continueLabel: 'Continue',
    welcomeTitle: 'Build with clarity from brief to handover',
    welcomeSubtitle:
        'Browse CIDA-verified residential contractors right away, or sign in to create projects, compare BOQs, and approve milestones.',
    welcomeHighlightsTitle: 'Why Project Owners trust BuildZync',
    welcomeHighlightVerified:
        'CIDA-verified contractors & transparent public portfolios',
    welcomeHighlightMilestones:
        'Published site photos, task acceptance & LKR milestone claims',
    welcomeHighlightBoq:
        'Side-by-side itemized BOQ comparison & dual-party agreement',
    exploreContractors: 'Explore Contractors',
    signIn: 'Sign In',
    createAccount: 'Create an account',
    languageButtonLabel: 'Language',
    authLoginTitle: 'Owner Sign In',
    authLoginSubtitle:
        'Access your project workspace, tenders, approvals, and payment records.',
    authRegisterTitle: 'Create Owner Account',
    authRegisterSubtitle:
        'Register as a Project Owner to launch tenders and manage active builds.',
    authOtpTitle: 'Verify Your Email',
    authOtpSubtitle:
        'Enter the 6-digit verification code sent to confirm your email address.',
    authRecoveryTitle: 'Reset Password',
    authRecoverySubtitle:
        'Enter your registered email address to receive a password recovery token.',
    authResetPasswordTitle: 'Complete Password Reset',
    authResetPasswordSubtitle:
        'Enter your recovery token and choose a new password (at least 8 characters).',
    authGoogleOnboardingTitle: 'Complete Owner Setup',
    authGoogleOnboardingSubtitle:
        'Confirm your Project Owner profile details to finish Google sign-in.',
    emailOrMobileLabel: 'Email or Mobile Number *',
    emailOrMobileHint: 'owner@example.lk or 0771234567',
    fullNameLabel: 'Full Name *',
    fullNameHint: 'Kasun Perera',
    emailLabel: 'Email Address *',
    emailHint: 'kasun@example.lk',
    phoneOptionalLabel: 'Mobile Number (Optional)',
    phoneHint: '+94 77 123 4567',
    passwordLabel: 'Password *',
    createPasswordLabel: 'Create Password *',
    confirmPasswordLabel: 'Confirm Password *',
    forgotPassword: 'Forgot Password?',
    continueWithGoogle: 'Continue with Google',
    orDivider: 'or',
    noAccountPrompt: 'New to BuildZync? ',
    alreadyHaveAccountPrompt: 'Already have an account? ',
    createAccountAndSendOtp: 'Create Account & Send OTP',
    otpCodeLabel: '6-Digit Verification Code *',
    otpSentTo: 'Code sent to',
    verifyAndContinue: 'Verify & Continue',
    resendCode: 'Resend Code',
    resendInSeconds: 'Resend available in',
    backToRegister: 'Edit registration details',
    sendRecoveryCode: 'Send Recovery Code',
    recoveryTokenLabel: 'Recovery Token *',
    recoveryTokenHint: 'Paste your recovery token',
    newPasswordLabel: 'New Password *',
    completePasswordReset: 'Reset Password',
    haveRecoveryTokenCta: 'Already have a recovery token? Reset password',
    requestNewRecoveryTokenCta: 'Request a new recovery token',
    backToSignIn: 'Back to Sign In',
    completeGoogleSetup: 'Complete Owner Setup',
    googleConsentLabel:
        'I agree to the BuildZync Project Owner Terms & Privacy Policy.',
    useEmailPasswordInstead: 'Use Email & Password instead',
    errorRequiredField: 'This field is required.',
    errorInvalidEmail: 'Enter a valid email address.',
    errorInvalidIdentifier: 'Enter a valid email address or mobile number.',
    errorNameTooShort: 'Enter your full name (at least 2 characters).',
    errorPasswordTooShort: 'Password must be at least 6 characters.',
    errorPasswordTooShortStrong: 'Password must be at least 8 characters.',
    errorPasswordMismatch: 'Passwords do not match.',
    errorInvalidOtp: 'Enter the 6-digit numeric verification code.',
    errorInvalidPhone: 'Enter a valid phone number (9 to 15 digits).',
    errorInvalidRecoveryToken:
        'Enter a valid recovery token (at least 6 characters).',
    errorConsentRequired: 'Please accept the Owner terms to continue.',
    shellHomeTitle: 'BuildZync Owner',
    shellExploreTitle: 'Explore Contractors',
    shellProjectsTitle: 'My Projects',
    navHome: 'Home',
    navExplore: 'Explore',
    navMyProjects: 'My Projects',
    signOut: 'Sign Out',
  );

  static const AppStrings _ta = AppStrings._(
    appTitle: 'BuildZync உரிமையாளர்',
    brandTagline: 'திட்டமிடுங்கள். கட்டுங்கள். கட்டுப்பாட்டில் இருங்கள்.',
    startSubtitle:
        'சரிபார்க்கப்பட்ட CIDA ஒப்பந்தக்காரர்கள், ஒப்பந்தப் புள்ளிகள் மற்றும் தெளிவான மைல்கல் கண்காணிப்பு.',
    getStarted: 'தொடங்குங்கள்',
    skipToWelcome: 'வரவேற்பு பக்கத்திற்கு செல்லவும்',
    chooseLanguageTitle: 'உங்கள் மொழியைத் தேர்ந்தெடுக்கவும்',
    chooseLanguageSubtitle:
        'உங்கள் விருப்ப மொழியைத் தேர்வுசெய்யவும். அமைப்புகளில் எப்போது வேண்டுமானாலும் மாற்றலாம்.',
    continueLabel: 'தொடரவும்',
    welcomeTitle: 'திட்டம் முதல் ஒப்படைப்பு வரை தெளிவுடன் கட்டுங்கள்',
    welcomeSubtitle:
        'CIDA சான்றளிக்கப்பட்ட ஒப்பந்தக்காரர்களைப் பார்வையிடுங்கள், அல்லது திட்டங்களைத் தொடங்க உள்நுழையுங்கள்.',
    welcomeHighlightsTitle: 'BuildZync-இன் சிறப்பம்சங்கள்',
    welcomeHighlightVerified:
        'CIDA சரிபார்க்கப்பட்ட ஒப்பந்தக்காரர்கள் மற்றும் செயல்பாட்டு விவரங்கள்',
    welcomeHighlightMilestones:
        'தளப் புகைப்படங்கள், பணி ஏற்பு மற்றும் LKR கட்டண கோரிக்கைகள்',
    welcomeHighlightBoq:
        'BOQ ஒப்பீடுகள் மற்றும் இரு தரப்பு ஒப்பந்த உறுதிப்படுத்தல்',
    exploreContractors: 'ஒப்பந்தக்காரர்களைப் பார்க்கவும்',
    signIn: 'உள்நுழையவும்',
    createAccount: 'புதிய கணக்கை உருவாக்கவும்',
    languageButtonLabel: 'மொழி',
    authLoginTitle: 'உரிமையாளர் உள்நுழைவு',
    authLoginSubtitle:
        'உங்கள் திட்டங்கள், ஒப்பந்தங்கள் மற்றும் கட்டண விவரங்களை அணுகவும்.',
    authRegisterTitle: 'உரிமையாளர் கணக்கு உருவாக்கம்',
    authRegisterSubtitle:
        'புதிய திட்டங்களைத் தொடங்க திட்ட உரிமையாளராகப் பதிவு செய்யுங்கள்.',
    authOtpTitle: 'மின்னஞ்சலை உறுதிப்படுத்தவும்',
    authOtpSubtitle:
        'உங்கள் மின்னஞ்சலுக்கு அனுப்பப்பட்ட 6 இலக்க குறியீட்டை உள்ளிடவும்.',
    authRecoveryTitle: 'கடவுச்சொல்லை மீட்டமைக்கவும்',
    authRecoverySubtitle:
        'மீட்டமைப்பு டோக்கனைப் பெற உங்கள் பதிவுசெய்யப்பட்ட மின்னஞ்சல் முகவரியை உள்ளிடவும்.',
    authResetPasswordTitle: 'புதிய கடவுச்சொல்லை அமைக்கவும்',
    authResetPasswordSubtitle:
        'உங்கள் மீட்டமைப்பு டோக்கனை உள்ளிட்டு குறைந்தது 8 எழுத்துகள் கொண்ட புதிய கடவுச்சொல்லை உருவாக்கவும்.',
    authGoogleOnboardingTitle: 'உரிமையாளர் விவரங்களை பூர்த்தி செய்யவும்',
    authGoogleOnboardingSubtitle:
        'Google உள்நுழைவை முடிக்க உங்கள் உரிமையாளர் விவரங்களை உறுதிப்படுத்தவும்.',
    emailOrMobileLabel: 'மின்னஞ்சல் அல்லது தொலைபேசி எண் *',
    emailOrMobileHint: 'owner@example.lk அல்லது 0771234567',
    fullNameLabel: 'முழுப் பெயர் *',
    fullNameHint: 'கசுன் பெரேரா',
    emailLabel: 'மின்னஞ்சல் முகவரி *',
    emailHint: 'kasun@example.lk',
    phoneOptionalLabel: 'தொலைபேசி எண் (விருப்பத்தேர்வு)',
    phoneHint: '+94 77 123 4567',
    passwordLabel: 'கடவுச்சொல் *',
    createPasswordLabel: 'கடவுச்சொல்லை உருவாக்கவும் *',
    confirmPasswordLabel: 'கடவுச்சொல்லை உறுதிப்படுத்தவும் *',
    forgotPassword: 'கடவுச்சொல்லை மறந்துவிட்டீர்களா?',
    continueWithGoogle: 'Google மூலம் தொடரவும்',
    orDivider: 'அல்லது',
    noAccountPrompt: 'புதிய பயனரா? ',
    alreadyHaveAccountPrompt: 'ஏற்கனவே கணக்கு உள்ளதா? ',
    createAccountAndSendOtp: 'கணக்கை உருவாக்கி OTP அனுப்பவும்',
    otpCodeLabel: '6 இலக்க OTP குறியீடு *',
    otpSentTo: 'குறியீடு அனுப்பப்பட்டது',
    verifyAndContinue: 'சரிபார்த்து தொடரவும்',
    resendCode: 'குறியீட்டை மீண்டும் அனுப்பவும்',
    resendInSeconds: 'மீண்டும் அனுப்ப காத்திருக்கவும்',
    backToRegister: 'பதிவு விவரங்களை மாற்றவும்',
    sendRecoveryCode: 'மீட்டமைப்பு குறியீட்டை அனுப்பவும்',
    recoveryTokenLabel: 'மீட்டமைப்பு டோக்கன் *',
    recoveryTokenHint: 'உங்கள் மீட்டமைப்பு டோக்கனை உள்ளிடவும்',
    newPasswordLabel: 'புதிய கடவுச்சொல் *',
    completePasswordReset: 'கடவுச்சொல்லை மீட்டமைக்கவும்',
    haveRecoveryTokenCta: 'ஏற்கனவே டோக்கன் உள்ளதா? கடவுச்சொல்லை மாற்றவும்',
    requestNewRecoveryTokenCta: 'புதிய மீட்டமைப்பு டோக்கனைப் பெறவும்',
    backToSignIn: 'உள்நுழைவுக்குத் திரும்பவும்',
    completeGoogleSetup: 'அமைப்பை முடிக்கவும்',
    googleConsentLabel:
        'BuildZync உரிமையாளர் விதிமுறைகள் மற்றும் தனியுரிமைக் கொள்கையை ஏற்கிறேன்.',
    useEmailPasswordInstead: 'மின்னஞ்சல் & கடவுச்சொல் மூலம் உள்நுழையவும்',
    errorRequiredField: 'இந்த தகவல் அவசியம்.',
    errorInvalidEmail: 'சரியான மின்னஞ்சல் முகவரியை உள்ளிடவும்.',
    errorInvalidIdentifier: 'சரியான மின்னஞ்சல் அல்லது தொலைபேசி எண்ணை உள்ளிடவும்.',
    errorNameTooShort: 'குறைந்தது 2 எழுத்துகள் கொண்ட முழுப் பெயரை உள்ளிடவும்.',
    errorPasswordTooShort: 'கடவுச்சொல் குறைந்தது 6 எழுத்துகள் இருக்க வேண்டும்.',
    errorPasswordTooShortStrong:
        'கடவுச்சொல் குறைந்தது 8 எழுத்துகள் இருக்க வேண்டும்.',
    errorPasswordMismatch: 'கடவுச்சொற்கள் பொருந்தவில்லை.',
    errorInvalidOtp: '6 இலக்க எண் குறியீட்டை உள்ளிடவும்.',
    errorInvalidPhone: 'சரியான தொலைபேசி எண்ணை உள்ளிடவும் (9-15 இலக்கங்கள்).',
    errorInvalidRecoveryToken:
        'சரியான மீட்டமைப்பு டோக்கனை உள்ளிடவும் (குறைந்தது 6 எழுத்துகள்).',
    errorConsentRequired: 'தொடர விதிமுறைகளை ஏற்கவும்.',
    shellHomeTitle: 'BuildZync முகப்பு',
    shellExploreTitle: 'ஒப்பந்தக்காரர்கள்',
    shellProjectsTitle: 'என் திட்டங்கள்',
    navHome: 'முகப்பு',
    navExplore: 'தேடுக',
    navMyProjects: 'திட்டங்கள்',
    signOut: 'வெளியேறு',
  );

  static const AppStrings _si = AppStrings._(
    appTitle: 'BuildZync හිමිකරු',
    brandTagline: 'සැලසුම් කරන්න. ගොඩනගන්න. පාලනය තබාගන්න.',
    startSubtitle:
        'තහවුරු කළ CIDA කොන්ත්‍රාත්කරුවන්, විධිමත් ටෙන්ඩර් සහ විනිවිද පෙනෙන අදියර පාලනය.',
    getStarted: 'ආරම්භ කරන්න',
    skipToWelcome: 'පිළිගැනීමේ පිටුවට යන්න',
    chooseLanguageTitle: 'ඔබේ භාෂාව තෝරන්න',
    chooseLanguageSubtitle:
        'ඔබ කැමති භාෂාව තෝරන්න. ගිණුම් සැකසුම් වලින් ඕනෑම වේලාවක මාරු කළ හැක.',
    continueLabel: 'ඉදිරියට යන්න',
    welcomeTitle: 'මුල් සැලසුමේ සිට භාරදීම දක්වා විශ්වාසයෙන් ගොඩනගන්න',
    welcomeSubtitle:
        'CIDA තහවුරු කළ කොන්ත්‍රාත්කරුවන් පරීක්ෂා කරන්න, නැතහොත් ව්‍යාපෘති කළමනාකරණයට පිවිසෙන්න.',
    welcomeHighlightsTitle: 'BuildZync හි විශේෂත්වය',
    welcomeHighlightVerified:
        'CIDA තහවුරු කළ කොන්ත්‍රාත්කරුවන් සහ විනිවිද පෙනෙන පැතිකඩ',
    welcomeHighlightMilestones:
        'වැඩබිම් ඡායාරූප, කාර්ය අනුමැතිය සහ LKR ගෙවීම් ඉල්ලීම්',
    welcomeHighlightBoq:
        'BOQ මිල ගණන් සැසඳීම සහ ද්විපාර්ශ්වික ගිවිසුම් තහවුරු කිරීම',
    exploreContractors: 'කොන්ත්‍රාත්කරුවන් බලන්න',
    signIn: 'පිවිසෙන්න',
    createAccount: 'නව ගිණුමක් සාදන්න',
    languageButtonLabel: 'භාෂාව',
    authLoginTitle: 'හිමිකරු පිවිසුම',
    authLoginSubtitle:
        'ඔබේ ව්‍යාපෘති, ටෙන්ඩර්, අනුමැති සහ ගෙවීම් වාර්තා වෙත පිවිසෙන්න.',
    authRegisterTitle: 'හිමිකරු ගිණුමක් සාදන්න',
    authRegisterSubtitle:
        'නව ව්‍යාපෘති ආරම්භ කිරීමට ව්‍යාපෘති හිමිකරුවෙකු ලෙස ලියාපදිංචි වන්න.',
    authOtpTitle: 'විද්‍යුත් තැපෑල තහවුරු කරන්න',
    authOtpSubtitle:
        'ඔබේ විද්‍යුත් තැපෑලට එවූ ඉලක්කම් 6 කේතය ඇතුළත් කරන්න.',
    authRecoveryTitle: 'මුරපදය යළි සකසන්න',
    authRecoverySubtitle:
        'ප්‍රතිසාධන ටෝකනයක් ලබා ගැනීමට ඔබේ ලියාපදිංචි විද්‍යුත් තැපැල් ලිපිනය ඇතුළත් කරන්න.',
    authResetPasswordTitle: 'මුරපදය යළි සැකසීම අවසන් කරන්න',
    authResetPasswordSubtitle:
        'ඔබේ ප්‍රතිසාධන ටෝකනය ඇතුළත් කර අවම වශයෙන් අක්ෂර 8 ක නව මුරපදයක් තෝරන්න.',
    authGoogleOnboardingTitle: 'හිමිකරු සැකසුම සම්පූර්ණ කරන්න',
    authGoogleOnboardingSubtitle:
        'Google පිවිසුම අවසන් කිරීමට ඔබේ හිමිකරු විස්තර තහවුරු කරන්න.',
    emailOrMobileLabel: 'විද්‍යුත් තැපෑල හෝ ජංගම අංකය *',
    emailOrMobileHint: 'owner@example.lk හෝ 0771234567',
    fullNameLabel: 'සම්පූර්ණ නම *',
    fullNameHint: 'කසුන් පෙරේරා',
    emailLabel: 'විද්‍යුත් තැපැල් ලිපිනය *',
    emailHint: 'kasun@example.lk',
    phoneOptionalLabel: 'ජංගම දුරකථන අංකය (විකල්ප)',
    phoneHint: '+94 77 123 4567',
    passwordLabel: 'මුරපදය *',
    createPasswordLabel: 'මුරපදයක් සාදන්න *',
    confirmPasswordLabel: 'මුරපදය තහවුරු කරන්න *',
    forgotPassword: 'මුරපදය අමතකද?',
    continueWithGoogle: 'Google සමඟ ඉදිරියට යන්න',
    orDivider: 'හෝ',
    noAccountPrompt: 'BuildZync සඳහා නවද? ',
    alreadyHaveAccountPrompt: 'දැනටමත් ගිණුමක් තිබේද? ',
    createAccountAndSendOtp: 'ගිණුම සාදා OTP එවන්න',
    otpCodeLabel: 'ඉලක්කම් 6 සත්‍යාපන කේතය *',
    otpSentTo: 'කේතය යවන ලදී',
    verifyAndContinue: 'තහවුරු කර ඉදිරියට යන්න',
    resendCode: 'කේතය නැවත එවන්න',
    resendInSeconds: 'නැවත එවීමට තත්පර',
    backToRegister: 'ලියාපදිංචි විස්තර වෙනස් කරන්න',
    sendRecoveryCode: 'ප්‍රතිසාධන කේතය එවන්න',
    recoveryTokenLabel: 'ප්‍රතිසාධන ටෝකනය *',
    recoveryTokenHint: 'ඔබේ ප්‍රතිසාධන ටෝකනය අලවන්න',
    newPasswordLabel: 'නව මුරපදය *',
    completePasswordReset: 'මුරපදය යළි සකසන්න',
    haveRecoveryTokenCta: 'දැනටමත් ටෝකනයක් තිබේද? මුරපදය යළි සකසන්න',
    requestNewRecoveryTokenCta: 'නව ප්‍රතිසාධන ටෝකනයක් ඉල්ලන්න',
    backToSignIn: 'පිවිසුම වෙත ආපසු යන්න',
    completeGoogleSetup: 'හිමිකරු සැකසුම අවසන් කරන්න',
    googleConsentLabel:
        'මම BuildZync ව්‍යාපෘති හිමිකරු නියමයන් සහ රහස්‍යතා ප්‍රතිපත්තියට එකඟ වෙමි.',
    useEmailPasswordInstead: 'විද්‍යුත් තැපෑල සහ මුරපදය භාවිතා කරන්න',
    errorRequiredField: 'මෙම ක්ෂේත්‍රය අත්‍යවශ්‍ය වේ.',
    errorInvalidEmail: 'වලංගු විද්‍යුත් තැපැල් ලිපිනයක් ඇතුළත් කරන්න.',
    errorInvalidIdentifier:
        'වලංගු විද්‍යුත් තැපෑලක් හෝ දුරකථන අංකයක් ඇතුළත් කරන්න.',
    errorNameTooShort: 'අවම වශයෙන් අක්ෂර 2 ක සම්පූර්ණ නමක් ඇතුළත් කරන්න.',
    errorPasswordTooShort: 'මුරපදය අවම වශයෙන් අක්ෂර 6 ක් විය යුතුය.',
    errorPasswordTooShortStrong:
        'මුරපදය අවම වශයෙන් අක්ෂර 8 ක් විය යුතුය.',
    errorPasswordMismatch: 'මුරපද නොගැලපේ.',
    errorInvalidOtp: 'ඉලක්කම් 6 ක සත්‍යාපන කේතය ඇතුළත් කරන්න.',
    errorInvalidPhone: 'වලංගු දුරකථන අංකයක් ඇතුළත් කරන්න (ඉලක්කම් 9–15).',
    errorInvalidRecoveryToken:
        'වලංගු ප්‍රතිසාධන ටෝකනයක් ඇතුළත් කරන්න (අවම වශයෙන් අක්ෂර 6).',
    errorConsentRequired: 'ඉදිරියට යාමට නියමයන් පිළිගන්න.',
    shellHomeTitle: 'BuildZync හිමිකරු',
    shellExploreTitle: 'කොන්ත්‍රාත්කරුවන්',
    shellProjectsTitle: 'මගේ ව්‍යාපෘති',
    navHome: 'මුල් පිටුව',
    navExplore: 'සොයන්න',
    navMyProjects: 'ව්‍යාපෘති',
    signOut: 'ඉවත් වන්න',
  );
}
