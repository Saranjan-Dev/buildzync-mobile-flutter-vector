import 'package:buildzync_owner/core/money/money.dart';
import 'package:buildzync_owner/core/network/api_config.dart';
import 'package:buildzync_owner/core/network/api_envelope.dart';
import 'package:buildzync_owner/core/network/api_exception.dart';
import 'package:buildzync_owner/data/models/models.dart';
import 'package:buildzync_owner/data/repositories/contractor_repository.dart';
import 'package:buildzync_owner/features/auth/domain/auth_models.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('API Config & Envelopes', () {
    test('ApiConfig.baseUrl resolves Android emulator vs host/iOS URLs', () {
      expect(ApiConfig.baseUrl, 'http://10.0.2.2:5204/api/v1');

      debugDefaultTargetPlatformOverride = TargetPlatform.windows;
      expect(ApiConfig.baseUrl, 'http://localhost:5204/api/v1');

      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      expect(ApiConfig.baseUrl, 'http://localhost:5204/api/v1');

      debugDefaultTargetPlatformOverride = null;
    });

    test('ProblemDetails parses ASP.NET fieldErrors and CommandReceipt maps resourceId', () {
      final problem = ProblemDetails.fromJson({
        'type': 'https://buildzync.lk/problems/validation-error',
        'title': 'Validation failed',
        'status': 400,
        'detail': 'One or more request fields failed validation.',
        'errorCode': 'VALIDATION_ERROR',
        'traceId': 'trace-123',
        'fieldErrors': [
          {
            'field': 'Email',
            'code': 'INVALID_VALUE',
            'message': 'The Email field is not a valid e-mail address.',
          },
        ],
      });
      expect(problem.errorCode, 'VALIDATION_ERROR');
      expect(
        problem.firstFieldError,
        'The Email field is not a valid e-mail address.',
      );

      final receipt = CommandReceipt.fromJson({
        'status': 'Completed',
        'resourceId': 'proj_123',
        'rowVersion': 2,
      });
      expect(receipt.id, 'proj_123');
      expect(receipt.rowVersion, 2);
    });
  });

  group('.NET Backend DTO Mapping', () {
    test('AuthResult and RegistrationReceipt parse .NET AuthResponse', () {
      final json = {
        'accessToken': 'jwt.access.token',
        'accessTokenExpiresAt': '2026-12-05T18:00:00Z',
        'refreshToken': 'refresh.token',
        'user': {
          'userId': 'usr_001',
          'email': 'amaya@example.com',
          'fullName': 'Amaya Fernando',
          'role': 'ProjectOwner',
          'userCategory': 'OWNER',
          'preferredLocale': 'si',
        },
      };

      final auth = AuthResult.fromJson(json);
      expect(auth.userCategory, AuthUserCategory.owner);
      expect(auth.roleProfile.id, 'usr_001');
      expect(auth.roleProfile.name, 'Amaya Fernando');
      expect(auth.roleProfile.preferredLanguage, 'si');

      final reg = RegistrationReceipt.fromJson(json);
      expect(reg.verificationRequired, isFalse);
      expect(reg.session, isNotNull);
      expect(reg.email, 'amaya@example.com');
    });

    test('Contractor maps int experienceYears and onTimeRatePct safely', () {
      final contractor = Contractor.fromJson({
        'id': 'org_1',
        'tradingName': 'Lanka Crest Builders',
        'cidaGrade': 'C4',
        'locationSummary': 'Colombo & Gampaha',
        'serviceCategories': ['Residential', 'Villa'],
        'experienceYears': 14,
        'onTimeRatePct': 94,
        'ratingAvg': 4.8,
        'reviewCount': 22,
        'verificationState': 'Verified',
      });
      expect(contractor.id, 'org_1');
      expect(contractor.name, 'Lanka Crest Builders');
      expect(contractor.experienceYears, '14 yrs');
      expect(contractor.onTimeRate, '94%');
      expect(contractor.verificationBadge, 'CIDA Verified');

      final match = ContractorMatchRecommendation.fromJson({
        'orgId': 'org_1',
        'relevanceScore': 92,
        'matchReasons': ['C4 grade', 'Colombo coverage'],
      });
      expect(match.contractorId, 'org_1');
      expect(match.matchScore, 92);
      expect(match.rationale, 'C4 grade · Colombo coverage');
    });

    test('Project maps OwnerProjectDetailResponse and minor-unit budgets', () {
      final project = Project.fromJson({
        'id': 'proj_1',
        'title': 'Galle Villa',
        'projectType': 'Villa',
        'location': '18 Fort Road, Galle',
        'district': 'Galle',
        'baselineBudgetMinorUnits': '3500000000',
        'approvedContractMinorUnits': '0',
        'requestedHandoverMonths': 14,
        'status': 'AgreementPending',
        'awardedContractorOrgId': 'org_1',
        'createdAt': '2026-12-01T00:00:00Z',
        'updatedAt': '2026-12-05T00:00:00Z',
      });
      expect(project.category, 'Eco Villa');
      expect(project.status, ProjectStatus.awarded);
      expect(project.ownerBudget, Money.fromJson('3500000000'));
      expect(project.requestedDurationMonths, 14);
      expect(project.awardedContractorId, 'org_1');
    });

    test('Quotation maps QuotationDetailResponse & preserves null unpriced line', () {
      final quotation = Quotation.fromJson({
        'id': 'quo_1',
        'tenderRoundId': 'tnd_1',
        'projectId': 'proj_1',
        'orgId': 'org_1',
        'contractorTradingName': 'Lanka Crest',
        'versionNo': 2,
        'status': 'Submitted',
        'totalBidMinorUnits': '1250000000',
        'unpricedLineCount': 1,
        'proposedDurationMonths': 12,
        'validityDays': 45,
        'submittedAt': '2026-12-04T10:00:00Z',
        'boqLines': [
          {
            'id': 'boq_1',
            'itemCode': '01.01',
            'description': 'Site Mobilization',
            'amountMinorUnits': '25000000',
            'isUnpriced': false,
            'isOptional': false,
          },
          {
            'id': 'boq_2',
            'itemCode': '09.04',
            'description': 'Solar PV Array',
            'amountMinorUnits': '0',
            'isUnpriced': true,
            'isOptional': true,
          },
        ],
      });
      expect(quotation.version, 2);
      expect(quotation.totalAmount, Money.fromJson('1250000000'));
      expect(quotation.hasUnpricedItems, isTrue);
      expect(quotation.lineItems[1].amount, isNull);
      expect(quotation.lineItems[1].isIncluded, isFalse);
    });

    test('Agreement, Milestone, Claim, Payment, Variation, Document, Handover, Chat, Notification & AI DTOs map cleanly', () {
      final agreement = Agreement.fromJson({
        'id': 'agr_1',
        'projectId': 'proj_1',
        'quotationId': 'quo_1',
        'orgId': 'org_1',
        'contractorTradingName': 'Lanka Crest',
        'contractRefNo': 'CTR-2026-01',
        'versionNo': 1,
        'agreedContractSumMinorUnits': '1250000000',
        'ownerSigned': true,
        'contractorSigned': false,
        'status': 'PendingContractorSignature',
        'documentSha256': 'abc123',
        'ownerFullName': 'Amaya Fernando',
      });
      expect(agreement.id, 'agr_1');
      expect(agreement.ownerConfirmed, isTrue);
      expect(agreement.isActivated, isFalse);
      expect(agreement.documentSha256, 'abc123');

      final milestone = Milestone.fromJson({
        'id': 'ms_1',
        'projectId': 'proj_1',
        'title': 'Foundation',
        'sequenceOrder': 1,
        'weightPercentage': 20,
        'targetDate': '2026-12-30',
        'status': 'UnderReview',
        'progressPercentage': 100,
        'plannedAmountMinorUnits': '250000000',
      });
      expect(milestone.status, MilestoneStatus.reported);
      expect(milestone.plannedValue, Money.fromJson('250000000'));

      final claim = MilestoneClaim.fromJson({
        'claimId': 'clm_1',
        'projectId': 'proj_1',
        'claimNumber': 'CLM-001',
        'claimCategory': 'MilestoneStage',
        'status': 'OwnerReview',
        'baseAmountMinorUnits': '200000000',
        'variationAmountMinorUnits': '0',
        'unforeseenAmountMinorUnits': '0',
        'totalAmountMinorUnits': '200000000',
        'submittedAt': '2026-12-05T08:00:00Z',
      });
      expect(claim.id, 'clm_1');
      expect(claim.status, ClaimStatus.submitted);

      final payment = ExternalPaymentRecord.fromJson({
        'paymentEventId': 'pay_1',
        'projectId': 'proj_1',
        'milestoneClaimId': 'clm_1',
        'amountMinorUnits': '200000000',
        'verifiedAmountMinorUnits': '200000000',
        'paymentMethod': 'BankTransfer',
        'paymentReference': 'BOC-9988',
        'transferredAt': '2026-12-05T09:00:00Z',
        'status': 'Verified',
      });
      expect(payment.id, 'pay_1');
      expect(payment.contractorAcknowledged, isTrue);

      final variation = VariationRequest.fromJson({
        'id': 'var_1',
        'projectId': 'proj_1',
        'requestCode': 'VO-01',
        'title': 'Extend Porch',
        'description': 'Add 4ft overhang',
        'costImpactMinorUnits': '4500000',
        'timeImpactDays': 5,
        'initiatorRole': 'ContractorPM',
        'status': 'PendingReview',
      });
      expect(variation.workItem, 'Extend Porch');
      expect(variation.status, VariationStatus.assessed);

      final document = ProjectDocument.fromJson({
        'id': 'doc_1',
        'projectId': 'proj_1',
        'category': 'ArchitecturalDrawing',
        'title': 'Ground Floor Plan',
        'currentRevision': 'Rev-02',
        'requiresOwnerAcknowledgement': true,
        'revisions': [
          {
            'id': 'rev_2',
            'revisionLabel': 'Rev-02',
            'fileName': 'gf_r2.pdf',
            'fileUrl': '/api/v1/files/f1',
            'uploadedByUserId': 'pm_1',
            'isPublishedToOwner': true,
            'isSuperseded': false,
            'createdAt': '2026-12-05T07:00:00Z',
          },
        ],
      });
      expect(document.category, DocumentCategory.architectural);
      expect(document.revisions.single.requiresAcknowledgement, isTrue);

      final handover = DigitalHandover.fromJson({
        'id': 'hnd_1',
        'projectId': 'proj_1',
        'versionNo': 1,
        'status': 'PublishedPendingOwner',
        'warrantyPackUrl': '/files/warranty.pdf',
        'checklistItems': [
          {'id': 'c1', 'title': 'Keys handed over', 'isResolved': true},
          {'id': 'c2', 'title': 'DB box labelled', 'isResolved': false},
        ],
      });
      expect(handover.version, 'v1');
      expect(handover.status, HandoverStatus.submitted);
      expect(handover.completedChecklist, ['Keys handed over']);
      expect(handover.outstandingDefects, ['DB box labelled']);

      final msg = ChatMessage.fromJson({
        'id': 'msg_1',
        'threadId': 'thr_1',
        'projectId': 'proj_1',
        'senderName': 'Nimal',
        'senderRole': 'ContractorPM',
        'text': 'Concrete poured.',
        'sentAt': '2026-12-05T10:00:00Z',
      });
      expect(msg.threadId, 'thr_1');

      final notif = AppNotification.fromJson({
        'id': 'ntf_1',
        'projectId': 'proj_1',
        'category': 'Claim',
        'title': 'Claim Submitted',
        'body': 'Stage 1 claim ready.',
        'createdAt': '2026-12-05T10:00:00Z',
      });
      expect(notif.category, NotificationCategory.finance);
      expect(notif.message, 'Stage 1 claim ready.');

      final budgetAi = AiBudgetSanityResult.fromJson({
        'estimatedLowMinorUnits': 2000000000,
        'estimatedHighMinorUnits': 2600000000,
        'plannedRatePerSqFtMinorUnits': 1200000,
        'assessmentBand': 'Within Typical Range',
        'caveats': ['Excludes piling'],
      });
      expect(budgetAi.estimatedMin.wholeMajorUnits, BigInt.from(20000000));
      expect(budgetAi.advisoryWarnings, ['Excludes piling']);
    });

    test('RecoveryStartResponse, OwnerDecisionDetailResponse, and ContractorReviewsSummary map Phase-2 .NET 10 DTOs', () {
      final recoveryStart = RecoveryStartResponse.fromJson({
        'accepted': true,
        'message': 'Instructions issued.',
        'timestampUtc': '2026-12-05T12:00:00Z',
      });
      expect(recoveryStart.accepted, isTrue);
      expect(recoveryStart.message, 'Instructions issued.');

      final recoveryCompleteJson = const RecoveryCompleteRequest(
        token: ' rec_tok_123 ',
        newPassword: 'NewPassword123',
      ).toJson();
      expect(recoveryCompleteJson['token'], 'rec_tok_123');
      expect(recoveryCompleteJson['newPassword'], 'NewPassword123');

      final decision = OwnerDecisionItem.fromJson({
        'id': 'dec_100',
        'projectId': 'proj_1',
        'decisionCode': 'DEC-AB12CD34',
        'title': 'Living Room Floor Tiles',
        'category': 'Flooring',
        'description': 'Choose 600x600 porcelain finish.',
        'dueDate': null,
        'status': 'PendingOwnerSelection',
        'rowVersion': 3,
        'options': [
          {
            'id': 'opt_2',
            'label': 'Rocell Pietra Matte',
            'brand': 'Rocell',
            'specification': '600x600mm Italian matte',
            'costDeltaMinorUnits': '3400000',
            'currency': 'LKR',
            'leadTimeDays': 7,
            'isRecommended': true,
            'sortOrder': 2,
          },
          {
            'id': 'opt_1',
            'label': 'Lanka Tiles Classic',
            'brand': 'Lanka Tiles',
            'specification': '600x600mm satin',
            'costDeltaMinorUnits': '-1500000',
            'currency': 'LKR',
            'leadTimeDays': 0,
            'isRecommended': false,
            'sortOrder': 1,
          },
        ],
      });
      expect(decision.decisionCode, 'DEC-AB12CD34');
      expect(decision.dueDate, isNull);
      expect(decision.decisionResult, DecisionResult.pending);
      expect(decision.version, 3);
      expect(decision.options.first.id, 'opt_1');
      expect(decision.options.first.costImpact.isNegative, isTrue);
      expect(decision.options.last.brand, 'Rocell');
      expect(decision.options.last.costImpact, Money.fromJson('3400000'));

      final emptyReviews = ContractorReviewsSummary.fromJson({
        'organisationId': 'org_empty',
        'tradingName': 'New Builders',
        'ratingAvg': null,
        'reviewCount': 0,
        'reviews': {
          'items': <dynamic>[],
          'page': 1,
          'pageSize': 20,
          'totalCount': 0,
          'hasMore': false,
        },
      });
      expect(emptyReviews.ratingAvg, isNull);
      expect(emptyReviews.reviewCount, 0);
      expect(emptyReviews.reviews.items, isEmpty);

      final reviewsSummary = ContractorReviewsSummary.fromJson({
        'organisationId': 'org_1',
        'tradingName': 'Apex Builders',
        'ratingAvg': 4.85,
        'reviewCount': 1,
        'reviews': {
          'items': [
            {
              'id': 'rev_1',
              'projectId': 'proj_1',
              'projectTitle': 'Galle Villa',
              'projectType': 'Villa',
              'organisationId': 'org_1',
              'ownerUserId': 'usr_1',
              'reviewerName': 'Amaya Fernando',
              'rating': 5,
              'punctualityRating': 5,
              'qualityRating': 5,
              'budgetRating': 4,
              'comment': 'Clean handover.',
              'verifiedByPlatform': true,
              'createdAt': '2026-12-05T14:00:00Z',
            },
          ],
          'page': 1,
          'pageSize': 20,
          'totalCount': 1,
          'hasMore': false,
        },
      });
      expect(reviewsSummary.ratingAvg, 4.85);
      expect(reviewsSummary.reviews.items.single.author, 'Amaya Fernando');
      expect(reviewsSummary.reviews.items.single.qualityRating, 5);
      expect(reviewsSummary.reviews.items.single.isVerifiedOwner, isTrue);
    });
  });
}
