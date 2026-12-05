import 'package:buildzync_owner/app/app.dart';
import 'package:buildzync_owner/app/app_routes.dart';
import 'package:buildzync_owner/app/router.dart';
import 'package:buildzync_owner/core/state/session_provider.dart';
import 'package:buildzync_owner/core/storage/locale_storage.dart';
import 'package:buildzync_owner/core/storage/secure_token_storage.dart';
import 'package:buildzync_owner/core/storage/token_storage.dart';
import 'package:buildzync_owner/data/repositories/in_memory_account_repository.dart';
import 'package:buildzync_owner/data/repositories/in_memory_agreement_repository.dart';
import 'package:buildzync_owner/data/repositories/in_memory_approval_repository.dart';
import 'package:buildzync_owner/data/repositories/in_memory_contractor_repository.dart';
import 'package:buildzync_owner/data/repositories/in_memory_document_repository.dart';
import 'package:buildzync_owner/data/repositories/in_memory_file_upload_service.dart';
import 'package:buildzync_owner/data/repositories/in_memory_finance_repository.dart';
import 'package:buildzync_owner/data/repositories/in_memory_handover_repository.dart';
import 'package:buildzync_owner/data/repositories/in_memory_message_repository.dart';
import 'package:buildzync_owner/data/repositories/in_memory_milestone_repository.dart';
import 'package:buildzync_owner/data/repositories/in_memory_notification_repository.dart';
import 'package:buildzync_owner/data/repositories/in_memory_owner_ai_service.dart';
import 'package:buildzync_owner/data/repositories/in_memory_owner_store.dart';
import 'package:buildzync_owner/data/repositories/in_memory_project_repository.dart';
import 'package:buildzync_owner/data/repositories/in_memory_quotation_repository.dart';
import 'package:buildzync_owner/data/repositories/in_memory_review_repository.dart';
import 'package:buildzync_owner/data/repositories/in_memory_tender_repository.dart';
import 'package:buildzync_owner/data/repositories/in_memory_variation_repository.dart';
import 'package:buildzync_owner/data/repositories/in_memory_workspace_repository.dart';
import 'package:buildzync_owner/data/repositories/repository_providers.dart';
import 'package:buildzync_owner/features/auth/application/auth_notifier.dart';
import 'package:buildzync_owner/features/auth/application/auth_state.dart';
import 'package:buildzync_owner/features/auth/data/auth_repository_provider.dart';
import 'package:buildzync_owner/features/auth/data/stub_auth_repository.dart';
import 'package:buildzync_owner/features/auth/domain/auth_validators.dart';
import 'package:buildzync_owner/features/dashboard/presentation/home_screen.dart';
import 'package:buildzync_owner/features/discovery/presentation/contractor_directory_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

final class _InMemoryTokenStorage implements TokenStorage {
  String? accessToken;
  String? refreshToken;

  @override
  Future<void> clearTokens() async {
    accessToken = null;
    refreshToken = null;
  }

  @override
  Future<String?> readAccessToken() async => accessToken;

  @override
  Future<String?> readRefreshToken() async => refreshToken;

  @override
  Future<void> saveTokens({
    required String accessToken,
    String? refreshToken,
  }) async {
    this.accessToken = accessToken;
    this.refreshToken = refreshToken;
  }
}

final class _InMemoryLocaleStorage implements LocaleStorage {
  String? localeCode;

  @override
  Future<String?> readLocaleCode() async => localeCode;

  @override
  Future<void> saveLocaleCode(String code) async {
    localeCode = code;
  }
}

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

