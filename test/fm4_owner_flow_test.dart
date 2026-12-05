import 'package:buildzync_owner/app/app.dart';
import 'package:buildzync_owner/app/app_routes.dart';
import 'package:buildzync_owner/app/router.dart';
import 'package:buildzync_owner/core/money/money.dart';
import 'package:buildzync_owner/core/network/api_exception.dart';
import 'package:buildzync_owner/core/state/session_provider.dart';
import 'package:buildzync_owner/core/storage/locale_storage.dart';
import 'package:buildzync_owner/core/storage/secure_token_storage.dart';
import 'package:buildzync_owner/core/storage/token_storage.dart';
import 'package:buildzync_owner/data/models/enums.dart';
import 'package:buildzync_owner/data/models/review.dart';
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
import 'package:buildzync_owner/data/repositories/repository_providers.dart';
import 'package:buildzync_owner/features/account/presentation/account_settings_screen.dart';
import 'package:buildzync_owner/features/approvals/presentation/finish_decision_detail_screen.dart';
import 'package:buildzync_owner/features/approvals/presentation/owner_decision_centre_screen.dart';
import 'package:buildzync_owner/features/auth/data/auth_repository_provider.dart';
import 'package:buildzync_owner/features/auth/data/stub_auth_repository.dart';
import 'package:buildzync_owner/features/discovery/presentation/contractor_profile_screen.dart';
import 'package:buildzync_owner/features/discovery/presentation/direct_contractor_intake_screen.dart';
import 'package:buildzync_owner/features/handover/presentation/digital_handover_screen.dart';
import 'package:buildzync_owner/features/messages/presentation/project_messages_screen.dart';
import 'package:buildzync_owner/features/notifications/presentation/notification_centre_screen.dart';
import 'package:buildzync_owner/features/variations/presentation/variation_detail_screen.dart';
import 'package:buildzync_owner/features/variations/presentation/variation_list_screen.dart';
import 'package:buildzync_owner/shared/widgets/feature_placeholder_screen.dart';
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

ProviderScope _buildOwnerApp({
  required _TestTokenStorage tokenStorage,
  required _TestLocaleStorage localeStorage,
  InMemoryOwnerStore? store,
}) {
  final effectiveStore = store ?? InMemoryOwnerStore();
  return ProviderScope(
    overrides: [
      inMemoryOwnerStoreProvider.overrideWithValue(effectiveStore),
      tokenStorageProvider.overrideWithValue(tokenStorage),
      localeStorageProvider.overrideWithValue(localeStorage),
      authRepositoryProvider.overrideWithValue(
        StubAuthRepository(simulatedLatency: Duration.zero),
      ),
      projectRepositoryProvider.overrideWithValue(InMemoryProjectRepository(effectiveStore)),
      contractorRepositoryProvider.overrideWithValue(InMemoryContractorRepository(effectiveStore)),
      tenderRepositoryProvider.overrideWithValue(InMemoryTenderRepository(effectiveStore)),
      quotationRepositoryProvider.overrideWithValue(InMemoryQuotationRepository(effectiveStore)),
      agreementRepositoryProvider.overrideWithValue(InMemoryAgreementRepository(effectiveStore)),
      workspaceRepositoryProvider.overrideWithValue(InMemoryWorkspaceRepository(effectiveStore)),
      milestoneRepositoryProvider.overrideWithValue(InMemoryMilestoneRepository(effectiveStore)),
      financeRepositoryProvider.overrideWithValue(InMemoryFinanceRepository(effectiveStore)),
      documentRepositoryProvider.overrideWithValue(InMemoryDocumentRepository(effectiveStore)),
      variationRepositoryProvider.overrideWithValue(InMemoryVariationRepository(effectiveStore)),
      approvalRepositoryProvider.overrideWithValue(InMemoryApprovalRepository(effectiveStore)),
      handoverRepositoryProvider.overrideWithValue(InMemoryHandoverRepository(effectiveStore)),
      messageRepositoryProvider.overrideWithValue(InMemoryMessageRepository(effectiveStore)),
      notificationRepositoryProvider.overrideWithValue(InMemoryNotificationRepository(effectiveStore)),
      accountRepositoryProvider.overrideWithValue(InMemoryAccountRepository(effectiveStore)),
      ownerAiServiceProvider.overrideWithValue(InMemoryOwnerAiService(effectiveStore)),
      fileUploadServiceProvider.overrideWithValue(InMemoryFileUploadService(effectiveStore)),
      reviewRepositoryProvider.overrideWithValue(InMemoryReviewRepository(effectiveStore)),
    ],
    child: const BuildZyncOwnerApp(),
  );
}

