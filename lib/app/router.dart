import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../shared/widgets/feature_placeholder_screen.dart';
import 'app_routes.dart';
import 'app_shell.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();
final GlobalKey<NavigatorState> _shellNavigatorKey =
    GlobalKey<NavigatorState>();

const List<String> _workspaceTabNames = [
  'Overview',
  'Progress',
  'Documents',
  'Finance',
  'Actions',
];

const List<String> _workspaceTabScreenIds = [
  'OWN-SCR-018',
  'OWN-SCR-019',
  'OWN-SCR-021',
  'OWN-SCR-023',
  'OWN-SCR-025',
];

/// Root [GoRouter] provider aligned to the 33 approved Owner screens (`OWN-SCR-001`..`033`).
final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: AppRoutes.start,
    routes: [
      GoRoute(
        path: AppRoutes.projectsAlias,
        redirect: (context, state) => AppRoutes.myProjects,
      ),
      GoRoute(
        path: AppRoutes.start,
        builder: (context, state) => const FeaturePlaceholderScreen(
          screenId: 'OWN-SCR-001',
          title: 'BuildZync Owner',
          subtitle: 'Brand Splash & Start Screen placeholder.',
          showAppBar: false,
          links: [
            PlaceholderRouteLink(
              label: 'Continue to Language Selection',
              location: AppRoutes.language,
              isPrimary: true,
              useGo: true,
            ),
            PlaceholderRouteLink(
              label: 'Go to Welcome Gate',
              location: AppRoutes.welcome,
              useGo: true,
            ),
          ],
        ),
      ),
      GoRoute(
        path: AppRoutes.language,
        builder: (context, state) => const FeaturePlaceholderScreen(
          screenId: 'OWN-SCR-002',
          title: 'Language Selection',
          subtitle: 'Trilingual onboarding (English / தமிழ் / සිංහල).',
          links: [
            PlaceholderRouteLink(
              label: 'Continue to Welcome',
              location: AppRoutes.welcome,
              isPrimary: true,
              useGo: true,
            ),
          ],
        ),
      ),
      GoRoute(
        path: AppRoutes.welcome,
        builder: (context, state) => FeaturePlaceholderScreen(
          screenId: 'OWN-SCR-003',
          title: 'Welcome & Guest Entry',
          subtitle: 'Browse CIDA-verified contractors as guest or sign in.',
          links: [
            const PlaceholderRouteLink(
              label: 'Explore Contractors (Guest)',
              location: AppRoutes.explore,
              isPrimary: true,
              useGo: true,
            ),
            PlaceholderRouteLink(
              label: 'Sign In / Register',
              location: AppRoutes.authPath(),
            ),
          ],
        ),
      ),
      GoRoute(
        path: AppRoutes.auth,
        builder: (context, state) {
          final mode = state.uri.queryParameters['mode'] ?? 'login';
          return FeaturePlaceholderScreen(
            screenId: 'OWN-SCR-004',
            title: 'Auth Workspace',
            subtitle: 'Google OIDC, Owner login, registration, OTP & recovery.',
            routeParams: {'mode': mode},
            links: const [
              PlaceholderRouteLink(
                label: 'Enter Owner Home',
                location: AppRoutes.home,
                isPrimary: true,
                useGo: true,
              ),
            ],
          );
        },
      ),
      GoRoute(
        path: AppRoutes.notifications,
        builder: (context, state) => const FeaturePlaceholderScreen(
          screenId: 'OWN-SCR-032',
          title: 'Notification Centre',
          subtitle: 'Tender, progress, finance, approvals & handover alerts.',
        ),
      ),
      GoRoute(
        path: AppRoutes.account,
        builder: (context, state) => const FeaturePlaceholderScreen(
          screenId: 'OWN-SCR-033',
          title: 'Account & App Settings',
          subtitle: 'Owner profile, language preferences & linked identities.',
        ),
      ),
      GoRoute(
        path: AppRoutes.contractorProfile,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return FeaturePlaceholderScreen(
            screenId: 'OWN-SCR-007',
            title: 'Contractor Public Profile',
            subtitle: 'Verified credentials, portfolio & Owner reviews.',
            routeParams: {'contractorId': id},
            links: [
              PlaceholderRouteLink(
                label: 'Request Direct Quote',
                location: AppRoutes.contractorDirectIntakePath(id),
                isPrimary: true,
              ),
            ],
          );
        },
      ),
      GoRoute(
        path: AppRoutes.contractorDirectIntake,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return FeaturePlaceholderScreen(
            screenId: 'OWN-SCR-008',
            title: 'Direct Contractor Quote Request',
            subtitle: 'Direct RFQ intake and draft resume.',
            routeParams: {'contractorId': id},
          );
        },
      ),
      GoRoute(
        path: AppRoutes.projectCreateBasic,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? 'new';
          return FeaturePlaceholderScreen(
            screenId: 'OWN-SCR-010',
            title: 'Project Intake — Basic Scope',
            subtitle:
                'Step 1: Project category, district, scope & attachments.',
            routeParams: {'projectId': id},
          );
        },
      ),
      GoRoute(
        path: AppRoutes.projectCreateFinance,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return FeaturePlaceholderScreen(
            screenId: 'OWN-SCR-011',
            title: 'Project Intake — Budget & Timeline',
            subtitle: 'Step 2: Budget disclosure, start date & duration.',
            routeParams: {'projectId': id},
          );
        },
      ),
      GoRoute(
        path: AppRoutes.projectDraftReadiness,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return FeaturePlaceholderScreen(
            screenId: 'OWN-SCR-012',
            title: 'Project Draft Readiness',
            subtitle: 'Sourcing gate before sending private tender.',
            routeParams: {'projectId': id},
          );
        },
      ),
      GoRoute(
        path: AppRoutes.tenderComposer,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return FeaturePlaceholderScreen(
            screenId: 'OWN-SCR-013',
            title: 'Tender Composer',
            subtitle:
                'Invite 2–3 contractors and select shared project documents.',
            routeParams: {'projectId': id},
          );
        },
      ),
      GoRoute(
        path: AppRoutes.tenders,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return FeaturePlaceholderScreen(
            screenId: 'OWN-SCR-014',
            title: 'Tender Tracking',
            subtitle: 'Track invitation responses, addenda & deadlines.',
            routeParams: {'projectId': id},
          );
        },
      ),
      GoRoute(
        path: AppRoutes.tenderTracking,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return FeaturePlaceholderScreen(
            screenId: 'OWN-SCR-014',
            title: 'Tender Tracking',
            subtitle: 'Track invitation responses, addenda & deadlines.',
            routeParams: {'projectId': id},
          );
        },
      ),
      GoRoute(
        path: AppRoutes.quotationInbox,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return FeaturePlaceholderScreen(
            screenId: 'OWN-SCR-015',
            title: 'Quotation Inbox & Comparison',
            subtitle: 'Compare received BOQ quotations side-by-side.',
            routeParams: {'projectId': id},
          );
        },
      ),
      GoRoute(
        path: AppRoutes.quotationDetail,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          final quoteId = state.pathParameters['quoteId'] ?? '';
          return FeaturePlaceholderScreen(
            screenId: 'OWN-SCR-016',
            title: 'Quotation BOQ Detail',
            subtitle:
                'Line-item BOQ breakdown, unpriced items & clarifications.',
            routeParams: {'projectId': id, 'quoteId': quoteId},
          );
        },
      ),
      GoRoute(
        path: AppRoutes.quotationShortcut,
        builder: (context, state) {
          final quoteId = state.pathParameters['quoteId'] ?? '';
          return FeaturePlaceholderScreen(
            screenId: 'OWN-SCR-016',
            title: 'Quotation BOQ Detail',
            subtitle:
                'Line-item BOQ breakdown, unpriced items & clarifications.',
            routeParams: {'quoteId': quoteId},
          );
        },
      ),
      GoRoute(
        path: AppRoutes.agreementSelect,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          final quoteId = state.pathParameters['quoteId'] ?? '';
          return FeaturePlaceholderScreen(
            screenId: 'OWN-SCR-017',
            title: 'Agreement Review & Dual Confirmation',
            subtitle: 'Review immutable contract terms & record confirmation.',
            routeParams: {'projectId': id, 'quoteId': quoteId},
          );
        },
      ),
      GoRoute(
        path: AppRoutes.agreementDirect,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return FeaturePlaceholderScreen(
            screenId: 'OWN-SCR-017',
            title: 'Agreement Review (Direct)',
            subtitle: 'Review direct agreement terms & dual confirmation.',
            routeParams: {'projectId': id},
          );
        },
      ),
      GoRoute(
        path: AppRoutes.projectWorkspace,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          final rawTab = int.tryParse(state.uri.queryParameters['tab'] ?? '0');
          final tabIndex = (rawTab ?? 0).clamp(0, 4);
          return FeaturePlaceholderScreen(
            screenId: _workspaceTabScreenIds[tabIndex],
            title: 'Project Workspace — ${_workspaceTabNames[tabIndex]}',
            subtitle: 'Active Owner workspace (5-tab execution shell).',
            routeParams: {'projectId': id, 'tab': '$tabIndex'},
          );
        },
      ),
      GoRoute(
        path: AppRoutes.milestoneDetail,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          final msId = state.pathParameters['msId'] ?? '';
          return FeaturePlaceholderScreen(
            screenId: 'OWN-SCR-020',
            title: 'Milestone & Task Inspection',
            subtitle:
                'Inspect PM-published photos, accept tasks or flag defects.',
            routeParams: {'projectId': id, 'milestoneId': msId},
          );
        },
      ),
      GoRoute(
        path: AppRoutes.milestoneDetailAlias,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          final msId = state.pathParameters['msId'] ?? '';
          return FeaturePlaceholderScreen(
            screenId: 'OWN-SCR-020',
            title: 'Milestone & Task Inspection',
            subtitle:
                'Inspect PM-published photos, accept tasks or flag defects.',
            routeParams: {'projectId': id, 'milestoneId': msId},
          );
        },
      ),
      GoRoute(
        path: AppRoutes.documentDetail,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          final docId = state.pathParameters['docId'] ?? '';
          return FeaturePlaceholderScreen(
            screenId: 'OWN-SCR-022',
            title: 'Document Revision Detail',
            subtitle: 'Preview published revisions and record acknowledgement.',
            routeParams: {'projectId': id, 'documentId': docId},
          );
        },
      ),
      GoRoute(
        path: AppRoutes.claimDetail,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          final claimId = state.pathParameters['claimId'] ?? '';
          return FeaturePlaceholderScreen(
            screenId: 'OWN-SCR-024',
            title: 'Milestone Claim & Payment Proof',
            subtitle:
                'Review claim breakdown, approve/reject, or attach bank slip.',
            routeParams: {'projectId': id, 'claimId': claimId},
          );
        },
      ),
      GoRoute(
        path: AppRoutes.ownerDecisions,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return FeaturePlaceholderScreen(
            screenId: 'OWN-SCR-026',
            title: 'Owner Decision Centre',
            subtitle:
                'Curated finish packages and standard material approvals.',
            routeParams: {'projectId': id},
          );
        },
      ),
      GoRoute(
        path: AppRoutes.finishDecisionDetail,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          final decId = state.pathParameters['decId'] ?? '';
          return FeaturePlaceholderScreen(
            screenId: 'OWN-SCR-027',
            title: 'Finish / Material Decision Detail',
            subtitle: 'Select curated option and record advance remittance.',
            routeParams: {'projectId': id, 'decisionId': decId},
          );
        },
      ),
      GoRoute(
        path: AppRoutes.variations,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return FeaturePlaceholderScreen(
            screenId: 'OWN-SCR-028',
            title: 'Scope Variations',
            subtitle: 'Review and request contract scope variations.',
            routeParams: {'projectId': id},
          );
        },
      ),
      GoRoute(
        path: AppRoutes.variationDetail,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          final varId = state.pathParameters['varId'] ?? '';
          return FeaturePlaceholderScreen(
            screenId: 'OWN-SCR-029',
            title: 'Variation Detail & Decision',
            subtitle: 'Inspect cost/schedule impact & approve or reject.',
            routeParams: {'projectId': id, 'variationId': varId},
          );
        },
      ),
      GoRoute(
        path: AppRoutes.projectMessages,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return FeaturePlaceholderScreen(
            screenId: 'OWN-SCR-030',
            title: 'Project Messages',
            subtitle:
                'Confirmation-gated Owner–Contractor communication thread.',
            routeParams: {'projectId': id},
          );
        },
      ),
      GoRoute(
        path: AppRoutes.digitalHandover,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return FeaturePlaceholderScreen(
            screenId: 'OWN-SCR-031',
            title: 'Digital Handover & Review',
            subtitle:
                'Certify completion, return for rectification, or review firm.',
            routeParams: {'projectId': id},
          );
        },
      ),

      // Global 3-Tab Shell (OWN-SCR-005, 006, 009)
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) => GlobalShellScaffold(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.home,
            builder: (context, state) => FeaturePlaceholderScreen(
              screenId: 'OWN-SCR-005',
              title: 'Owner Home Dashboard',
              subtitle:
                  'Portfolio KPIs, pending Owner actions & active projects.',
              showAppBar: false,
              links: [
                PlaceholderRouteLink(
                  label: 'Create Project (Step 1)',
                  location: AppRoutes.projectCreateBasicPath(),
                  isPrimary: true,
                ),
              ],
            ),
          ),
          GoRoute(
            path: AppRoutes.explore,
            builder: (context, state) => const FeaturePlaceholderScreen(
              screenId: 'OWN-SCR-006',
              title: 'Contractor Directory',
              subtitle:
                  'Search & filter CIDA-verified residential contractors.',
              showAppBar: false,
            ),
          ),
          GoRoute(
            path: AppRoutes.myProjects,
            builder: (context, state) => FeaturePlaceholderScreen(
              screenId: 'OWN-SCR-009',
              title: 'My Projects Portfolio',
              subtitle:
                  'Draft, tendering, awarded, active & completed projects.',
              showAppBar: false,
              links: [
                PlaceholderRouteLink(
                  label: 'Start New Project',
                  location: AppRoutes.projectCreateBasicPath(),
                  isPrimary: true,
                ),
              ],
            ),
          ),
        ],
      ),
    ],
  );
});
