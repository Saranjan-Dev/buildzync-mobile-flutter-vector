import 'package:buildzync_owner/app/app.dart';
import 'package:buildzync_owner/app/app_routes.dart';
import 'package:buildzync_owner/app/router.dart';
import 'package:buildzync_owner/core/money/money.dart';
import 'package:buildzync_owner/core/state/session_provider.dart';
import 'package:buildzync_owner/core/storage/locale_storage.dart';
import 'package:buildzync_owner/core/storage/secure_token_storage.dart';
import 'package:buildzync_owner/core/storage/token_storage.dart';
import 'package:buildzync_owner/data/models/enums.dart';
import 'package:buildzync_owner/data/models/user_profile.dart';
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
import 'package:buildzync_owner/data/repositories/project_repository.dart';
import 'package:buildzync_owner/data/repositories/repository_providers.dart';
import 'package:buildzync_owner/data/repositories/tender_repository.dart';
import 'package:buildzync_owner/features/auth/data/auth_repository_provider.dart';
import 'package:buildzync_owner/features/auth/data/stub_auth_repository.dart';
import 'package:buildzync_owner/features/dashboard/presentation/home_screen.dart';
import 'package:buildzync_owner/features/discovery/presentation/contractor_directory_screen.dart';
import 'package:buildzync_owner/features/discovery/presentation/contractor_profile_screen.dart';
import 'package:buildzync_owner/features/projects/presentation/my_projects_screen.dart';
import 'package:buildzync_owner/features/quotations/presentation/quotation_detail_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

