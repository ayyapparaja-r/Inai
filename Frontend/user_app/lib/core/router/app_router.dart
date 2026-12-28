import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth_verification/auth_screen.dart';
import '../../features/auth_verification/verification_gate_screen.dart';
import '../../features/chat/chat_screens.dart';
import '../../features/compatibility/compatibility_screen.dart';
import '../../features/home/home_dashboard_screen.dart';
import '../../features/interests_contacts/interests_contacts_screen.dart';
import '../../features/matches/matches_screen.dart';
import '../../features/onboarding/language_screen.dart';
import '../../features/onboarding/splash_screen.dart';
import '../../features/onboarding/welcome_screen.dart';
import '../../features/profile_detail/profile_detail_screen.dart';
import '../../features/profile_wizard/profile_wizard_screen.dart';
import '../../features/search/search_screen.dart';
import '../../features/settings_safety/help_safety_screen.dart';
import '../../features/settings_safety/my_profile_screen.dart';
import '../../features/settings_safety/notifications_screen.dart';
import '../../features/settings_safety/premium_plans_screen.dart';
import '../../features/settings_safety/settings_screen.dart';
import '../../features/settings_safety/visitors_screen.dart';
import '../providers/app_providers.dart';
import '../widgets/adaptive_shell.dart';

class _AuthRefreshListenable extends ChangeNotifier {
  _AuthRefreshListenable(Ref ref) {
    ref.listen(authProvider, (_, _) => notifyListeners());
  }
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final refresh = _AuthRefreshListenable(ref);
  ref.onDispose(refresh.dispose);

  const publicPaths = {
    '/splash',
    '/language',
    '/welcome',
    '/auth',
    '/verify',
    '/wizard',
  };

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: refresh,
    redirect: (context, state) {
      final auth = ref.read(authProvider);
      final loc = state.matchedLocation;

      // Strict Dual Verification Gate:
      // Any 403 VERIFICATION_REQUIRED or authenticated unverified session is routed to /verify.
      if (auth.verificationRequiredRedirect && loc != '/verify') {
        return '/verify';
      }
      if (auth.isAuthenticated && !auth.isDualVerified && !publicPaths.contains(loc)) {
        return '/verify';
      }
      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (_, _) => const SplashScreen()),
      GoRoute(path: '/language', builder: (_, _) => const LanguageScreen()),
      GoRoute(path: '/welcome', builder: (_, _) => const WelcomeScreen()),
      GoRoute(
        path: '/auth',
        builder: (_, state) => AuthScreen(
          initialRegister: state.uri.queryParameters['mode'] != 'login',
        ),
      ),
      GoRoute(path: '/verify', builder: (_, _) => const VerificationGateScreen()),
      GoRoute(path: '/wizard', builder: (_, _) => const ProfileWizardScreen()),
      ShellRoute(
        builder: (context, state, child) => AdaptiveShell(
          currentLocation: state.matchedLocation,
          child: child,
        ),
        routes: [
          GoRoute(path: '/home', builder: (_, _) => const HomeDashboardScreen()),
          GoRoute(path: '/matches', builder: (_, _) => const MatchesScreen()),
          GoRoute(path: '/search', builder: (_, _) => const SearchScreen()),
          GoRoute(
            path: '/interests',
            builder: (_, state) => InterestsContactsScreen(
              initialTab: int.tryParse(state.uri.queryParameters['tab'] ?? '0') ?? 0,
            ),
          ),
          GoRoute(path: '/chats', builder: (_, _) => const ChatsHubScreen()),
          GoRoute(
            path: '/chats/:id',
            builder: (_, state) => ChatDetailRouteScreen(
              conversationId: state.pathParameters['id']!,
            ),
          ),
          GoRoute(
            path: '/profile/:code',
            builder: (_, state) => ProfileDetailScreen(
              profileCode: state.pathParameters['code']!,
            ),
          ),
          GoRoute(
            path: '/compatibility/:code',
            builder: (_, state) => CompatibilityScreen(
              profileCode: state.pathParameters['code']!,
            ),
          ),
          GoRoute(path: '/notifications', builder: (_, _) => const NotificationsScreen()),
          GoRoute(path: '/premium', builder: (_, _) => const PremiumPlansScreen()),
          GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
          GoRoute(path: '/my-profile', builder: (_, _) => const MyProfileScreen()),
          GoRoute(path: '/visitors', builder: (_, _) => const VisitorsScreen()),
          GoRoute(path: '/help', builder: (_, _) => const HelpSafetyScreen()),
        ],
      ),
    ],
  );
});
