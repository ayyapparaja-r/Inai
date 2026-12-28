import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/audit/audit_logs_screen.dart';
import '../../features/auth/admin_login_screen.dart';
import '../../features/dashboard/executive_dashboard_screen.dart';
import '../../features/master_data/master_data_screen.dart';
import '../../features/moderation/photo_moderation_screen.dart';
import '../../features/reports/abuse_reports_screen.dart';
import '../../features/users/user_directory_screen.dart';
import '../providers/admin_providers.dart';
import '../widgets/admin_shell.dart';

final adminRouterProvider = Provider<GoRouter>((ref) {
  final isAuthenticated = ref.watch(
    adminAuthProvider.select((state) => state.isAuthenticated),
  );

  return GoRouter(
    initialLocation: isAuthenticated ? '/admin/dashboard' : '/admin/login',
    redirect: (BuildContext context, GoRouterState state) {
      final path = state.uri.path;
      final loggingIn = path == '/admin/login';

      if (!isAuthenticated) {
        return loggingIn ? null : '/admin/login';
      }
      if (loggingIn || path == '/' || path == '/admin') {
        return '/admin/dashboard';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/admin/login',
        builder: (context, state) => const AdminLoginScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => AdminShell(
          location: state.uri.path,
          child: child,
        ),
        routes: [
          GoRoute(
            path: '/admin/dashboard',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: ExecutiveDashboardScreen(),
            ),
          ),
          GoRoute(
            path: '/admin/users',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: UserDirectoryScreen(),
            ),
          ),
          GoRoute(
            path: '/admin/moderation',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: PhotoModerationScreen(),
            ),
          ),
          GoRoute(
            path: '/admin/reports',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: AbuseReportsScreen(),
            ),
          ),
          GoRoute(
            path: '/admin/master-data',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: MasterDataScreen(),
            ),
          ),
          GoRoute(
            path: '/admin/audit-logs',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: AuditLogsScreen(),
            ),
          ),
        ],
      ),
    ],
  );
});
