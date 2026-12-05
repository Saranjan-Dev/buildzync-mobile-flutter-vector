import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/localization/app_locale.dart';
import '../core/state/session_provider.dart';
import '../features/auth/application/auth_notifier.dart';
import '../features/auth/presentation/auth_workspace_screen.dart';
import '../features/auth/presentation/language_selection_screen.dart';
import '../features/auth/presentation/start_screen.dart';
import '../features/auth/presentation/welcome_screen.dart';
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

/// Bridges Riverpod [sessionProvider] auth changes into GoRouter `refreshListenable`
/// without rebuilding the [GoRouter] instance itself.
final class _SessionRouterRefreshNotifier extends ChangeNotifier {
  void notifyAuthStateChanged() {
    notifyListeners();
  }
}

bool _isPublicAuthEntryPath(String path) {
  return path == AppRoutes.start ||
      path == AppRoutes.language ||
      path == AppRoutes.welcome ||
      path == AppRoutes.auth;
}

bool _isGuestPermittedPath(String path) {
  if (path == AppRoutes.explore || path == AppRoutes.account) {
    return true;
  }
  if (path.startsWith('/contractor/') && !path.endsWith('/direct-intake')) {
    final segments = Uri.parse(path).pathSegments;
    return segments.length == 2 && segments.first == 'contractor';
  }
  return false;
}

/// Evaluates authentication and guest boundaries for every navigation event.
String? evaluateAuthRedirect({
  required SessionState session,
  required GoRouterState state,
}) {
  final path = state.uri.path;

  if (session.isAuthenticated) {
    if (path == AppRoutes.start ||
        path == AppRoutes.welcome ||
        path == AppRoutes.auth) {
      final fromParam = state.uri.queryParameters['from'];
      if (SessionNotifier.isSafeInternalRoute(fromParam)) {
        return fromParam;
      }
      if (SessionNotifier.isSafeInternalRoute(session.intendedRoute)) {
        return session.intendedRoute;
      }
      return AppRoutes.home;
    }
    return null;
  }

  if (_isPublicAuthEntryPath(path)) {
    return null;
  }

  if (_isGuestPermittedPath(path)) {
    return session.isGuest ? null : AppRoutes.welcome;
  }

  final fromEncoded = Uri.encodeQueryComponent(state.uri.toString());
  return '${AppRoutes.authPath(mode: 'login')}&from=$fromEncoded';
}

/// Root [GoRouter] provider aligned to the 33 approved Owner screens (`OWN-SCR-001`..`033`).
final routerProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _SessionRouterRefreshNotifier();

  ref.listen<SessionState>(sessionProvider, (previous, next) {
    if (previous?.isAuthenticated != next.isAuthenticated ||
        previous?.isGuest != next.isGuest) {
      refreshNotifier.notifyAuthStateChanged();
    }
  });
  ref.onDispose(refreshNotifier.dispose);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: AppRoutes.start,
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final session = ref.read(sessionProvider);
      return evaluateAuthRedirect(session: session, state: state);
    },
    routes: [
      GoRoute(
        path: AppRoutes.projectsAlias,
        redirect: (context, state) => AppRoutes.myProjects,
      ),
      GoRoute(
        path: AppRoutes.start,
        builder: (context, state) => const StartScreen(),
      ),
      GoRoute(
        path: AppRoutes.language,
        builder: (context, state) => const LanguageSelectionScreen(),
      ),
      GoRoute(
        path: AppRoutes.welcome,
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.auth,
        builder: (context, state) {
          final mode = state.uri.queryParameters['mode'] ?? 'login';
          final from = state.uri.queryParameters['from'];
          return AuthWorkspaceScreen(
            initialMode: mode,
            redirectFrom: from,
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
        builder: (context, state) {
          return Consumer(
            builder: (context, ref, _) {
              final session = ref.watch(sessionProvider);
              final locale = AppLocale.fromCode(session.localeCode);
              return FeaturePlaceholderScreen(
                screenId: 'OWN-SCR-033',
                title: 'Account & App Settings',
                subtitle: session.isAuthenticated
                    ? 'Signed in as ${session.user?.name ?? 'Owner'} (${session.user?.email ?? ''}).'
                    : 'Guest browsing mode. Sign in to unlock projects and quotes.',
                routeParams: {
                  'mode': session.isAuthenticated ? 'Authenticated' : 'Guest',
                  'language': locale.displayLabel,
                },
                links: [
                  const PlaceholderRouteLink(
                    label: 'Change App Language',
                    location: AppRoutes.language,
                  ),
                  if (session.isAuthenticated)
                    PlaceholderRouteLink(
                      label: 'Sign Out',
                      isPrimary: true,
                      onPressed: () {
                        ref.read(authNotifierProvider.notifier).signOut();
                      },
                    )
                  else
                    PlaceholderRouteLink(
                      label: 'Sign In / Register',
                      location: AppRoutes.authPath(),
                      isPrimary: true,
                    ),
                ],
              );
            },
          );
        },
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
            builder: (context, state) {
              return Consumer(
                builder: (context, ref, _) {
                  final session = ref.watch(sessionProvider);
                  final locale = AppLocale.fromCode(session.localeCode);
                  return FeaturePlaceholderScreen(
                    screenId: 'OWN-SCR-005',
                    title: 'Owner Home Dashboard',
                    subtitle:
                        'Portfolio KPIs, pending Owner actions & active projects.',
                    showAppBar: false,
                    routeParams: {
                      'owner': session.user?.name ?? 'Project Owner',
                      'email': session.user?.email ?? '',
                      'locale': locale.displayLabel,
                    },
                    links: [
                      PlaceholderRouteLink(
                        label: 'Create Project (Step 1)',
                        location: AppRoutes.projectCreateBasicPath(),
                        isPrimary: true,
                      ),
                      PlaceholderRouteLink(
                        label: 'Sign Out',
                        onPressed: () {
                          ref.read(authNotifierProvider.notifier).signOut();
                        },
                      ),
                    ],
                  );
                },
              );
            },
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
