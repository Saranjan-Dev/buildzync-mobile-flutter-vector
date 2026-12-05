import 'package:buildzync_owner/app/app.dart';
import 'package:buildzync_owner/core/formatting/formatters.dart';
import 'package:buildzync_owner/core/money/money.dart';
import 'package:buildzync_owner/data/models/models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'BuildZyncOwnerApp boots to StartScreen (OWN-SCR-001)',
    (tester) async {
      await tester.pumpWidget(const ProviderScope(child: BuildZyncOwnerApp()));
      await tester.pumpAndSettle();

      expect(find.text('Plan. Build. Stay in control.'), findsOneWidget);
      expect(find.text('Get Started'), findsOneWidget);
      expect(find.text('Skip to Welcome'), findsOneWidget);
    },
  );

  group('Money & CurrencyFormatter', () {
    test('parses and serializes minor-unit decimal strings accurately', () {
      final money = Money.fromJson('34000000');
      expect(money.minorUnits, BigInt.from(34000000));
      expect(money.wholeMajorUnits, BigInt.from(340000));
      expect(money.toJson(), '34000000');
      expect(CurrencyFormatter.formatLkr(money), 'LKR 340,000');
      expect(
        CurrencyFormatter.formatLkr(money, includeCents: true),
        'LKR 340,000.00',
      );
    });

    test('tryFromJson preserves null and supports arithmetic', () {
      expect(Money.tryFromJson(null), isNull);
      final a = Money.fromMajorUnits(150000);
      final b = Money.fromMajorUnits(25000);
      expect((a + b).wholeMajorUnits, BigInt.from(175000));
      expect((a - b).wholeMajorUnits, BigInt.from(125000));
    });
  });

  group('Core Model JSON serialization', () {
    test('Project round-trips through toJson / fromJson', () {
      final project = Project(
        id: 'proj_001',
        title: 'Two-Storey Residence',
        category: 'Residential',
        district: 'Colombo',
        privateSiteAddress: '12 Lake Road',
        sizeDescription: '2,400 sq ft',
        scopeSummary: 'Turnkey structural & finishes',
        ownerBudget: Money.fromMajorUnits(24500000),
        isBudgetDisclosed: true,
        requestedStartDate: DateTime.utc(2026, 6, 1),
        requestedDurationMonths: 12,
        status: ProjectStatus.active,
        originalContract: Money.fromMajorUnits(24000000),
        approvedContract: Money.fromMajorUnits(24500000),
        scopeVersion: 2,
        rowVersion: 3,
        lastUpdated: DateTime.utc(2026, 12, 1),
      );

      final roundTripped = Project.fromJson(project.toJson());
      expect(roundTripped, project);
      expect(roundTripped.isConfirmed, isTrue);
      expect(roundTripped.ownerBudget.toJson(), '2450000000');
    });

    test(
      'Quotation preserves null unpriced line item without coercing to 0',
      () {
        final quotation = Quotation(
          id: 'q_001',
          projectId: 'proj_001',
          contractorId: 'org_001',
          contractorName: 'Example Builders',
          version: 1,
          totalAmount: Money.fromMajorUnits(10000000),
          durationMonths: 10,
          proposedStartDate: DateTime.utc(2026, 7, 1),
          proposedEndDate: DateTime.utc(2027, 5, 1),
          validityDate: DateTime.utc(2026, 6, 30),
          lineItems: [
            QuotationLineItem(
              id: 'li_1',
              title: 'Foundation',
              description: 'Reinforced strip footing',
              amount: Money.fromMajorUnits(10000000),
            ),
            const QuotationLineItem(
              id: 'li_2',
              title: 'Solar Provision',
              description: 'Excluded / unpriced allowance',
              amount: null,
            ),
          ],
          inclusions: const ['Structural works'],
          exclusions: const ['Solar panels'],
          status: QuotationStatus.submitted,
          submittedAt: DateTime.utc(2026, 6, 15),
        );

        final json = quotation.toJson();
        final roundTripped = Quotation.fromJson(json);
        expect(roundTripped, quotation);
        expect(roundTripped.hasUnpricedItems, isTrue);
        expect(roundTripped.lineItems[1].amount, isNull);
      },
    );

    test('MilestoneClaim round-trips through toJson / fromJson', () {
      final claim = MilestoneClaim(
        id: 'clm_001',
        projectId: 'proj_001',
        milestoneId: 'ms_001',
        milestoneTitle: 'Substructure Complete',
        claimNumber: 'CLM-2026-001',
        claimCategory: ClaimCategory.milestoneStage,
        claimAmount: Money.fromJson('34000000'),
        plannedBaseCost: Money.fromJson('32000000'),
        variationExtraCost: Money.fromJson('2000000'),
        unforeseenExtraCost: Money.zero(),
        supportingEvidenceTitle: 'Signed stage report',
        evidenceFiles: const ['report_v1.pdf'],
        status: ClaimStatus.submitted,
        submittedAt: DateTime.utc(2026, 11, 20),
      );

      final roundTripped = MilestoneClaim.fromJson(claim.toJson());
      expect(roundTripped, claim);
    });
  });
}
