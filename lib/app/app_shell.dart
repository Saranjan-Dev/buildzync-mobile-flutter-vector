import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/localization/app_strings.dart';
import '../core/state/session_provider.dart';
import '../core/theme/app_theme.dart';
import '../features/dashboard/application/dashboard_provider.dart';
import '../features/notifications/application/notification_provider.dart';
import '../shared/widgets/global_app_header.dart';
import 'app_routes.dart';

/// Persistent 3-destination navigation shell (`Home`, `Explore`, `My Projects`).
class GlobalShellScaffold extends ConsumerWidget {
  const GlobalShellScaffold({super.key, required this.child});

  final Widget child;

  static int _indexForPath(String path) {
    if (path.startsWith(AppRoutes.explore)) return 1;
    if (path.startsWith(AppRoutes.myProjects)) return 2;
    return 0;
  }

  static String _titleForIndex(int index, AppStrings strings) {
    return switch (index) {
      1 => strings.shellExploreTitle,
      2 => strings.shellProjectsTitle,
      _ => strings.shellHomeTitle,
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentPath = GoRouterState.of(context).uri.path;
    final currentIndex = _indexForPath(currentPath);
    final session = ref.watch(sessionProvider);
    final strings = AppStrings.of(session.localeCode);
    final unreadCount = session.isAuthenticated
        ? (ref.watch(unreadNotificationsCountProvider) > 0
              ? ref.watch(unreadNotificationsCountProvider)
              : (ref.watch(dashboardProvider).valueOrNull?.unreadPendingCount ??
                    0))
        : 0;

    return Scaffold(
      appBar: GlobalAppHeader(
        title: _titleForIndex(currentIndex, strings),
        unreadNotificationCount: unreadCount,
      ),
      body: child,
      bottomNavigationBar: NavigationBar(
        backgroundColor: AppColors.surface,
        indicatorColor: AppColors.primaryLight,
        selectedIndex: currentIndex,
        onDestinationSelected: (index) {
          switch (index) {
            case 0:
              context.go(AppRoutes.home);
            case 1:
              context.go(AppRoutes.explore);
            case 2:
              context.go(AppRoutes.myProjects);
          }
        },
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home, color: AppColors.primary),
            label: strings.navHome,
          ),
          NavigationDestination(
            icon: const Icon(Icons.explore_outlined),
            selectedIcon: const Icon(Icons.explore, color: AppColors.primary),
            label: strings.navExplore,
          ),
          NavigationDestination(
            icon: const Icon(Icons.apartment_outlined),
            selectedIcon: const Icon(
              Icons.apartment,
              color: AppColors.primary,
            ),
            label: strings.navMyProjects,
          ),
        ],
      ),
    );
  }
}
