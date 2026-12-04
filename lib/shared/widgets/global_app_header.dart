import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../app/app_routes.dart';
import '../../core/theme/app_theme.dart';

/// Top bar for the global 3-tab shell (`Home`, `Explore`, `My Projects`).
class GlobalAppHeader extends StatelessWidget implements PreferredSizeWidget {
  const GlobalAppHeader({
    super.key,
    required this.title,
    this.unreadNotificationCount = 0,
  });

  final String title;
  final int unreadNotificationCount;

  @override
  Size get preferredSize => const Size.fromHeight(AppTokens.appBarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTypography.sectionHeading.copyWith(
          color: AppColors.textOnDark,
          fontWeight: FontWeight.w600,
        ),
      ),
      actions: [
        IconButton(
          tooltip: 'Notifications',
          onPressed: () => context.push(AppRoutes.notifications),
          icon: Badge(
            isLabelVisible: unreadNotificationCount > 0,
            backgroundColor: AppColors.primary,
            label: Text(
              unreadNotificationCount > 99
                  ? '99+'
                  : unreadNotificationCount.toString(),
              style: AppTypography.micro.copyWith(color: AppColors.textOnDark),
            ),
            child: const Icon(Icons.notifications_outlined),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(right: AppTokens.space12),
          child: IconButton(
            tooltip: 'Account & Settings',
            onPressed: () => context.push(AppRoutes.account),
            icon: const CircleAvatar(
              radius: 15,
              backgroundColor: AppColors.navyLight,
              child: Icon(
                Icons.person_outline,
                size: 18,
                color: AppColors.textOnDark,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
