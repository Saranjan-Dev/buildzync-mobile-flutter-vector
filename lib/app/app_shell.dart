import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../core/theme/app_theme.dart';
import '../shared/widgets/global_app_header.dart';
import 'app_routes.dart';

/// Persistent 3-destination navigation shell (`Home`, `Explore`, `My Projects`).
class GlobalShellScaffold extends StatelessWidget {
  const GlobalShellScaffold({super.key, required this.child});

  final Widget child;

  static int _indexForPath(String path) {
    if (path.startsWith(AppRoutes.explore)) return 1;
    if (path.startsWith(AppRoutes.myProjects)) return 2;
    return 0;
  }

  static String _titleForIndex(int index) {
    return switch (index) {
      1 => 'Explore Contractors',
      2 => 'My Projects',
      _ => 'BuildZync Owner',
    };
  }

  @override
  Widget build(BuildContext context) {
    final currentPath = GoRouterState.of(context).uri.path;
    final currentIndex = _indexForPath(currentPath);

    return Scaffold(
      appBar: GlobalAppHeader(title: _titleForIndex(currentIndex)),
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
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home, color: AppColors.primary),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore, color: AppColors.primary),
            label: 'Explore',
          ),
          NavigationDestination(
            icon: Icon(Icons.apartment_outlined),
            selectedIcon: Icon(Icons.apartment, color: AppColors.primary),
            label: 'My Projects',
          ),
        ],
      ),
    );
  }
}
