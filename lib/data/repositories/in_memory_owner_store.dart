import '../../core/money/money.dart';
import '../models/agreement.dart';
import '../models/communication.dart';
import '../models/contractor.dart';
import '../models/decision.dart';
import '../models/document.dart';
import '../models/enums.dart';
import '../models/finance.dart';
import '../models/handover.dart';
import '../models/milestone.dart';
import '../models/project.dart';
import '../models/quotation.dart';
import '../models/tender.dart';
import '../models/user_profile.dart';
import '../models/variation.dart';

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
  final List<Agreement> agreements = [];
  final List<Milestone> milestones = [];
  final List<MilestoneTask> milestoneTasks = [];
  final List<MilestoneClaim> milestoneClaims = [];
  final List<ExternalPaymentRecord> externalPayments = [];
  final List<ProjectDocument> documents = [];
  final List<VariationRequest> variations = [];
  final List<OwnerDecisionItem> decisions = [];
  final List<DigitalHandover> handovers = [];
  final List<ChatMessage> messages = [];
  final List<AppNotification> notifications = [];
  UserProfile ownerProfile = const UserProfile(
    id: 'usr_owner_01',
    name: 'Amal Wickramasinghe',
    email: 'amal.wickrama@buildzync.lk',
    phone: '+94 77 458 2190',
    address: 'No. 42, Hokandara South, Thalawathugoda',
    nicNumber: '198814203892',
    preferredLanguage: 'en',
    isAuthenticated: true,
    isGuest: false,
  );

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

    _seedExecutionState();
  }

  void _seedExecutionState() {
    agreements.addAll([
      Agreement(
        id: 'agr_active_01',
        projectId: 'proj_active_01',
        quotationId: 'quote_active_01',
        quoteVersion: 2,
        contractorId: 'org_apex',
        contractorName: 'Apex Heritage Builders (Pvt) Ltd',
        version: 1,
        agreedTotal: Money.fromMajorUnits(27800000),
        agreementDocumentName: 'BuildZync_Contract_Agreement_Thalawathugoda_v1.pdf',
        ownerConfirmed: true,
        ownerConfirmedAt: DateTime.utc(2026, 4, 10, 9, 15),
        contractorConfirmed: true,
        contractorConfirmedAt: DateTime.utc(2026, 4, 10, 11, 40),
        isActivated: true,
        rowVersion: 2,
      ),
    ]);

    milestones.addAll([
      Milestone(
        id: 'ms_01_sub',
        projectId: 'proj_active_01',
        workPackageId: 'Substructure',
        title: 'Stage 1: Substructure & Reinforced Foundations',
        description:
            'Excavation, blinding concrete, pad footings, tie beams, and damp-proof course.',
        targetDate: DateTime.utc(2026, 6, 20),
        weightPercentage: 22.0,
        plannedValue: Money.fromMajorUnits(6116000),
        status: MilestoneStatus.accepted,
        reportedPercentComplete: 100,
        acceptedPercentComplete: 100,
        progressNotes:
            'All footing cube tests passed 28-day strength verification. DPC inspected and accepted.',
        snapshots: [
          MilestoneSnapshot(
            id: 'snap_ms1_1',
            version: 1,
            percentComplete: 100,
            notes: 'Substructure completed ahead of monsoon schedule.',
            photoUrls: const [
              'site/ms1_footing_rebar.jpg',
              'site/ms1_tiebeam_pour.jpg',
            ],
            publishedBy: 'Eng. Kasun Perera (PM)',
            publishedAt: DateTime.utc(2026, 6, 18, 16, 30),
          ),
        ],
        rowVersion: 3,
      ),
      Milestone(
        id: 'ms_02_super',
        projectId: 'proj_active_01',
        workPackageId: 'Superstructure',
        title: 'Stage 2: Ground & First Floor RC Frame',
        description:
            'Ground floor columns, staircase, first-floor slab casting, and masonry walls.',
        targetDate: DateTime.utc(2026, 10, 15),
        weightPercentage: 30.0,
        plannedValue: Money.fromMajorUnits(8340000),
        status: MilestoneStatus.reported,
        reportedPercentComplete: 100,
        acceptedPercentComplete: 67,
        progressNotes:
            'First-floor slab cured for 14 days and shuttering struck. Ready for Owner task verification.',
        snapshots: [
          MilestoneSnapshot(
            id: 'snap_ms2_1',
            version: 1,
            percentComplete: 100,
            notes: 'RC frame and internal blockwork completed per structural drawing S-204.',
            photoUrls: const [
              'site/ms2_slab_curing.jpg',
              'site/ms2_columns_plumb.jpg',
              'site/ms2_blockwork_west.jpg',
            ],
            publishedBy: 'Eng. Kasun Perera (PM)',
            publishedAt: DateTime.utc(2026, 12, 2, 14, 15),
          ),
        ],
        rowVersion: 2,
      ),
      Milestone(
        id: 'ms_03_roof',
        projectId: 'proj_active_01',
        workPackageId: 'Roofing & MEP',
        title: 'Stage 3: Roof Slab, Waterproofing & MEP Rough-In',
        description:
            'Roof slab casting, torch-on waterproofing, concealed electrical & PPR plumbing.',
        targetDate: DateTime.utc(2027, 2, 10),
        weightPercentage: 24.0,
        plannedValue: Money.fromMajorUnits(6672000),
        status: MilestoneStatus.inProgress,
        reportedPercentComplete: 45,
        acceptedPercentComplete: 0,
        progressNotes:
            'Roof beam formwork 80% complete; electrical conduit layout underway.',
        rowVersion: 1,
      ),
      Milestone(
        id: 'ms_04_finishes',
        projectId: 'proj_active_01',
        workPackageId: 'Finishes',
        title: 'Stage 4: Plastering, Tiling, Joinery & Handover',
        description:
            'Internal/external plaster, porcelain floor tiling, timber doors, painting & commissioning.',
        targetDate: DateTime.utc(2027, 6, 15),
        weightPercentage: 24.0,
        plannedValue: Money.fromMajorUnits(6672000),
        status: MilestoneStatus.planned,
        reportedPercentComplete: 0,
        acceptedPercentComplete: 0,
        progressNotes: 'Scheduled following MEP pressure testing.',
        rowVersion: 1,
      ),
    ]);

    milestoneTasks.addAll([
      MilestoneTask(
        id: 'task_ms1_1',
        milestoneId: 'ms_01_sub',
        projectId: 'proj_active_01',
        title: 'Pad Footing Reinforcement & Concrete Pour',
        assigneeName: 'Nimal Bandara (Site Supervisor)',
        status: WorkTaskStatus.completed,
        progressPercent: 100,
        dueDate: DateTime.utc(2026, 5, 25),
        completedAt: DateTime.utc(2026, 5, 24),
        completionNote: 'Grade 25 ready-mix concrete poured with vibrator compaction.',
        verificationPhotos: const [
          'site/ms1_footing_rebar.jpg',
          'site/ms1_concrete_pour.jpg',
        ],
        publishedToOwner: true,
        ownerAccepted: true,
        ownerAcceptedAt: DateTime.utc(2026, 5, 26),
        rowVersion: 2,
      ),
      MilestoneTask(
        id: 'task_ms2_1',
        milestoneId: 'ms_02_super',
        projectId: 'proj_active_01',
        title: 'Ground Floor RC Columns & Staircase Casting',
        assigneeName: 'Nimal Bandara (Site Supervisor)',
        status: WorkTaskStatus.completed,
        progressPercent: 100,
        dueDate: DateTime.utc(2026, 9, 10),
        completedAt: DateTime.utc(2026, 9, 9),
        completionNote: 'Verticality verified with plumb bob; honeycombing-free finish.',
        verificationPhotos: const [
          'site/ms2_columns_plumb.jpg',
          'site/ms2_staircase_sofit.jpg',
        ],
        publishedToOwner: true,
        ownerAccepted: true,
        ownerAcceptedAt: DateTime.utc(2026, 9, 12),
        rowVersion: 2,
      ),
      MilestoneTask(
        id: 'task_ms2_2',
        milestoneId: 'ms_02_super',
        projectId: 'proj_active_01',
        title: 'First Floor Slab Reinforcement & Pond Curing',
        assigneeName: 'Eng. Kasun Perera (PM)',
        status: WorkTaskStatus.completed,
        progressPercent: 100,
        dueDate: DateTime.utc(2026, 10, 5),
        completedAt: DateTime.utc(2026, 10, 4),
        completionNote: '150mm slab cast in single pour; 14-day pond curing completed.',
        verificationPhotos: const [
          'site/ms2_slab_rebar.jpg',
          'site/ms2_slab_curing.jpg',
        ],
        publishedToOwner: true,
        ownerAccepted: false,
        clarificationThread: const [
          'ContractorPM: Structural engineer inspected reinforcement cover blocks before concrete pour.',
        ],
        rowVersion: 1,
      ),
      MilestoneTask(
        id: 'task_ms2_3',
        milestoneId: 'ms_02_super',
        projectId: 'proj_active_01',
        title: 'Ground & First Floor 6" Masonry Blockwork',
        assigneeName: 'Nimal Bandara (Site Supervisor)',
        status: WorkTaskStatus.completed,
        progressPercent: 100,
        dueDate: DateTime.utc(2026, 11, 28),
        completedAt: DateTime.utc(2026, 11, 29),
        completionNote: 'All lintels cast; door/window openings checked against Architectural Rev 3.',
        verificationPhotos: const [
          'site/ms2_blockwork_west.jpg',
        ],
        publishedToOwner: true,
        ownerAccepted: false,
        rowVersion: 1,
      ),
      // Unpublished internal task (must NOT appear in Owner view)
      MilestoneTask(
        id: 'task_ms2_internal',
        milestoneId: 'ms_02_super',
        projectId: 'proj_active_01',
        title: 'Internal Shuttering Props Return Checklist',
        assigneeName: 'Site Storekeeper',
        status: WorkTaskStatus.inProgress,
        progressPercent: 50,
        dueDate: DateTime.utc(2026, 12, 8),
        publishedToOwner: false,
        rowVersion: 1,
      ),
      MilestoneTask(
        id: 'task_ms3_1',
        milestoneId: 'ms_03_roof',
        projectId: 'proj_active_01',
        title: 'Roof Beam Shuttering & Concealed Conduit Layout',
        assigneeName: 'Nimal Bandara (Site Supervisor)',
        status: WorkTaskStatus.inProgress,
        progressPercent: 45,
        dueDate: DateTime.utc(2027, 1, 15),
        completionNote: 'Conduit drops aligned with kitchen & living lighting layout.',
        verificationPhotos: const [
          'site/ms3_conduit_layout.jpg',
        ],
        publishedToOwner: true,
        ownerAccepted: false,
        rowVersion: 1,
      ),
    ]);

    milestoneClaims.addAll([
      MilestoneClaim(
        id: 'claim_01_sub',
        projectId: 'proj_active_01',
        milestoneId: 'ms_01_sub',
        milestoneTitle: 'Stage 1: Substructure & Reinforced Foundations',
        claimNumber: 'CLM-2026-001',
        claimCategory: ClaimCategory.milestoneStage,
        claimAmount: Money.fromMajorUnits(6116000),
        plannedBaseCost: Money.fromMajorUnits(6116000),
        variationExtraCost: Money.zero(),
        unforeseenExtraCost: Money.zero(),
        supportingEvidenceTitle: 'Substructure Valuation & Cube Test Certificate',
        evidenceFiles: const [
          'CLM001_Valuation_Sheet.pdf',
          'Cube_Test_28Day_Report.pdf',
        ],
        status: ClaimStatus.paidAcknowledged,
        submittedAt: DateTime.utc(2026, 6, 22, 10, 0),
        approvedAt: DateTime.utc(2026, 6, 24, 15, 20),
        rowVersion: 3,
      ),
      MilestoneClaim(
        id: 'claim_02_super',
        projectId: 'proj_active_01',
        milestoneId: 'ms_02_super',
        milestoneTitle: 'Stage 2: Ground & First Floor RC Frame',
        claimNumber: 'CLM-2026-002',
        claimCategory: ClaimCategory.milestoneStage,
        claimAmount: Money.fromMajorUnits(8990000),
        plannedBaseCost: Money.fromMajorUnits(8340000),
        variationExtraCost: Money.fromMajorUnits(450000),
        unforeseenExtraCost: Money.fromMajorUnits(200000),
        extraCostReason:
            'Approved Variation VAR-01 (cantilever balcony reinforcement) + unforeseen dewatering pump hire during November rains.',
        supportingEvidenceTitle: 'Stage 2 QS Measurement Sheet & Steel Invoices',
        evidenceFiles: const [
          'CLM002_QS_Valuation.pdf',
          'VAR01_Approved_Addendum.pdf',
          'Dewatering_Hire_Receipt.pdf',
        ],
        status: ClaimStatus.submitted,
        submittedAt: DateTime.utc(2026, 12, 3, 11, 30),
        rowVersion: 1,
      ),
      MilestoneClaim(
        id: 'claim_03_mat',
        projectId: 'proj_active_01',
        milestoneId: 'ms_03_roof',
        milestoneTitle: 'Roof Waterproofing & PPR Pipe Material Advance',
        claimNumber: 'CLM-2026-003',
        claimCategory: ClaimCategory.materialAdvance,
        claimAmount: Money.fromMajorUnits(1450000),
        plannedBaseCost: Money.fromMajorUnits(1450000),
        variationExtraCost: Money.zero(),
        unforeseenExtraCost: Money.zero(),
        supportingEvidenceTitle: 'Supplier Pro-Forma Invoice — Waterproofing & PPR',
        evidenceFiles: const ['Supplier_ProForma_Waterproofing.pdf'],
        status: ClaimStatus.approved,
        submittedAt: DateTime.utc(2026, 12, 1, 9, 45),
        approvedAt: DateTime.utc(2026, 12, 2, 17, 0),
        rowVersion: 2,
      ),
    ]);

    externalPayments.addAll([
      ExternalPaymentRecord(
        id: 'pay_001',
        projectId: 'proj_active_01',
        claimId: 'claim_01_sub',
        amountSent: Money.fromMajorUnits(6116000),
        amountAcknowledged: Money.fromMajorUnits(6116000),
        dateSent: DateTime.utc(2026, 6, 25, 11, 10),
        paymentMethod: 'Bank Transfer',
        referenceNumber: 'COMB-20260625-88412',
        receiptDocumentName: 'CommercialBank_Slip_CLM001.pdf',
        contractorAcknowledged: true,
        acknowledgedAt: DateTime.utc(2026, 6, 26, 9, 30),
      ),
    ]);

    documents.addAll([
      ProjectDocument(
        id: 'doc_arch_01',
        projectId: 'proj_active_01',
        title: 'Ground & First Floor Architectural Working Drawings',
        category: DocumentCategory.architectural,
        revisions: [
          DocumentRevision(
            id: 'rev_arch_01_r2',
            revision: 'Rev 2.0',
            fileName: 'A-101_Working_Drawings_Rev2.pdf',
            fileUrl: 'docs/proj_active_01/A-101_Rev2.pdf',
            uploadedByName: 'Eng. Kasun Perera (PM)',
            uploadedAt: DateTime.utc(2026, 5, 10, 10, 0),
            techReviewerName: 'Archt. Dilani Silva',
            techReviewDate: DateTime.utc(2026, 5, 11, 14, 0),
            techReviewOutcome: 'Approved for Construction',
            isPublishedToOwner: true,
            isSuperseded: true,
            requiresAcknowledgement: true,
            isAcknowledgedByOwner: true,
            acknowledgedAt: DateTime.utc(2026, 5, 12, 9, 0),
          ),
          DocumentRevision(
            id: 'rev_arch_01_r3',
            revision: 'Rev 3.0',
            fileName: 'A-101_Working_Drawings_Rev3.pdf',
            fileUrl: 'docs/proj_active_01/A-101_Rev3.pdf',
            uploadedByName: 'Eng. Kasun Perera (PM)',
            uploadedAt: DateTime.utc(2026, 12, 1, 15, 20),
            techReviewerName: 'Archt. Dilani Silva',
            techReviewDate: DateTime.utc(2026, 12, 2, 10, 0),
            techReviewOutcome: 'Approved — Balcony Extension Reflected',
            isPublishedToOwner: true,
            requiresAcknowledgement: true,
            isAcknowledgedByOwner: false,
          ),
        ],
        comments: [
          DocumentComment(
            id: 'dcom_1',
            authorRole: 'ContractorPM',
            authorName: 'Eng. Kasun Perera',
            text: 'Updated master bedroom balcony projection to 1.4m per VAR-01.',
            revision: 'Rev 3.0',
            timestamp: DateTime.utc(2026, 12, 2, 10, 15),
          ),
        ],
      ),
      ProjectDocument(
        id: 'doc_struct_02',
        projectId: 'proj_active_01',
        title: 'First Floor & Roof Slab Structural Bar Bending Schedule',
        category: DocumentCategory.structural,
        revisions: [
          DocumentRevision(
            id: 'rev_struct_02_r1',
            revision: 'Rev 1.1',
            fileName: 'S-204_Slab_BBS_Rev1_1.pdf',
            fileUrl: 'docs/proj_active_01/S-204_Rev1_1.pdf',
            uploadedByName: 'Eng. Ruwan Fernando (Structural)',
            uploadedAt: DateTime.utc(2026, 9, 18, 12, 0),
            techReviewerName: 'Eng. Kasun Perera (PM)',
            techReviewDate: DateTime.utc(2026, 9, 18, 16, 0),
            techReviewOutcome: 'Verified for Site Execution',
            isPublishedToOwner: true,
            requiresAcknowledgement: true,
            isAcknowledgedByOwner: true,
            acknowledgedAt: DateTime.utc(2026, 9, 19, 8, 45),
          ),
        ],
      ),
      ProjectDocument(
        id: 'doc_mep_03',
        projectId: 'proj_active_01',
        title: 'Electrical Conduit & Solar Provision Layout',
        category: DocumentCategory.mep,
        revisions: [
          DocumentRevision(
            id: 'rev_mep_03_r1',
            revision: 'Rev 1.0',
            fileName: 'MEP-301_Electrical_Solar_Rev1.pdf',
            fileUrl: 'docs/proj_active_01/MEP-301_Rev1.pdf',
            uploadedByName: 'Eng. Kasun Perera (PM)',
            uploadedAt: DateTime.utc(2026, 12, 3, 9, 0),
            techReviewerName: 'Eng. Tharindu Jayasinghe',
            techReviewDate: DateTime.utc(2026, 12, 3, 13, 0),
            techReviewOutcome: 'Published for Owner Review',
            isPublishedToOwner: true,
            requiresAcknowledgement: true,
            isAcknowledgedByOwner: false,
          ),
        ],
      ),
      ProjectDocument(
        id: 'doc_agr_04',
        projectId: 'proj_active_01',
        title: 'Executed Construction Contract Agreement (Signed)',
        category: DocumentCategory.agreement,
        revisions: [
          DocumentRevision(
            id: 'rev_agr_04_r1',
            revision: 'v1.0 Final',
            fileName: 'BuildZync_Contract_Agreement_Thalawathugoda_v1.pdf',
            fileUrl: 'docs/proj_active_01/Agreement_v1.pdf',
            uploadedByName: 'BuildZync Contract Engine',
            uploadedAt: DateTime.utc(2026, 4, 10, 11, 45),
            techReviewOutcome: 'Mutually Confirmed',
            isPublishedToOwner: true,
            requiresAcknowledgement: false,
            isAcknowledgedByOwner: true,
            acknowledgedAt: DateTime.utc(2026, 4, 10, 11, 45),
          ),
        ],
      ),
    ]);

    decisions.addAll([
      OwnerDecisionItem(
        id: 'dec_01',
        projectId: 'proj_active_01',
        title: 'Living & Dining Floor Porcelain Tiles',
        category: 'Flooring & Finishes',
        dueDate: DateTime.utc(2026, 12, 18),
        version: 1,
        decisionResult: DecisionResult.pending,
        options: [
          DecisionOption(
            id: 'opt_lanka_matte',
            name: 'Lanka Tiles Matte 600x600 (Sandstone)',
            specification: 'Rectified porcelain · R10 slip rating · Base BOQ allowance',
            costImpact: Money.zero(),
            timeImpactDays: 0,
            imageUrl: 'assets/finishes/lanka_matte.jpg',
            isRecommended: true,
          ),
          DecisionOption(
            id: 'opt_rocell_crema',
            name: 'Rocell Crema Marfil 800x800',
            specification: 'Polished porcelain · High-gloss architectural grade',
            costImpact: Money.fromMajorUnits(420000),
            timeImpactDays: 3,
            imageUrl: 'assets/finishes/rocell_crema.jpg',
            isRecommended: false,
          ),
          DecisionOption(
            id: 'opt_italian_travertine',
            name: 'Imported Italian Travertine Look 900x900',
            specification: 'Matte textured slab · Requires 10-day import lead time',
            costImpact: Money.fromMajorUnits(890000),
            timeImpactDays: 10,
            imageUrl: 'assets/finishes/travertine.jpg',
            isRecommended: false,
          ),
        ],
      ),
      OwnerDecisionItem(
        id: 'dec_02',
        projectId: 'proj_active_01',
        title: 'Master Bath Sanitaryware Package',
        category: 'Plumbing Fixtures',
        dueDate: DateTime.utc(2026, 12, 10),
        version: 2,
        isDecided: true,
        selectedOptionId: 'opt_rocell_bath',
        selectedOptionName: 'Rocell Urban Suite (Concealed Cistern)',
        decisionResult: DecisionResult.approved,
        ownerNotes: 'Approved concealed cistern model for master suite.',
        options: [
          DecisionOption(
            id: 'opt_rocell_bath',
            name: 'Rocell Urban Suite (Concealed Cistern)',
            specification: 'Wall-hung WC + soft-close + brushed nickel mixer',
            costImpact: Money.fromMajorUnits(350000),
            timeImpactDays: 0,
            isRecommended: true,
          ),
          DecisionOption(
            id: 'opt_american_std',
            name: 'American Standard Acacia Evolution',
            specification: 'Floor-mounted rimless suite + chrome mixer',
            costImpact: Money.fromMajorUnits(210000),
            timeImpactDays: 2,
          ),
        ],
        claimStatus: DecisionClaimStatus.claimSubmitted,
        claimedAmount: Money.fromMajorUnits(350000),
      ),
      OwnerDecisionItem(
        id: 'dec_03',
        projectId: 'proj_active_01',
        title: 'Roofing Sheet & Thermal Insulation Spec',
        category: 'Roofing Materials',
        dueDate: DateTime.utc(2026, 12, 22),
        version: 1,
        decisionResult: DecisionResult.pending,
        isStandardApproval: true,
        standardMaterialName: 'Zn/Al Colorbond 0.47mm + Double Bubble Foil',
        standardSpecification:
            'AZ150 Zinc-Aluminium profile in Charcoal Grey with 8mm double-sided reflective foil insulation.',
        standardQty: 240,
        standardUnit: 'sq m',
        estimatedCost: Money.fromMajorUnits(1180000),
      ),
    ]);

    variations.addAll([
      VariationRequest(
        id: 'var_01',
        projectId: 'proj_active_01',
        originRole: 'ContractorPM',
        workItem: 'VO-01 · Solar Net-Metering Sub-DB & Conduit',
        workPackageId: 'wp_mep_01',
        description:
            'Add 5kW hybrid inverter sub-distribution board, surge protection device, and roof-to-meter DC conduit sleeves.',
        reason:
            'Provision requested during electrical rough-in before slab plastering.',
        status: VariationStatus.assessed,
        assessmentVersion: 1,
        assessedCostImpact: Money.fromMajorUnits(485000),
        assessedTimeImpactDays: 4,
        contractorNotes:
            'Includes Schneider SPD, 25mm heavy-gauge PVC conduits, and earthing rod.',
        appliedToContract: false,
        createdAt: DateTime.utc(2026, 12, 1, 9, 30),
        assessedAt: DateTime.utc(2026, 12, 2, 14, 15),
        rowVersion: 2,
      ),
      VariationRequest(
        id: 'var_02',
        projectId: 'proj_active_01',
        originRole: 'Owner',
        workItem: 'VO-02 · Courtyard Timber Pergola Extension',
        description:
            'Extend rear courtyard treated Kempas timber pergola by 1.2m with polycarbonate weather cover.',
        reason: 'Owner requested extra shaded outdoor dining space.',
        status: VariationStatus.assessmentPending,
        assessmentVersion: 1,
        appliedToContract: false,
        createdAt: DateTime.utc(2026, 12, 3, 16, 0),
        rowVersion: 1,
      ),
      VariationRequest(
        id: 'var_03',
        projectId: 'proj_active_01',
        originRole: 'ContractorPM',
        workItem: 'VO-03 · Cantilever Balcony Reinforcement Upgrade',
        description:
            'Increase balcony overhang from 1.0m to 1.4m with additional T16 top reinforcement bars.',
        reason: 'Architectural revision Rev 3.0 structural compliance.',
        status: VariationStatus.approved,
        assessmentVersion: 1,
        assessedCostImpact: Money.fromMajorUnits(450000),
        assessedTimeImpactDays: 2,
        contractorNotes: 'Approved prior to Stage 2 concrete pour.',
        appliedToContract: true,
        createdAt: DateTime.utc(2026, 10, 12, 10, 0),
        assessedAt: DateTime.utc(2026, 10, 14, 11, 0),
        rowVersion: 3,
      ),
    ]);

    handovers.addAll([
      DigitalHandover(
        id: 'ho_01',
        projectId: 'proj_active_01',
        version: 'v1.0',
        status: HandoverStatus.submitted,
        submissionDate: DateTime.utc(2026, 12, 4, 15, 0),
        checklistItems: const [
          'Final architectural & MEP walk-through completed',
          'Main DB, earthing & RCD trip test verified',
          'Roof waterproofing 48-hour ponding test passed',
          'All doors, locks & window hardware keys tagged',
          'Site debris cleared & deep cleaning completed',
        ],
        completedChecklist: const [
          'Final architectural & MEP walk-through completed',
          'Main DB, earthing & RCD trip test verified',
          'Roof waterproofing 48-hour ponding test passed',
          'All doors, locks & window hardware keys tagged',
        ],
        warrantyDocuments: const [
          'Waterproofing_10Yr_Warranty_Apex.pdf',
          'Electrical_Switchgear_Warranty_Card.pdf',
        ],
        manualDocuments: const [
          'Homeowner_MEP_Maintenance_Manual.pdf',
        ],
        asBuiltDocuments: const [
          'AsBuilt_Architectural_Plans_Final.pdf',
          'AsBuilt_Plumbing_Electrical_Layout.pdf',
        ],
        outstandingDefects: const [
          'Touch-up matte emulsion paint on stairwell skirting (scheduled prior to final sign-off)',
        ],
        rowVersion: 1,
      ),
    ]);

    messages.addAll([
      ChatMessage(
        id: 'msg_01',
        projectId: 'proj_active_01',
        senderName: 'Eng. Kasun Perera',
        senderRole: 'ContractorPM',
        text:
            'Good morning Mr. Amal, Stage 2 RC frame valuation CLM-2026-002 and updated Rev 3.0 drawings have been published for your review.',
        linkedRecordType: 'Document',
        linkedRecordId: 'doc_arch_01',
        timestamp: DateTime.utc(2026, 12, 2, 10, 30),
      ),
      ChatMessage(
        id: 'msg_02',
        projectId: 'proj_active_01',
        senderName: 'Amal Wickramasinghe',
        senderRole: 'Owner',
        text:
            'Thank you Kasun. I have reviewed the drawings and will check the living room porcelain tile options this afternoon.',
        timestamp: DateTime.utc(2026, 12, 2, 14, 10),
      ),
      ChatMessage(
        id: 'msg_03',
        projectId: 'proj_active_01',
        senderName: 'Eng. Kasun Perera',
        senderRole: 'ContractorPM',
        text:
            'Please also inspect Variation VO-01 for the solar net-metering sub-DB so our electrician can lay the sleeves before plastering.',
        attachmentName: 'VO-01_Solar_Conduit_Quote.pdf',
        linkedRecordType: 'Variation',
        linkedRecordId: 'var_01',
        timestamp: DateTime.utc(2026, 12, 3, 9, 45),
      ),
    ]);

    notifications.addAll([
      AppNotification(
        id: 'notif_01',
        title: 'Finish Selection Due: Living & Dining Tiles',
        message:
            'Apex Heritage Builders curated 3 tile options for your sign-off.',
        category: NotificationCategory.approvals,
        targetRoute: '/project/proj_active_01/actions/decisions/dec_01',
        relatedEntityId: 'dec_01',
        timestamp: DateTime.utc(2026, 12, 4, 8, 30),
        isRead: false,
      ),
      AppNotification(
        id: 'notif_02',
        title: 'Variation VO-01 Assessed (+LKR 485,000)',
        message:
            'Solar Net-Metering Sub-DB variation has been priced and awaits your formal decision.',
        category: NotificationCategory.approvals,
        targetRoute: '/project/proj_active_01/actions/variations/var_01',
        relatedEntityId: 'var_01',
        timestamp: DateTime.utc(2026, 12, 3, 14, 20),
        isRead: false,
      ),
      AppNotification(
        id: 'notif_03',
        title: 'Stage 2 Claim Submitted (CLM-2026-002)',
        message:
            'LKR 8,990,000 milestone claim submitted with QS valuation sheet.',
        category: NotificationCategory.finance,
        targetRoute: '/project/proj_active_01/finance/claim/claim_02_super',
        relatedEntityId: 'claim_02_super',
        timestamp: DateTime.utc(2026, 12, 3, 11, 35),
        isRead: false,
      ),
      AppNotification(
        id: 'notif_04',
        title: 'Digital Handover Package v1.0 Published',
        message:
            'Inspect checklist, warranties, and as-built drawings to acknowledge handover.',
        category: NotificationCategory.handover,
        targetRoute: '/project/proj_active_01/actions/handover',
        relatedEntityId: 'ho_01',
        timestamp: DateTime.utc(2026, 12, 4, 15, 5),
        isRead: false,
      ),
      AppNotification(
        id: 'notif_05',
        title: 'Stage 2 Task Photos Ready for Inspection',
        message:
            'First floor beam & slab reinforcement photos published by PM.',
        category: NotificationCategory.progress,
        targetRoute: '/project/proj_active_01/progress/ms_02_super',
        relatedEntityId: 'ms_02_super',
        timestamp: DateTime.utc(2026, 12, 1, 16, 0),
        isRead: true,
      ),
      AppNotification(
        id: 'notif_06',
        title: '2 Competitive Quotes Received for Kandy Villa',
        message:
            'Compare itemized BOQs in Quotation Inbox for Kandy Hillside Villa.',
        category: NotificationCategory.tender,
        targetRoute: '/project/proj_tender_02/tenders/quotes',
        relatedEntityId: 'proj_tender_02',
        timestamp: DateTime.utc(2026, 11, 29, 12, 0),
        isRead: true,
      ),
    ]);
  }
}