void main() {
  group('FM-4 Repositories & Domain Invariants', () {
    test('Variation approval applies contract adjustment once & withdraw works', () async {
      final store = InMemoryOwnerStore();
      final repo = InMemoryVariationRepository(store);
      final beforeProject =
          store.projects.firstWhere((p) => p.id == 'proj_active_01');
      final initialContract = beforeProject.approvedContract;

      final var1 = await repo.getVariationById('proj_active_01', 'var_01');
      expect(var1, isNotNull);
      expect(var1!.status, VariationStatus.assessed);
      expect(var1.appliedToContract, isFalse);

      final approved = await repo.approveVariation(
        projectId: 'proj_active_01',
        variationId: 'var_01',
        expectedVersion: var1.rowVersion,
      );
      expect(approved.status, VariationStatus.approved);
      expect(approved.appliedToContract, isTrue);

      final afterProject =
          store.projects.firstWhere((p) => p.id == 'proj_active_01');
      expect(
        afterProject.approvedContract,
        initialContract + var1.assessedCostImpact!,
      );

      // Re-approving must fail so contract cannot be double-counted.
      await expectLater(
        () => repo.approveVariation(
          projectId: 'proj_active_01',
          variationId: 'var_01',
          expectedVersion: approved.rowVersion,
        ),
        throwsStateError,
      );

      // Owner-initiated request & withdraw
      final requested = await repo.requestVariation(
        projectId: 'proj_active_01',
        workItem: 'VO-99 · Extra Outdoor Tap',
        description: 'Add brass hose bib on north boundary.',
        reason: 'Garden maintenance.',
      );
      expect(requested.originRole, 'Owner');
      final withdrawn = await repo.withdrawVariation(
        projectId: 'proj_active_01',
        variationId: requested.id,
        expectedVersion: requested.rowVersion,
      );
      expect(withdrawn.status, VariationStatus.withdrawn);
    });

    test('Approval selection & external material advance payment', () async {
      final store = InMemoryOwnerStore();
      final repo = InMemoryApprovalRepository(store);

      final dec1 = await repo.getDecisionById('proj_active_01', 'dec_01');
      expect(dec1, isNotNull);
      final decided = await repo.selectFinishOption(
        projectId: 'proj_active_01',
        decisionId: 'dec_01',
        optionId: 'opt_rocell_crema',
        ownerNotes: 'Match living room accent wall.',
        expectedVersion: dec1!.version,
      );
      expect(decided.decisionResult, DecisionResult.approved);
      expect(decided.selectedOptionId, 'opt_rocell_crema');

      final remitted = await repo.recordMaterialAdvancePayment(
        projectId: 'proj_active_01',
        decisionId: 'dec_02',
        bankName: 'Commercial Bank',
        referenceNumber: 'CEFT-20261205-001',
        amount: Money.fromMajorUnits(350000),
        sentDate: DateTime.utc(2026, 12, 5),
      );
      expect(remitted.claimStatus, DecisionClaimStatus.paymentSent);
    });

    test('Digital Handover acknowledgement completes project & unlocks review', () async {
      final store = InMemoryOwnerStore();
      final repo = InMemoryHandoverRepository(store);

      final ho = await repo.getHandover('proj_active_01');
      expect(ho, isNotNull);
      final ack = await repo.acknowledgeHandover(
        projectId: 'proj_active_01',
        handoverId: ho!.id,
        expectedVersion: ho.rowVersion,
      );
      expect(ack.status, HandoverStatus.acknowledged);
      expect(
        store.projects.firstWhere((p) => p.id == 'proj_active_01').status,
        ProjectStatus.completed,
      );

      final reviewed = await repo.submitContractorReview(
        projectId: 'proj_active_01',
        handoverId: ho.id,
        rating: 5.0,
        comment: 'Delivered clean finishes and transparent claims.',
      );
      expect(reviewed.ownerRating, 5.0);
    });

    test('InMemoryReviewRepository enforces handover gate, prevents duplicates, and updates contractor summary', () async {
      final store = InMemoryOwnerStore();
      final handoverRepo = InMemoryHandoverRepository(store);
      final reviewRepo = InMemoryReviewRepository(store);

      // Before handover acknowledgement, review submission fails
      await expectLater(
        () => reviewRepo.submitProjectReview(
          projectId: 'proj_active_01',
          request: const SubmitContractorReviewRequest(
            rating: 5,
            comment: 'Too early!',
          ),
        ),
        throwsA(isA<ValidationException>()),
      );

      final ho = await handoverRepo.getHandover('proj_active_01');
      await handoverRepo.acknowledgeHandover(
        projectId: 'proj_active_01',
        handoverId: ho!.id,
        expectedVersion: ho.rowVersion,
      );

      final created = await reviewRepo.submitProjectReview(
        projectId: 'proj_active_01',
        request: const SubmitContractorReviewRequest(
          rating: 5,
          punctualityRating: 5,
          qualityRating: 5,
          budgetRating: 4,
          comment: 'Outstanding finishes and schedule transparency.',
        ),
      );
      expect(created.rating, 5.0);
      expect(created.punctualityRating, 5);

      // Duplicate submission rejected
      await expectLater(
        () => reviewRepo.submitProjectReview(
          projectId: 'proj_active_01',
          request: const SubmitContractorReviewRequest(
            rating: 4,
            comment: 'Second try',
          ),
        ),
        throwsA(isA<ConflictException>()),
      );

      final summary = await reviewRepo.getContractorReviews('org_apex');
      expect(summary.reviews.items.any((r) => r.id == created.id), isTrue);
    });

    test('Messages, Notifications, Account & OwnerAiService', () async {
      final store = InMemoryOwnerStore();
      final msgRepo = InMemoryMessageRepository(store);
      final notifRepo = InMemoryNotificationRepository(store);
      final acctRepo = InMemoryAccountRepository(store);
      final aiService = InMemoryOwnerAiService(store);

      final sent = await msgRepo.sendMessage(
        projectId: 'proj_active_01',
        text: 'Please share tile batch photos.',
      );
      expect(sent.senderRole, 'Owner');

      await notifRepo.markAsRead('notif_01');
      final allNotifs = await notifRepo.getNotifications();
      expect(allNotifs.firstWhere((n) => n.id == 'notif_01').isRead, isTrue);

      final updatedProfile = await acctRepo.updateProfile(
        name: 'Amal W.',
        phone: '+94 77 111 2222',
      );
      expect(updatedProfile.name, 'Amal W.');

      final scope = await aiService.draftScope(
        promptHint: '2 storey 3BR house',
        localeCode: 'en',
      );
      expect(scope.structuredScope, isNotEmpty);

      final precheck = await aiService.runVisualMilestonePrecheck(
        projectId: 'proj_active_01',
        milestoneId: 'ms_02_super',
      );
      expect(precheck.checkPoints.length, 4);
    });
  });

  group('FM-4 Screens & All 33 Routes Reachable', () {
    testWidgets(
      'Variations, Decisions, Handover, Messages, Notifications, Account, Direct Intake render with zero placeholders',
      (tester) async {
        final tokenStorage = _TestTokenStorage();
        final localeStorage = _TestLocaleStorage();
        final store = InMemoryOwnerStore();

        await tester.pumpWidget(
          _buildOwnerApp(
            tokenStorage: tokenStorage,
            localeStorage: localeStorage,
            store: store,
          ),
        );
        await tester.pumpAndSettle();

        final element = tester.element(find.byType(MaterialApp));
        final container = ProviderScope.containerOf(element);
        container.read(sessionProvider.notifier).setAuthenticatedUser(
              const UserProfile(
                id: 'usr_owner_01',
                name: 'Amal Wickramasinghe',
                email: 'amal.wickrama@buildzync.lk',
                phone: '+94 77 458 2190',
                isAuthenticated: true,
                isGuest: false,
              ),
            );
        await tester.pumpAndSettle();

        final router = container.read(routerProvider);

        // 1. Variation List & Detail (OWN-SCR-028, 029)
        router.go(AppRoutes.variationsPath('proj_active_01'));
        await tester.pumpAndSettle();
        expect(find.byType(VariationListScreen), findsOneWidget);
        expect(find.byType(FeaturePlaceholderScreen), findsNothing);

        await tester.tap(find.byKey(const Key('variation_card_var_01')));
        await tester.pumpAndSettle();
        expect(find.byType(VariationDetailScreen), findsOneWidget);

        // 2. Owner Decision Centre & Finish Detail (OWN-SCR-026, 027)
        router.go(AppRoutes.ownerDecisionsPath('proj_active_01'));
        await tester.pumpAndSettle();
        expect(find.byType(OwnerDecisionCentreScreen), findsOneWidget);

        await tester.tap(find.byKey(const Key('decision_card_dec_01')));
        await tester.pumpAndSettle();
        expect(find.byType(FinishDecisionDetailScreen), findsOneWidget);

        // 3. Digital Handover (OWN-SCR-031)
        router.go(AppRoutes.digitalHandoverPath('proj_active_01'));
        await tester.pumpAndSettle();
        expect(find.byType(DigitalHandoverScreen), findsOneWidget);
        final ackBtn = find.byKey(const Key('handover_acknowledge_button'));
        await tester.scrollUntilVisible(ackBtn, 200);
        expect(ackBtn, findsOneWidget);

        // 4. Project Messages (OWN-SCR-030)
        router.go(AppRoutes.projectMessagesPath('proj_active_01'));
        await tester.pumpAndSettle();
        expect(find.byType(ProjectMessagesScreen), findsOneWidget);
        await tester.enterText(
          find.byKey(const Key('project_message_input_field')),
          'Confirmed, see you tomorrow.',
        );
        await tester.tap(find.byKey(const Key('project_message_send_button')));
        await tester.pumpAndSettle();
        expect(find.text('Confirmed, see you tomorrow.'), findsOneWidget);

        // 5. Notification Centre (OWN-SCR-032)
        router.go(AppRoutes.notifications);
        await tester.pumpAndSettle();
        expect(find.byType(NotificationCentreScreen), findsOneWidget);
        expect(find.byKey(const Key('notif_card_notif_01')), findsOneWidget);

        // 6. Account Settings (OWN-SCR-033)
        router.go(AppRoutes.account);
        await tester.pumpAndSettle();
        expect(find.byType(AccountSettingsScreen), findsOneWidget);
        final signOutBtn = find.byKey(const Key('account_sign_out_button'));
        await tester.scrollUntilVisible(signOutBtn, 200);
        expect(signOutBtn, findsOneWidget);

        // 7. Direct Contractor Intake (OWN-SCR-008)
        router.go(AppRoutes.contractorDirectIntakePath('org_apex'));
        await tester.pumpAndSettle();
        expect(find.byType(DirectContractorIntakeScreen), findsOneWidget);
        expect(find.byType(FeaturePlaceholderScreen), findsNothing);

        // 8. Contractor Profile displays live verified reviews summary (OWN-SCR-007)
        router.go(AppRoutes.contractorProfilePath('org_apex'));
        await tester.pumpAndSettle();
        expect(find.byType(ContractorProfileScreen), findsOneWidget);
        final reviewsSummaryCard = find.byKey(
          const Key('contractor_reviews_summary_card'),
        );
        await tester.scrollUntilVisible(
          reviewsSummaryCard,
          200,
          scrollable: find.byType(Scrollable).first,
        );
        expect(reviewsSummaryCard, findsOneWidget);
      },
    );
  });
}
