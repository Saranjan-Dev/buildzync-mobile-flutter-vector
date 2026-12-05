import '../../core/money/money.dart';
import '../models/contractor.dart';
import '../models/enums.dart';
import '../models/project.dart';
import '../models/quotation.dart';
import '../models/tender.dart';

/// Coherent in-memory backing store for Owner repositories during local
/// development and widget/unit tests. Never imported directly by UI widgets.
final class InMemoryOwnerStore {
  InMemoryOwnerStore({Duration simulatedLatency = Duration.zero})
    : this._withLatency(simulatedLatency);

  InMemoryOwnerStore._withLatency(this._simulatedLatency) {
    _seedInitialState();
  }

  final Duration _simulatedLatency;
  int _idCounter = 100;

  final List<Project> projects = [];
  final List<Contractor> contractors = [];
  final List<TenderInvitation> invitations = [];
  final List<Quotation> quotations = [];

  Future<void> delay() async {
    if (_simulatedLatency > Duration.zero) {
      await Future<void>.delayed(_simulatedLatency);
    }
  }

  String nextId(String prefix) {
    _idCounter += 1;
    return '${prefix}_$_idCounter';
  }

  void _seedInitialState() {
    contractors.addAll([
      const Contractor(
        id: 'org_apex',
        name: 'Apex Heritage Builders (Pvt) Ltd',
        location: 'Colombo',
        services: ['Residential', 'Eco Villas', 'Renovations'],
        verificationBadge: 'CIDA C4 · BRN Verified',
        thumbnail: 'assets/contractors/apex.jpg',
        portfolioPhotos: ['apex_1.jpg', 'apex_2.jpg'],
        rating: 4.8,
        reviewCount: 24,
        experienceYears: '12 Years',
        bio:
            'Specialists in modern Sri Lankan tropical residences, reinforced concrete structures, and transparent BOQ execution across Western Province.',
        isSaved: true,
        cidaGrade: 'C4',
        businessRegNo: 'PV-00219842',
        onTimeRate: '94%',
        previousProjects: [
          ContractorProject(
            title: 'Nawala Courtyard Residence',
            category: 'Residential',
            year: '2025',
            size: '3,200 sq ft',
            image: 'nawala_house.jpg',
            description:
                'Two-storey contemporary home with passive ventilation and rainwater harvesting.',
          ),
          ContractorProject(
            title: 'Benthota Eco Pavilion',
            category: 'Eco Villas',
            year: '2024',
            size: '4,100 sq ft',
            image: 'benthota_villa.jpg',
            description:
                'Timber and fair-faced concrete boutique villa delivered 2 weeks ahead of schedule.',
          ),
        ],
        verifiedReviews: [
          ContractorReview(
            author: 'Dinesh Jayawardena',
            project: 'Nawala Courtyard Residence',
            rating: 4.9,
            date: '2025-11-12',
            comment:
                'Clear milestone billing and zero surprise variations. Weekly site photos were consistently accurate.',
          ),
          ContractorReview(
            author: 'Shalini Fernando',
            project: 'Benthota Eco Pavilion',
            rating: 4.7,
            date: '2024-09-20',
            comment:
                'Strong structural discipline and responsive project manager throughout finishing stages.',
          ),
        ],
      ),
      const Contractor(
        id: 'org_ceylon',
        name: 'Ceylon Crest Constructions',
        location: 'Kandy',
        services: ['Residential', 'Commercial', 'Renovations'],
        verificationBadge: 'CIDA C3 · BRN Verified',
        thumbnail: 'assets/contractors/ceylon_crest.jpg',
        portfolioPhotos: ['ceylon_1.jpg', 'ceylon_2.jpg'],
        rating: 4.6,
        reviewCount: 19,
        experienceYears: '15 Years',
        bio:
            'Hill-country and metro residential engineering firm known for retaining structures, MEP coordination, and structured stage reporting.',
        isSaved: false,
        cidaGrade: 'C3',
        businessRegNo: 'PV-00184321',
        onTimeRate: '91%',
        previousProjects: [
          ContractorProject(
            title: 'Peradeniya Slope Villa',
            category: 'Residential',
            year: '2025',
            size: '3,600 sq ft',
            image: 'peradeniya_villa.jpg',
            description:
                'Split-level residence engineered on terraced rock foundation.',
          ),
        ],
        verifiedReviews: [
          ContractorReview(
            author: 'Rohan Ratnayake',
            project: 'Peradeniya Slope Villa',
            rating: 4.6,
            date: '2025-08-04',
            comment:
                'Detailed soil and structural documentation from day one.',
          ),
        ],
      ),
      const Contractor(
        id: 'org_serendib',
        name: 'Serendib Green Homes',
        location: 'Gampaha',
        services: ['Eco Villas', 'Residential'],
        verificationBadge: 'CIDA C5 · BRN Verified',
        thumbnail: 'assets/contractors/serendib.jpg',
        portfolioPhotos: ['serendib_1.jpg'],
        rating: 4.9,
        reviewCount: 14,
        experienceYears: '9 Years',
        bio:
            'Sustainable residential builders focused on solar-ready roofs, low-heat masonry, and turnkey interior joinery.',
        isSaved: true,
        cidaGrade: 'C5',
        businessRegNo: 'PV-00265109',
        onTimeRate: '96%',
        previousProjects: [
          ContractorProject(
            title: 'Negombo Lagoon Retreat',
            category: 'Eco Villas',
            year: '2025',
            size: '2,800 sq ft',
            image: 'negombo_retreat.jpg',
            description:
                'Coastal-grade finishes with solar net-metering provision.',
          ),
        ],
        verifiedReviews: [
          ContractorReview(
            author: 'Malini De Silva',
            project: 'Negombo Lagoon Retreat',
            rating: 4.9,
            date: '2025-10-18',
            comment:
                'Exceptional attention to waterproofing and timber detailing.',
          ),
        ],
      ),
      const Contractor(
        id: 'org_lanka_modern',
        name: 'Lanka Modern Structures',
        location: 'Galle',
        services: ['Commercial', 'Residential', 'Renovations'],
        verificationBadge: 'CIDA C4 · BRN Verified',
        thumbnail: 'assets/contractors/lanka_modern.jpg',
        portfolioPhotos: ['lanka_modern_1.jpg'],
        rating: 4.5,
        reviewCount: 11,
        experienceYears: '10 Years',
        bio:
            'Southern & Western coastal residential and boutique commercial contractor with dedicated QS cost control.',
        isSaved: false,
        cidaGrade: 'C4',
        businessRegNo: 'PV-00249018',
        onTimeRate: '89%',
        previousProjects: [
          ContractorProject(
            title: 'Unawatuna Boutique Annex',
            category: 'Commercial',
            year: '2024',
            size: '4,500 sq ft',
            image: 'unawatuna_annex.jpg',
            description: 'Three-storey hospitality annex with marine-grade MEP.',
          ),
        ],
        verifiedReviews: [
          ContractorReview(
            author: 'Nihal Wijesinghe',
            project: 'Unawatuna Boutique Annex',
            rating: 4.5,
            date: '2024-12-01',
            comment: 'Transparent BOQ rates and timely material procurement.',
          ),
        ],
      ),
    ]);

    projects.addAll([
      Project(
        id: 'proj_active_01',
        title: 'Thalawathugoda Two-Storey Residence',
        category: 'Residential',
        district: 'Colombo',
        privateSiteAddress: 'No. 42, Hokandara South, Thalawathugoda',
        sizeDescription: '2,850 sq ft · 4 Bedrooms',
        scopeSummary:
            'Complete substructure, RC frame, masonry, roof slab, MEP rough-in, and turnkey finishes.',
        ownerBudget: Money.fromMajorUnits(28500000),
        isBudgetDisclosed: true,
        requestedStartDate: DateTime.utc(2026, 4, 15),
        requestedDurationMonths: 14,
        targetCompletionDate: DateTime.utc(2027, 6, 15),
        status: ProjectStatus.active,
        attachments: const [
          ProjectAttachment(
            id: 'att_act_1',
            name: 'Architectural_Floor_Plans_Rev3.pdf',
            type: 'document',
            path: 'docs/arch_rev3.pdf',
            sizeBytes: 2450000,
            isSharedWithContractors: true,
          ),
          ProjectAttachment(
            id: 'att_act_2',
            name: 'Structural_Foundation_Detail.pdf',
            type: 'document',
            path: 'docs/struct_foundation.pdf',
            sizeBytes: 1820000,
            isSharedWithContractors: true,
          ),
        ],
        reportedProgressPercent: 58,
        acceptedProgressPercent: 52,
        awardedContractorId: 'org_apex',
        awardedContractorName: 'Apex Heritage Builders (Pvt) Ltd',
        originalContract: Money.fromMajorUnits(27800000),
        approvedContract: Money.fromMajorUnits(28450000),
        scopeVersion: 2,
        rowVersion: 4,
        lastUpdated: DateTime.utc(2026, 12, 3),
      ),
      Project(
        id: 'proj_tender_02',
        title: 'Rajagiriya Garden Courtyard Home',
        category: 'Residential',
        district: 'Colombo',
        privateSiteAddress: '18B, Welikada Gardens, Rajagiriya',
        sizeDescription: '2,400 sq ft · 3 Bedrooms',
        scopeSummary:
            'New two-storey modern home with courtyard, boundary wall, septic/soakage, and solar conduit provision.',
        ownerBudget: Money.fromMajorUnits(24000000),
        isBudgetDisclosed: false,
        requestedStartDate: DateTime.utc(2027, 1, 10),
        requestedDurationMonths: 12,
        targetCompletionDate: DateTime.utc(2028, 1, 10),
        status: ProjectStatus.tendering,
        attachments: const [
          ProjectAttachment(
            id: 'att_tnd_1',
            name: 'Rajagiriya_Survey_Plan.pdf',
            type: 'document',
            path: 'docs/survey_plan.pdf',
            sizeBytes: 1240000,
            isSharedWithContractors: true,
          ),
          ProjectAttachment(
            id: 'att_tnd_2',
            name: 'Concept_Elevation_Render.png',
            type: 'image',
            path: 'images/elevation_render.png',
            sizeBytes: 980000,
            isSharedWithContractors: true,
          ),
          ProjectAttachment(
            id: 'att_tnd_3',
            name: 'Private_Land_Deed_Copy.pdf',
            type: 'document',
            path: 'docs/land_deed.pdf',
            sizeBytes: 640000,
            isSharedWithContractors: false,
          ),
        ],
        originalContract: Money.zero(),
        approvedContract: Money.zero(),
        scopeVersion: 1,
        rowVersion: 2,
        lastUpdated: DateTime.utc(2026, 12, 4),
      ),
      Project(
        id: 'proj_draft_03',
        title: 'Kandy Hillside Guest Wing Renovation',
        category: 'Renovation',
        district: 'Kandy',
        privateSiteAddress: '77, Ampitiya Road, Kandy',
        sizeDescription: '1,350 sq ft · Upper Extension',
        scopeSummary:
            'Structural strengthening, upper-floor guest suite extension, roof replacement, and bathroom remodeling.',
        ownerBudget: Money.fromMajorUnits(12500000),
        isBudgetDisclosed: true,
        requestedStartDate: DateTime.utc(2027, 2, 1),
        requestedDurationMonths: 7,
        targetCompletionDate: DateTime.utc(2027, 9, 1),
        status: ProjectStatus.draft,
        attachments: const [
          ProjectAttachment(
            id: 'att_drf_1',
            name: 'Existing_House_Photos.jpg',
            type: 'image',
            path: 'images/existing_house.jpg',
            sizeBytes: 780000,
            isSharedWithContractors: true,
          ),
        ],
        originalContract: Money.zero(),
        approvedContract: Money.zero(),
        scopeVersion: 1,
        rowVersion: 1,
        lastUpdated: DateTime.utc(2026, 12, 2),
      ),
      Project(
        id: 'proj_done_04',
        title: 'Gampaha Family Annex & Boundary',
        category: 'Residential',
        district: 'Gampaha',
        privateSiteAddress: '9, Yakkala Road, Gampaha',
        sizeDescription: '1,100 sq ft · Single Storey',
        scopeSummary:
            'Single-storey two-bedroom annex with perimeter wall and gate.',
        ownerBudget: Money.fromMajorUnits(9800000),
        isBudgetDisclosed: true,
        requestedStartDate: DateTime.utc(2025, 11, 1),
        requestedDurationMonths: 8,
        targetCompletionDate: DateTime.utc(2026, 7, 1),
        status: ProjectStatus.completed,
        reportedProgressPercent: 100,
        acceptedProgressPercent: 100,
        awardedContractorId: 'org_serendib',
        awardedContractorName: 'Serendib Green Homes',
        originalContract: Money.fromMajorUnits(9500000),
        approvedContract: Money.fromMajorUnits(9650000),
        scopeVersion: 1,
        rowVersion: 7,
        lastUpdated: DateTime.utc(2026, 7, 14),
      ),
    ]);

    invitations.addAll([
      TenderInvitation(
        id: 'inv_001',
        projectId: 'proj_tender_02',
        contractorId: 'org_apex',
        contractorName: 'Apex Heritage Builders (Pvt) Ltd',
        contractorLocation: 'Colombo',
        scopeVersion: 1,
        sentAt: DateTime.utc(2026, 11, 29),
        expiresAt: DateTime.utc(2026, 12, 4),
        status: InvitationStatus.accepted,
      ),
      TenderInvitation(
        id: 'inv_002',
        projectId: 'proj_tender_02',
        contractorId: 'org_serendib',
        contractorName: 'Serendib Green Homes',
        contractorLocation: 'Gampaha',
        scopeVersion: 1,
        sentAt: DateTime.utc(2026, 11, 29),
        expiresAt: DateTime.utc(2026, 12, 4),
        status: InvitationStatus.accepted,
      ),
      TenderInvitation(
        id: 'inv_003',
        projectId: 'proj_tender_02',
        contractorId: 'org_ceylon',
        contractorName: 'Ceylon Crest Constructions',
        contractorLocation: 'Kandy',
        scopeVersion: 1,
        sentAt: DateTime.utc(2026, 11, 29),
        expiresAt: DateTime.utc(2026, 12, 4),
        status: InvitationStatus.pendingResponse,
      ),
    ]);

    quotations.addAll([
      Quotation(
        id: 'quote_apex_01',
        projectId: 'proj_tender_02',
        contractorId: 'org_apex',
        contractorName: 'Apex Heritage Builders (Pvt) Ltd',
        invitationId: 'inv_001',
        version: 1,
        scopeVersion: 1,
        totalAmount: Money.fromMajorUnits(23400000),
        durationMonths: 12,
        proposedStartDate: DateTime.utc(2027, 1, 15),
        proposedEndDate: DateTime.utc(2028, 1, 15),
        validityDate: DateTime.utc(2027, 1, 5),
        lineItems: [
          QuotationLineItem(
            id: 'li_apx_1',
            title: 'Preliminaries & Site Setup',
            description: 'Site hoarding, temporary water/power, setting out',
            amount: Money.fromMajorUnits(1450000),
          ),
          QuotationLineItem(
            id: 'li_apx_2',
            title: 'Substructure & Foundations',
            description: 'Excavation, PCC, reinforced pad & tie-beam concrete',
            amount: Money.fromMajorUnits(4650000),
          ),
          QuotationLineItem(
            id: 'li_apx_3',
            title: 'Superstructure & Roof Slab',
            description: 'Columns, beams, slabs, brickwork & waterproofing',
            amount: Money.fromMajorUnits(8900000),
          ),
          QuotationLineItem(
            id: 'li_apx_4',
            title: 'MEP & Finishes Package',
            description: 'Electrical, plumbing, plastering, tiling & painting',
            amount: Money.fromMajorUnits(8400000),
          ),
          const QuotationLineItem(
            id: 'li_apx_5',
            title: 'Solar PV Inverter & Panels',
            description: 'Optional off-grid/net-metering array supply',
            amount: null,
            isIncluded: false,
          ),
        ],
        inclusions: const [
          'CIDA-compliant structural supervision & cube testing',
          'Standard concealed PVC electrical & PPR plumbing rough-in',
          '12-month defects liability period',
        ],
        exclusions: const [
          'Solar PV panels & net-metering equipment (unpriced option)',
          'Municipal council approval fees & utility connection deposits',
        ],
        status: QuotationStatus.submitted,
        submittedAt: DateTime.utc(2026, 12, 2, 10, 30),
        attachments: const [
          ProjectAttachment(
            id: 'qatt_apx_1',
            name: 'Apex_Itemized_BOQ_v1.pdf',
            type: 'document',
            path: 'quotes/apex_boq_v1.pdf',
            sizeBytes: 1540000,
            isSharedWithContractors: true,
          ),
          ProjectAttachment(
            id: 'qatt_apx_2',
            name: 'Apex_Construction_Schedule.pdf',
            type: 'document',
            path: 'quotes/apex_schedule.pdf',
            sizeBytes: 860000,
            isSharedWithContractors: true,
          ),
        ],
        clarifications: [
          QuotationClarification(
            id: 'clar_1',
            senderRole: 'ContractorPM',
            senderName: 'Apex Heritage QS',
            message:
                'Conduiting for 5kW solar is included under MEP; panels and inverter remain unpriced until Owner chooses capacity.',
            scopeVersion: 1,
            timestamp: DateTime.utc(2026, 12, 2, 11, 0),
          ),
        ],
      ),
      Quotation(
        id: 'quote_serendib_02',
        projectId: 'proj_tender_02',
        contractorId: 'org_serendib',
        contractorName: 'Serendib Green Homes',
        invitationId: 'inv_002',
        version: 1,
        scopeVersion: 1,
        totalAmount: Money.fromMajorUnits(24650000),
        durationMonths: 11,
        proposedStartDate: DateTime.utc(2027, 1, 12),
        proposedEndDate: DateTime.utc(2027, 12, 12),
        validityDate: DateTime.utc(2027, 1, 8),
        lineItems: [
          QuotationLineItem(
            id: 'li_ser_1',
            title: 'Preliminaries & Site Setup',
            description: 'Site safety fencing, sheds & insurances',
            amount: Money.fromMajorUnits(1600000),
          ),
          QuotationLineItem(
            id: 'li_ser_2',
            title: 'Substructure & Foundations',
            description: 'Reinforced foundations & anti-termite treatment',
            amount: Money.fromMajorUnits(4850000),
          ),
          QuotationLineItem(
            id: 'li_ser_3',
            title: 'Superstructure & Eco Envelope',
            description: 'RC frame, thermal blocks & roof insulation',
            amount: Money.fromMajorUnits(9400000),
          ),
          QuotationLineItem(
            id: 'li_ser_4',
            title: 'MEP, Solar Conduit & Turnkey Finishes',
            description: 'Full electrical, plumbing, tiling & timber joinery',
            amount: Money.fromMajorUnits(8800000),
          ),
        ],
        inclusions: const [
          'Anti-termite soil treatment with 5-year warranty',
          'Double-glazed courtyard sliding doors',
          'Full 11-month fast-track programme',
        ],
        exclusions: const [
          'CEB & Water Board permanent meter deposits',
          'Loose furniture & landscape turfing',
        ],
        status: QuotationStatus.underReview,
        submittedAt: DateTime.utc(2026, 12, 3, 14, 15),
        attachments: const [
          ProjectAttachment(
            id: 'qatt_ser_1',
            name: 'Serendib_Full_BOQ_Proposal.pdf',
            type: 'document',
            path: 'quotes/serendib_boq.pdf',
            sizeBytes: 1790000,
            isSharedWithContractors: true,
          ),
        ],
      ),
    ]);
  }
}