ProviderScope _buildTestApp({
  required _InMemoryTokenStorage tokenStorage,
  required _InMemoryLocaleStorage localeStorage,
}) {
  final store = InMemoryOwnerStore();
  return ProviderScope(
    overrides: [
      inMemoryOwnerStoreProvider.overrideWithValue(store),
      tokenStorageProvider.overrideWithValue(tokenStorage),
      localeStorageProvider.overrideWithValue(localeStorage),
      authRepositoryProvider.overrideWithValue(
        StubAuthRepository(simulatedLatency: Duration.zero),
      ),
      projectRepositoryProvider.overrideWithValue(InMemoryProjectRepository(store)),
      contractorRepositoryProvider.overrideWithValue(InMemoryContractorRepository(store)),
      tenderRepositoryProvider.overrideWithValue(InMemoryTenderRepository(store)),
      quotationRepositoryProvider.overrideWithValue(InMemoryQuotationRepository(store)),
      agreementRepositoryProvider.overrideWithValue(InMemoryAgreementRepository(store)),
      workspaceRepositoryProvider.overrideWithValue(InMemoryWorkspaceRepository(store)),
      milestoneRepositoryProvider.overrideWithValue(InMemoryMilestoneRepository(store)),
      financeRepositoryProvider.overrideWithValue(InMemoryFinanceRepository(store)),
      documentRepositoryProvider.overrideWithValue(InMemoryDocumentRepository(store)),
      variationRepositoryProvider.overrideWithValue(InMemoryVariationRepository(store)),
      approvalRepositoryProvider.overrideWithValue(InMemoryApprovalRepository(store)),
      handoverRepositoryProvider.overrideWithValue(InMemoryHandoverRepository(store)),
      messageRepositoryProvider.overrideWithValue(InMemoryMessageRepository(store)),
      notificationRepositoryProvider.overrideWithValue(InMemoryNotificationRepository(store)),
      accountRepositoryProvider.overrideWithValue(InMemoryAccountRepository(store)),
      ownerAiServiceProvider.overrideWithValue(InMemoryOwnerAiService(store)),
      fileUploadServiceProvider.overrideWithValue(InMemoryFileUploadService(store)),
      reviewRepositoryProvider.overrideWithValue(InMemoryReviewRepository(store)),
    ],
    child: const BuildZyncOwnerApp(),
  );
}