final class _TestTokenStorage implements TokenStorage {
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

final class _TestLocaleStorage implements LocaleStorage {
  String? localeCode = 'en';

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

ProviderScope _buildOwnerApp({
  required _TestTokenStorage tokenStorage,
  required _TestLocaleStorage localeStorage,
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
  group('FM-2 Repositories & Domain Invariants', () {
    test('Project draft validation, readiness & markTenderReady', () async {
      final store = InMemoryOwnerStore();
      final projectRepo = InMemoryProjectRepository(store);

      final created = await projectRepo.saveProjectBasicDraft(
        const ProjectBasicDraftInput(
          title: 'Malabe Modern Home',
          category: 'Residential',
          district: 'Colombo',
          privateSiteAddress: '14 Temple Road, Malabe',
          sizeDescription: '2,200 sq ft',
          scopeSummary: 'Full structural build and turnkey interior finishes.',
        ),
      );
      expect(created.status, ProjectStatus.draft);

      // Budget <= 0 and duration <= 0 must be rejected
      await expectLater(
        () => projectRepo.saveProjectFinanceDraft(
          ProjectFinanceDraftInput(
            projectId: created.id,
            ownerBudget: Money.zero(),
            isBudgetDisclosed: true,
            requestedStartDate: DateTime.utc(2027, 2, 1),
            requestedDurationMonths: 10,
          ),
        ),
        throwsArgumentError,
      );

      await expectLater(
        () => projectRepo.saveProjectFinanceDraft(
          ProjectFinanceDraftInput(
            projectId: created.id,
            ownerBudget: Money.fromMajorUnits(20000000),
            isBudgetDisclosed: true,
            requestedStartDate: DateTime.utc(2027, 2, 1),
            requestedDurationMonths: 0,
          ),
        ),
        throwsArgumentError,
      );

      final financed = await projectRepo.saveProjectFinanceDraft(
        ProjectFinanceDraftInput(
          projectId: created.id,
          ownerBudget: Money.fromMajorUnits(20000000),
          isBudgetDisclosed: false,
          requestedStartDate: DateTime.utc(2027, 2, 1),
          requestedDurationMonths: 10,
        ),
      );
      expect(financed.ownerBudget.wholeMajorUnits, BigInt.from(20000000));

      final readiness = await projectRepo.evaluateReadiness(created.id);
      expect(readiness.canProceedToTender, isTrue);

      final readyProject = await projectRepo.markTenderReady(created.id);
      expect(readyProject.status, ProjectStatus.tenderReady);
    });

    test(
      'Competitive tender enforces 2-3 contractors, addendum & cancellation',
      () async {
        final store = InMemoryOwnerStore();
        final tenderRepo = InMemoryTenderRepository(store);
        final projectRepo = InMemoryProjectRepository(store);

        await expectLater(
          () => tenderRepo.dispatchCompetitiveTender(
            const DispatchTenderRequest(
              projectId: 'proj_draft_03',
              contractorIds: ['org_apex'],
            ),
          ),
          throwsArgumentError,
        );

        await expectLater(
          () => tenderRepo.dispatchCompetitiveTender(
            const DispatchTenderRequest(
              projectId: 'proj_draft_03',
              contractorIds: [
                'org_apex',
                'org_ceylon',
                'org_serendib',
                'org_lanka_modern',
              ],
            ),
          ),
          throwsArgumentError,
        );

        final invitations = await tenderRepo.dispatchCompetitiveTender(
          const DispatchTenderRequest(
            projectId: 'proj_draft_03',
            contractorIds: ['org_apex', 'org_ceylon'],
          ),
        );
        expect(invitations.length, 2);

        final updatedProject = await projectRepo.getProjectById('proj_draft_03');
        expect(updatedProject?.status, ProjectStatus.tendering);

        final withAddendum = await tenderRepo.issueScopeAddendum(
          projectId: 'proj_draft_03',
          note: 'Updated roof slab thickness to 150mm.',
        );
        expect(withAddendum.first.scopeVersion, 2);
        expect(withAddendum.first.addenda.length, 1);

        final cancelled = await tenderRepo.cancelInvitation(
          invitationId: invitations.first.id,
          reason: 'Selecting another local firm',
        );
        expect(cancelled.status, InvitationStatus.cancelled);
      },
    );

    test(
      'Quotation accept transitions project to awarded (not active), plus revision & reject',
      () async {
        final store = InMemoryOwnerStore();
        final quotationRepo = InMemoryQuotationRepository(store);
        final projectRepo = InMemoryProjectRepository(store);

        // Unpriced line item stays null
        final apexQuote = await quotationRepo.getQuotationById('quote_apex_01');
        expect(apexQuote, isNotNull);
        expect(apexQuote!.hasUnpricedItems, isTrue);
        expect(apexQuote.lineItems.last.amount, isNull);

        // Request Revision
        final revisedReq = await quotationRepo.requestRevision(
          quotationId: 'quote_serendib_02',
          reason: 'Include solar inverter provisional sum.',
          ownerName: 'Kasun Perera',
        );
        expect(revisedReq.status, QuotationStatus.revisionRequested);
        expect(revisedReq.clarifications.last.message, contains('Revision Requested'));

        // Reject Quotation
        final rejected = await quotationRepo.rejectQuotation(
          projectId: 'proj_tender_02',
          quotationId: 'quote_serendib_02',
          reason: 'Above target budget.',
        );
        expect(rejected.status, QuotationStatus.rejected);

        // Accept Quotation -> selected + project awarded (NOT active)
        final accepted = await quotationRepo.acceptQuotation(
          projectId: 'proj_tender_02',
          quotationId: 'quote_apex_01',
        );
        expect(accepted.status, QuotationStatus.selected);

        final awardedProject = await projectRepo.getProjectById(
          'proj_tender_02',
        );
        expect(awardedProject?.status, ProjectStatus.awarded);
        expect(awardedProject?.awardedContractorId, 'org_apex');
      },
    );

    test('Contractor search & bookmark toggle', () async {
      final store = InMemoryOwnerStore();
      final repo = InMemoryContractorRepository(store);

      final eco = await repo.searchContractors(category: 'Eco Villas');
      expect(eco.isNotEmpty, isTrue);

      final ceylonBefore = await repo.getContractorById('org_ceylon');
      expect(ceylonBefore?.isSaved, isFalse);

      final toggled = await repo.toggleSaveContractor('org_ceylon');
      expect(toggled.isSaved, isTrue);
    });
  });

  group('FM-2 Screens & Navigation Flows', () {
    testWidgets(
      'Authenticated Owner sees HomeScreen KPIs, filters MyProjectsScreen, and inspects/revises QuotationDetailScreen',
      (tester) async {
        final tokenStorage = _TestTokenStorage();
        final localeStorage = _TestLocaleStorage();

        await tester.pumpWidget(
          _buildOwnerApp(
            tokenStorage: tokenStorage,
            localeStorage: localeStorage,
          ),
        );
        await tester.pumpAndSettle();

        final container = ProviderScope.containerOf(
          tester.element(find.byType(BuildZyncOwnerApp)),
        );
        container
            .read(sessionProvider.notifier)
            .setAuthenticatedUser(
              const UserProfile(
                id: 'usr_owner_1',
                name: 'Kasun Perera',
                email: 'kasun@buildzync.lk',
                phone: '+94771234567',
                isAuthenticated: true,
                isGuest: false,
              ),
            );

        final router = container.read(routerProvider);
        router.go(AppRoutes.home);
        await tester.pumpAndSettle();

        expect(find.byType(HomeScreen), findsOneWidget);
        expect(find.byKey(const Key('kpi_active_builds')), findsOneWidget);
        expect(find.byKey(const Key('kpi_open_tenders')), findsOneWidget);
        expect(find.textContaining('Welcome back, Kasun Perera'), findsOneWidget);

        // Navigate to My Projects tab and filter Draft
        router.go(AppRoutes.myProjects);
        await tester.pumpAndSettle();
        expect(find.byType(MyProjectsScreen), findsOneWidget);
        expect(
          find.byKey(const Key('project_card_proj_active_01')),
          findsOneWidget,
        );
        await _tapVisible(tester, find.byKey(const Key('projects_filter_draft')));
        expect(
          find.byKey(const Key('project_card_proj_draft_03')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('project_card_proj_active_01')),
          findsNothing,
        );

        // Open QuotationDetailScreen and verify Unpriced badge + Request Revision flow
        router.push(
          AppRoutes.quotationDetailPath('proj_tender_02', 'quote_apex_01'),
        );
        await tester.pumpAndSettle();
        expect(find.byType(QuotationDetailScreen), findsOneWidget);
        await tester.scrollUntilVisible(
          find.text('Unpriced'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('Unpriced'), findsOneWidget);

        await _tapVisible(
          tester,
          find.byKey(const Key('quotation_request_revision_button')),
        );
        await tester.enterText(
          find.byKey(const Key('revision_reason_field')),
          'Please price solar array provision.',
        );
        await _tapVisible(
          tester,
          find.byKey(const Key('revision_confirm_button')),
        );

        await tester.scrollUntilVisible(
          find.text('Revision Requested'),
          -200,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('Revision Requested'), findsOneWidget);
        await tester.scrollUntilVisible(
          find.textContaining('Please price solar array provision.'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        expect(
          find.textContaining('Please price solar array provision.'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'Guest explores ContractorDirectoryScreen, opens ContractorProfileScreen, and hits auth gate on Request Direct Quotation',
      (tester) async {
        final tokenStorage = _TestTokenStorage();
        final localeStorage = _TestLocaleStorage();

        await tester.pumpWidget(
          _buildOwnerApp(
            tokenStorage: tokenStorage,
            localeStorage: localeStorage,
          ),
        );
        await tester.pumpAndSettle();

        final container = ProviderScope.containerOf(
          tester.element(find.byType(BuildZyncOwnerApp)),
        );
        container.read(sessionProvider.notifier).enterGuestMode();

        final router = container.read(routerProvider);
        router.go(AppRoutes.explore);
        await tester.pumpAndSettle();

        expect(find.byType(ContractorDirectoryScreen), findsOneWidget);
        expect(
          find.byKey(const Key('contractor_card_org_apex')),
          findsOneWidget,
        );

        await _tapVisible(
          tester,
          find.byKey(const Key('contractor_card_org_apex')),
        );
        expect(find.byType(ContractorProfileScreen), findsOneWidget);

        await _tapVisible(
          tester,
          find.byKey(const Key('profile_request_direct_quote_button')),
        );

        // Redirects to AuthWorkspaceScreen and preserves intendedRoute
        expect(find.byKey(const Key('login_identifier_field')), findsOneWidget);
        expect(
          container.read(sessionProvider).intendedRoute,
          AppRoutes.contractorDirectIntakePath('org_apex'),
        );
      },
    );
  });
}
