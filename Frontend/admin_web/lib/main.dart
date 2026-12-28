import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/router/admin_router.dart';
import 'core/theme/admin_theme.dart';
import 'core/widgets/desktop_width_guard.dart';

void main() {
  runApp(const ProviderScope(child: InaiAdminApp()));
}

class InaiAdminApp extends ConsumerWidget {
  const InaiAdminApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(adminRouterProvider);

    return MaterialApp.router(
      title: 'Inai Matrimony — Admin Portal',
      debugShowCheckedModeBanner: false,
      theme: AdminTheme.build(),
      routerConfig: router,
      builder: (context, child) => DesktopWidthGuard(
        child: child ?? const SizedBox.shrink(),
      ),
    );
  }
}
