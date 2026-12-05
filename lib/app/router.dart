import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/state/session_provider.dart';
import '../features/account/presentation/account_settings_screen.dart';
import '../features/agreement/presentation/agreement_review_screen.dart';
import '../features/approvals/presentation/finish_decision_detail_screen.dart';
import '../features/approvals/presentation/owner_decision_centre_screen.dart';
import '../features/auth/presentation/auth_workspace_screen.dart';
import '../features/auth/presentation/language_selection_screen.dart';
import '../features/auth/presentation/start_screen.dart';
import '../features/auth/presentation/welcome_screen.dart';
import '../features/dashboard/presentation/home_screen.dart';
import '../features/discovery/presentation/contractor_directory_screen.dart';
import '../features/discovery/presentation/contractor_profile_screen.dart';
import '../features/discovery/presentation/direct_contractor_intake_screen.dart';
import '../features/documents/presentation/document_detail_screen.dart';
import '../features/finance/presentation/milestone_claim_detail_screen.dart';
import '../features/handover/presentation/digital_handover_screen.dart';
import '../features/messages/presentation/project_messages_screen.dart';
import '../features/notifications/presentation/notification_centre_screen.dart';
import '../features/progress/presentation/milestone_detail_screen.dart';
import '../features/projects/presentation/create_project_basic_screen.dart';
import '../features/projects/presentation/create_project_finance_screen.dart';
import '../features/projects/presentation/my_projects_screen.dart';
import '../features/projects/presentation/project_draft_readiness_screen.dart';
import '../features/quotations/presentation/quotation_detail_screen.dart';
import '../features/quotations/presentation/quotation_inbox_screen.dart';
import '../features/tenders/presentation/tender_composer_screen.dart';
import '../features/tenders/presentation/tender_tracking_screen.dart';
import '../features/variations/presentation/variation_detail_screen.dart';
import '../features/variations/presentation/variation_list_screen.dart';
import '../features/workspace/presentation/project_workspace_overview_screen.dart';
import 'app_routes.dart';
import 'app_shell.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();
final GlobalKey<NavigatorState> _shellNavigatorKey =
    GlobalKey<NavigatorState>();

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
          final token = state.uri.queryParameters['token'];
          return AuthWorkspaceScreen(
            initialMode: mode,
            redirectFrom: from,
            initialToken: token,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.notifications,
        builder: (context, state) => const NotificationCentreScreen(),
      ),
      GoRoute(
        path: AppRoutes.account,
        builder: (context, state) => const AccountSettingsScreen(),
      ),
      GoRoute(
        path: AppRoutes.contractorProfile,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return ContractorProfileScreen(contractorId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.contractorDirectIntake,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return DirectContractorIntakeScreen(contractorId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.projectCreateBasic,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? 'new';
          return CreateProjectBasicScreen(projectId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.projectCreateFinance,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return CreateProjectFinanceScreen(projectId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.projectDraftReadiness,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return ProjectDraftReadinessScreen(projectId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.tenderComposer,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return TenderComposerScreen(projectId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.tenders,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return TenderTrackingScreen(projectId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.tenderTracking,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return TenderTrackingScreen(projectId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.quotationInbox,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return QuotationInboxScreen(projectId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.quotationDetail,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          final quoteId = state.pathParameters['quoteId'] ?? '';
          return QuotationDetailScreen(projectId: id, quotationId: quoteId);
        },
      ),
      GoRoute(
        path: AppRoutes.quotationShortcut,
        builder: (context, state) {
          final quoteId = state.pathParameters['quoteId'] ?? '';
          return QuotationDetailScreen(quotationId: quoteId);
        },
      ),
      GoRoute(
        path: AppRoutes.agreementSelect,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          final quoteId = state.pathParameters['quoteId'] ?? '';
          return AgreementReviewScreen(projectId: id, quotationId: quoteId);
        },
      ),
      GoRoute(
        path: AppRoutes.agreementDirect,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return AgreementReviewScreen(projectId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.projectWorkspace,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          final rawTab = int.tryParse(state.uri.queryParameters['tab'] ?? '0');
          final tabIndex = (rawTab ?? 0).clamp(0, 4);
          return ProjectWorkspaceOverviewScreen(
            projectId: id,
            initialTabIndex: tabIndex,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.milestoneDetail,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          final msId = state.pathParameters['msId'] ?? '';
          return MilestoneDetailScreen(projectId: id, milestoneId: msId);
        },
      ),
      GoRoute(
        path: AppRoutes.milestoneDetailAlias,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          final msId = state.pathParameters['msId'] ?? '';
          return MilestoneDetailScreen(projectId: id, milestoneId: msId);
        },
      ),
      GoRoute(
        path: AppRoutes.documentDetail,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          final docId = state.pathParameters['docId'] ?? '';
          return DocumentDetailScreen(projectId: id, documentId: docId);
        },
      ),
      GoRoute(
        path: AppRoutes.claimDetail,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          final claimId = state.pathParameters['claimId'] ?? '';
          return MilestoneClaimDetailScreen(projectId: id, claimId: claimId);
        },
      ),
      GoRoute(
        path: AppRoutes.ownerDecisions,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return OwnerDecisionCentreScreen(projectId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.finishDecisionDetail,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          final decId = state.pathParameters['decId'] ?? '';
          return FinishDecisionDetailScreen(projectId: id, decisionId: decId);
        },
      ),
      GoRoute(
        path: AppRoutes.variations,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return VariationListScreen(projectId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.variationDetail,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          final varId = state.pathParameters['varId'] ?? '';
          return VariationDetailScreen(projectId: id, variationId: varId);
        },
      ),
      GoRoute(
        path: AppRoutes.projectMessages,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return ProjectMessagesScreen(projectId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.digitalHandover,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return DigitalHandoverScreen(projectId: id);
        },
      ),

      // Global 3-Tab Shell (OWN-SCR-005, 006, 009)
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) => GlobalShellScaffold(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.home,
            builder: (context, state) => const HomeScreen(),
          ),
          GoRoute(
            path: AppRoutes.explore,
            builder: (context, state) => const ContractorDirectoryScreen(),
          ),
          GoRoute(
            path: AppRoutes.myProjects,
            builder: (context, state) => const MyProjectsScreen(),
          ),
        ],
      ),
    ],
  );
});
