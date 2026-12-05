import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/state/session_provider.dart';
import '../core/theme/app_theme.dart';
import '../features/auth/application/auth_notifier.dart';
import 'router.dart';

/// Root Material 3 application widget for BuildZync Project Owner.
class BuildZyncOwnerApp extends ConsumerStatefulWidget {
  const BuildZyncOwnerApp({super.key});

  @override
  ConsumerState<BuildZyncOwnerApp> createState() => _BuildZyncOwnerAppState();
}

class _BuildZyncOwnerAppState extends ConsumerState<BuildZyncOwnerApp> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      await ref.read(sessionProvider.notifier).loadSavedLocale();
      await ref.read(authNotifierProvider.notifier).restoreSession();
    });
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);
    final localeCode = ref.watch(sessionProvider.select((s) => s.localeCode));

    return MaterialApp.router(
      title: 'BuildZync Owner',
      debugShowCheckedModeBanner: false,
      locale: Locale(localeCode),
      theme: AppTheme.lightTheme,
      routerConfig: router,
    );
  }
}