void main() {
  group('AuthValidators', () {
    test('validates login identifier, email, password, confirm, and OTP', () {
      expect(
        AuthValidators.validateLoginIdentifier(''),
        AuthValidationError.requiredField,
      );
      expect(
        AuthValidators.validateLoginIdentifier('not-valid'),
        AuthValidationError.invalidIdentifier,
      );
      expect(AuthValidators.validateLoginIdentifier('owner@buildzync.lk'), null);
      expect(AuthValidators.validateLoginIdentifier('0771234567'), null);

      expect(
        AuthValidators.validateEmail('bad-email'),
        AuthValidationError.invalidEmail,
      );
      expect(AuthValidators.validateEmail('owner@buildzync.lk'), null);

      expect(
        AuthValidators.validatePassword('12345', requireStrong: false),
        AuthValidationError.passwordTooShort,
      );
      expect(
        AuthValidators.validatePassword('1234567', requireStrong: true),
        AuthValidationError.passwordTooShortStrong,
      );
      expect(
        AuthValidators.validateConfirmPassword('abc12345', 'xyz12345'),
        AuthValidationError.passwordMismatch,
      );
      expect(
        AuthValidators.validateOtp('123'),
        AuthValidationError.invalidOtp,
      );
      expect(AuthValidators.validateOtp('123456'), null);

      expect(
        AuthValidators.validateRecoveryToken(''),
        AuthValidationError.requiredField,
      );
      expect(
        AuthValidators.validateRecoveryToken('abc'),
        AuthValidationError.invalidRecoveryToken,
      );
      expect(AuthValidators.validateRecoveryToken('rec_tok_123456'), null);
    });
  });

  group('Onboarding, Localization, Auth & Route Guards', () {
    testWidgets(
      'Start -> Language (EN/TA/SI) -> Welcome -> Guest Explore flow',
      (tester) async {
        final tokenStorage = _InMemoryTokenStorage();
        final localeStorage = _InMemoryLocaleStorage();

        await tester.pumpWidget(
          _buildTestApp(
            tokenStorage: tokenStorage,
            localeStorage: localeStorage,
          ),
        );
        await tester.pumpAndSettle();

        // StartScreen
        expect(find.byKey(const Key('start_get_started_button')), findsOneWidget);
        await _tapVisible(tester, find.byKey(const Key('start_get_started_button')));

        // LanguageSelectionScreen: switch to Tamil, Sinhala, then English
        await _tapVisible(tester, find.byKey(const Key('language_option_ta')));
        expect(localeStorage.localeCode, 'ta');
        expect(find.text('உங்கள் மொழியைத் தேர்ந்தெடுக்கவும்'), findsOneWidget);

        await _tapVisible(tester, find.byKey(const Key('language_option_si')));
        expect(localeStorage.localeCode, 'si');
        expect(find.text('ඔබේ භාෂාව තෝරන්න'), findsOneWidget);

        await _tapVisible(tester, find.byKey(const Key('language_option_en')));
        expect(localeStorage.localeCode, 'en');

        await _tapVisible(tester, find.byKey(const Key('language_continue_button')));

        // WelcomeScreen -> Explore Contractors (Guest mode)
        expect(find.byKey(const Key('welcome_explore_button')), findsOneWidget);
        await _tapVisible(tester, find.byKey(const Key('welcome_explore_button')));

        expect(find.byType(ContractorDirectoryScreen), findsOneWidget);
        expect(find.byKey(const Key('directory_search_field')), findsOneWidget);
      },
    );

    testWidgets(
      'Unauthenticated access to /home redirects to /auth?mode=login&from=%2Fhome and replays /home after sign-in',
      (tester) async {
        final tokenStorage = _InMemoryTokenStorage();
        final localeStorage = _InMemoryLocaleStorage();

        await tester.pumpWidget(
          _buildTestApp(
            tokenStorage: tokenStorage,
            localeStorage: localeStorage,
          ),
        );
        await tester.pumpAndSettle();

        final container = ProviderScope.containerOf(
          tester.element(find.byType(BuildZyncOwnerApp)),
        );
        final router = container.read(routerProvider);

        router.go(AppRoutes.home);
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('login_identifier_field')), findsOneWidget);

        // Trigger validation error on empty submit
        await tester.tap(find.byKey(const Key('login_submit_button')));
        await tester.pumpAndSettle();
        expect(find.text('This field is required.'), findsNWidgets(2));

        // Enter valid Owner credentials and submit
        await tester.enterText(
          find.byKey(const Key('login_identifier_field')),
          'owner@buildzync.lk',
        );
        await tester.enterText(
          find.byKey(const Key('login_password_field')),
          'OwnerPass123',
        );
        await tester.tap(find.byKey(const Key('login_submit_button')));
        await tester.pumpAndSettle();

        expect(tokenStorage.accessToken, isNotNull);
        expect(find.byType(HomeScreen), findsOneWidget);
        expect(find.byKey(const Key('home_create_project_button')), findsOneWidget);

        // Authenticated user visiting /welcome or /auth is redirected to /home
        router.go(AppRoutes.welcome);
        await tester.pumpAndSettle();
        expect(find.byType(HomeScreen), findsOneWidget);

        // Sign Out clears tokens and guards /home again
        await container.read(authNotifierProvider.notifier).signOut();
        await tester.pumpAndSettle();
        expect(tokenStorage.accessToken, isNull);
        expect(find.byKey(const Key('login_identifier_field')), findsOneWidget);
      },
    );

    testWidgets(
      'Registration -> OTP verification -> Home Dashboard & invalid OTP handling',
      (tester) async {
        final tokenStorage = _InMemoryTokenStorage();
        final localeStorage = _InMemoryLocaleStorage();

        await tester.pumpWidget(
          _buildTestApp(
            tokenStorage: tokenStorage,
            localeStorage: localeStorage,
          ),
        );
        await tester.pumpAndSettle();

        await _tapVisible(tester, find.byKey(const Key('start_skip_welcome_button')));
        await _tapVisible(tester, find.byKey(const Key('welcome_create_account_button')));

        await tester.enterText(
          find.byKey(const Key('register_name_field')),
          'Amaya Silva',
        );
        await tester.enterText(
          find.byKey(const Key('register_email_field')),
          'amaya@buildzync.lk',
        );
        await tester.enterText(
          find.byKey(const Key('register_password_field')),
          'StrongPass123',
        );
        await tester.enterText(
          find.byKey(const Key('register_confirm_password_field')),
          'Mismatch123',
        );
        await _tapVisible(tester, find.byKey(const Key('register_submit_button')));

        expect(find.text('Passwords do not match.'), findsOneWidget);

        await tester.enterText(
          find.byKey(const Key('register_confirm_password_field')),
          'StrongPass123',
        );
        await _tapVisible(tester, find.byKey(const Key('register_submit_button')));

        // Now in OTP mode
        expect(find.byKey(const Key('otp_code_field')), findsOneWidget);

        // Invalid OTP '000000' shows backend validation error
        await tester.enterText(
          find.byKey(const Key('otp_code_field')),
          '000000',
        );
        await _tapVisible(tester, find.byKey(const Key('otp_verify_button')));
        expect(find.byKey(const Key('auth_error_banner')), findsOneWidget);

        // Valid OTP completes registration and navigates to /home
        await tester.enterText(
          find.byKey(const Key('otp_code_field')),
          '123456',
        );
        await _tapVisible(tester, find.byKey(const Key('otp_verify_button')));

        expect(find.byType(HomeScreen), findsOneWidget);
        expect(tokenStorage.accessToken, isNotNull);
      },
    );

    testWidgets(
      'Password recovery & Google OIDC flows (role check, onboarding, conflict)',
      (tester) async {
        final tokenStorage = _InMemoryTokenStorage();
        final localeStorage = _InMemoryLocaleStorage();

        await tester.pumpWidget(
          _buildTestApp(
            tokenStorage: tokenStorage,
            localeStorage: localeStorage,
          ),
        );
        await tester.pumpAndSettle();

        final container = ProviderScope.containerOf(
          tester.element(find.byType(BuildZyncOwnerApp)),
        );
        final router = container.read(routerProvider);
        router.go(AppRoutes.authPath(mode: 'login'));
        await tester.pumpAndSettle();

        // Contractor PM login rejected by Owner role guard
        final nonOwnerSuccess = await container
            .read(authNotifierProvider.notifier)
            .signIn(email: 'contractor@buildzync.lk', password: 'Password123');
        await tester.pumpAndSettle();
        expect(nonOwnerSuccess, isFalse);
        expect(tokenStorage.accessToken, isNull);
        expect(find.byKey(const Key('auth_error_banner')), findsOneWidget);

        // Recovery mode: Step 1 (startRecovery) -> Step 2 (completeRecovery)
        await _tapVisible(
          tester,
          find.byKey(const Key('login_forgot_password_button')),
        );
        await tester.enterText(
          find.byKey(const Key('recovery_identifier_field')),
          'unknown@buildzync.lk',
        );
        await _tapVisible(
          tester,
          find.byKey(const Key('recovery_submit_button')),
        );
        expect(find.byKey(const Key('auth_info_banner')), findsOneWidget);
        expect(find.byKey(const Key('reset_token_field')), findsOneWidget);

        // Invalid token shows RFC 7807 / ApiException error banner
        await tester.enterText(
          find.byKey(const Key('reset_token_field')),
          'invalid',
        );
        await tester.enterText(
          find.byKey(const Key('reset_new_password_field')),
          'NewPass1234',
        );
        await tester.enterText(
          find.byKey(const Key('reset_confirm_password_field')),
          'NewPass1234',
        );
        await _tapVisible(
          tester,
          find.byKey(const Key('reset_submit_button')),
        );
        expect(find.byKey(const Key('auth_error_banner')), findsOneWidget);

        // Valid token resets password and returns to Sign In with info banner
        await tester.enterText(
          find.byKey(const Key('reset_token_field')),
          'valid_recovery_token_123',
        );
        await _tapVisible(
          tester,
          find.byKey(const Key('reset_submit_button')),
        );
        expect(find.byKey(const Key('auth_info_banner')), findsOneWidget);
        expect(find.byKey(const Key('login_identifier_field')), findsOneWidget);

        // Google account-link conflict state
        final conflictOk = await container
            .read(authNotifierProvider.notifier)
            .signInWithGoogle(simulatedProofToken: 'conflict_token');
        await tester.pumpAndSettle();
        expect(conflictOk, isFalse);
        expect(
          container.read(authNotifierProvider).status,
          AuthStatus.googleAccountLinkRequired,
        );
        expect(find.byKey(const Key('auth_error_banner')), findsOneWidget);

        // Google new-user onboarding flow
        final onboardPrompt = await container
            .read(authNotifierProvider.notifier)
            .signInWithGoogle(simulatedProofToken: 'new_user_token');
        await tester.pumpAndSettle();
        expect(onboardPrompt, isFalse);
        expect(
          container.read(authNotifierProvider).status,
          AuthStatus.googleOnboardingRequired,
        );
        expect(
          find.byKey(const Key('google_onboarding_name_field')),
          findsOneWidget,
        );

        await tester.enterText(
          find.byKey(const Key('google_onboarding_name_field')),
          'Amaya Silva',
        );
        await _tapVisible(
          tester,
          find.byKey(const Key('google_onboarding_consent_checkbox')),
        );
        await _tapVisible(
          tester,
          find.byKey(const Key('google_onboarding_submit_button')),
        );

        expect(find.byType(HomeScreen), findsOneWidget);
        expect(tokenStorage.accessToken, isNotNull);
        expect(container.read(sessionProvider).isAuthenticated, isTrue);
      },
    );
  });
}
