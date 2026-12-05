/// Canonical Owner GoRouter path constants and URI builders (`OWN-SCR-001`..`033`).
///
/// Standalone Snag routes (`/snags`, `/issues`) are intentionally excluded per
/// Owner URS v2.2 & `BZ-RULE-FLUTTER-001`.
abstract final class AppRoutes {
  // Onboarding & Auth (OWN-SCR-001..004)
  static const String start = '/start';
  static const String language = '/language';
  static const String welcome = '/welcome';
  static const String auth = '/auth';

  // Global 3-Tab Shell (OWN-SCR-005, 006, 009)
  static const String home = '/home';
  static const String explore = '/explore';
  static const String myProjects = '/my-projects';
  static const String projectsAlias = '/projects';

  // Global Utility (OWN-SCR-032, 033)
  static const String notifications = '/notifications';
  static const String account = '/account';

  // Contractor Discovery & Direct Intake (OWN-SCR-007, 008)
  static const String contractorProfile = '/contractor/:id';
  static const String contractorDirectIntake = '/contractor/:id/direct-intake';

  // Project Intake & Tendering (OWN-SCR-010..017)
  static const String projectCreateBasic = '/project/:id/create/basic';
  static const String projectCreateFinance = '/project/:id/create/finance';
  static const String projectDraftReadiness = '/project/:id/draft-readiness';
  static const String tenderComposer = '/project/:id/tenders/composer';
  static const String tenders = '/project/:id/tenders';
  static const String tenderTracking = '/project/:id/tenders/tracking';
  static const String quotationInbox = '/project/:id/tenders/quotes';
  static const String quotationDetail = '/project/:id/tenders/quotes/:quoteId';
  static const String quotationShortcut = '/quotation/:quoteId';
  static const String agreementSelect =
      '/project/:id/agreement/select/:quoteId';
  static const String agreementDirect = '/project/:id/agreement/direct';

  // Active Project Workspace & Drill-downs (OWN-SCR-018..031)
  static const String projectWorkspace = '/project/:id/workspace';
  static const String milestoneDetail = '/project/:id/progress/:msId';
  static const String milestoneDetailAlias =
      '/project/:id/progress/milestone/:msId';
  static const String documentDetail = '/project/:id/documents/:docId';
  static const String claimDetail = '/project/:id/finance/claim/:claimId';
  static const String ownerDecisions = '/project/:id/actions/decisions';
  static const String finishDecisionDetail =
      '/project/:id/actions/decisions/:decId';
  static const String variations = '/project/:id/actions/variations';
  static const String variationDetail =
      '/project/:id/actions/variations/:varId';
  static const String projectMessages = '/project/:id/actions/messages';
  static const String digitalHandover = '/project/:id/actions/handover';

  // Typed URI helpers
  static String authPath({String mode = 'login'}) => '/auth?mode=$mode';
  static String authResetPasswordPath({String? token}) =>
      token != null && token.isNotEmpty
      ? '/auth?mode=reset-password&token=${Uri.encodeQueryComponent(token)}'
      : '/auth?mode=reset-password';
  static String contractorProfilePath(String contractorId) =>
      '/contractor/$contractorId';
  static String contractorDirectIntakePath(String contractorId) =>
      '/contractor/$contractorId/direct-intake';
  static String projectCreateBasicPath({String projectId = 'new'}) =>
      '/project/$projectId/create/basic';
  static String projectCreateFinancePath(String projectId) =>
      '/project/$projectId/create/finance';
  static String projectDraftReadinessPath(String projectId) =>
      '/project/$projectId/draft-readiness';
  static String tenderComposerPath(String projectId) =>
      '/project/$projectId/tenders/composer';
  static String tenderTrackingPath(String projectId) =>
      '/project/$projectId/tenders/tracking';
  static String quotationInboxPath(String projectId) =>
      '/project/$projectId/tenders/quotes';
  static String quotationDetailPath(String projectId, String quoteId) =>
      '/project/$projectId/tenders/quotes/$quoteId';
  static String agreementSelectPath(String projectId, String quoteId) =>
      '/project/$projectId/agreement/select/$quoteId';
  static String projectWorkspacePath(String projectId, {int tab = 0}) =>
      '/project/$projectId/workspace?tab=$tab';
  static String milestoneDetailPath(String projectId, String milestoneId) =>
      '/project/$projectId/progress/$milestoneId';
  static String documentDetailPath(String projectId, String documentId) =>
      '/project/$projectId/documents/$documentId';
  static String claimDetailPath(String projectId, String claimId) =>
      '/project/$projectId/finance/claim/$claimId';
  static String ownerDecisionsPath(String projectId) =>
      '/project/$projectId/actions/decisions';
  static String finishDecisionDetailPath(String projectId, String decisionId) =>
      '/project/$projectId/actions/decisions/$decisionId';
  static String variationsPath(String projectId) =>
      '/project/$projectId/actions/variations';
  static String variationDetailPath(String projectId, String variationId) =>
      '/project/$projectId/actions/variations/$variationId';
  static String projectMessagesPath(String projectId) =>
      '/project/$projectId/actions/messages';
  static String digitalHandoverPath(String projectId) =>
      '/project/$projectId/actions/handover';
}
