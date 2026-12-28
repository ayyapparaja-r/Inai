import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/admin_providers.dart';
import '../theme/admin_theme.dart';
import 'status_badges.dart';

class _NavItem {
  const _NavItem({
    required this.label,
    required this.route,
    required this.icon,
    this.badgeCount = 0,
  });

  final String label;
  final String route;
  final IconData icon;
  final int badgeCount;
}

class AdminShell extends ConsumerWidget {
  const AdminShell({
    super.key,
    required this.location,
    required this.child,
  });

  final String location;
  final Widget child;

  String _pageTitle(String path) {
    if (path.startsWith('/admin/users')) return 'User & Profile Directory';
    if (path.startsWith('/admin/moderation')) {
      return 'Profile & Photo Moderation Queue';
    }
    if (path.startsWith('/admin/reports')) {
      return 'Trust, Safety & Abuse Reports';
    }
    if (path.startsWith('/admin/master-data')) {
      return 'Master Data & Multi-Language i18n';
    }
    if (path.startsWith('/admin/audit-logs')) {
      return 'System Configuration & Audit Logs';
    }
    return 'Executive Dashboard';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(adminAuthProvider);
    final session = authState.session;
    final metricsAsync = ref.watch(dashboardMetricsProvider);
    final metrics = metricsAsync.valueOrNull;

    final pendingPhotos = metrics?.pendingPhotoModerations ?? 0;
    final openReports = metrics?.openAbuseReports ?? 0;
    final activeEnv = metrics?.activeProfile ?? 'DEV';
    final twilioOn = metrics?.twilioEnabled ?? false;

    final navItems = [
      const _NavItem(
        label: 'Executive Dashboard',
        route: '/admin/dashboard',
        icon: Icons.dashboard_rounded,
      ),
      const _NavItem(
        label: 'User Directory',
        route: '/admin/users',
        icon: Icons.people_alt_rounded,
      ),
      _NavItem(
        label: 'Photo Moderation',
        route: '/admin/moderation',
        icon: Icons.photo_library_rounded,
        badgeCount: pendingPhotos,
      ),
      _NavItem(
        label: 'Abuse Reports',
        route: '/admin/reports',
        icon: Icons.gpp_maybe_rounded,
        badgeCount: openReports,
      ),
      const _NavItem(
        label: 'Master Data & i18n',
        route: '/admin/master-data',
        icon: Icons.translate_rounded,
      ),
      const _NavItem(
        label: 'Config & Audit Logs',
        route: '/admin/audit-logs',
        icon: Icons.history_edu_rounded,
      ),
    ];

    return Scaffold(
      backgroundColor: AdminColors.warmIvoryBlush,
      body: Row(
        children: [
          // Persistent Kumkum Maroon / Deep Silk Burgundy Sidebar
          Container(
            width: 256,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AdminColors.kumkumMaroon,
                  AdminColors.deepSilkBurgundy,
                ],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Brand Identity
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AdminColors.deepSilkBurgundy,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: AdminColors.bridalGold,
                            width: 1.5,
                          ),
                        ),
                        child: const Icon(
                          Icons.favorite_rounded,
                          color: AdminColors.bridalGold,
                          size: 21,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Inai Matrimony',
                              style: AdminTheme.displayTitle(
                                fontSize: 17,
                                color: AdminColors.pureWarmWhite,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                            const Text(
                              'ADMIN GOVERNANCE',
                              style: TextStyle(
                                color: AdminColors.bridalGold,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Divider(
                  height: 1,
                  color: AdminColors.pureWarmWhite.withValues(alpha: 0.14),
                ),
                const SizedBox(height: 12),
                // Navigation Links
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    children: [
                      for (final item in navItems)
                        _SidebarLink(
                          item: item,
                          isSelected: location.startsWith(item.route),
                          onTap: () => context.go(item.route),
                        ),
                    ],
                  ),
                ),
                // Bottom session card
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AdminColors.bridalGold.withValues(alpha: 0.28),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.lock_outline_rounded,
                              size: 14,
                              color: AdminColors.bridalGold,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              session?.isMockSession == true
                                  ? 'PREVIEW FALLBACK'
                                  : 'LIVE API CONNECTED',
                              style: const TextStyle(
                                color: AdminColors.bridalGold,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.0,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          session?.fullName ?? 'Admin Operator',
                          style: const TextStyle(
                            color: AdminColors.pureWarmWhite,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          session?.email ?? 'admin@inaimatrimony.in',
                          style: TextStyle(
                            color: AdminColors.pureWarmWhite.withValues(
                              alpha: 0.72,
                            ),
                            fontSize: 11.5,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Main Content Area
          Expanded(
            child: Column(
              children: [
                // Top Header Bar
                Container(
                  height: 68,
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  decoration: const BoxDecoration(
                    color: AdminColors.pureWarmWhite,
                    border: Border(
                      bottom: BorderSide(color: AdminColors.border, width: 1),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          _pageTitle(location),
                          style: const TextStyle(
                            fontSize: 16.5,
                            fontWeight: FontWeight.w700,
                            color: AdminColors.charcoalInk,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 12),

                      // Active Environment Pill
                      StatusPill(
                        label: 'ENV: $activeEnv',
                        backgroundColor: activeEnv == 'PROD'
                            ? AdminColors.emeraldSoft
                            : AdminColors.softTurmericBg,
                        foregroundColor: activeEnv == 'PROD'
                            ? AdminColors.auspiciousEmerald
                            : AdminColors.softTurmericText,
                        icon: Icons.dns_rounded,
                      ),
                      const SizedBox(width: 10),

                      // Twilio Verification Status Toggle (OFF / ON)
                      Tooltip(
                        message: activeEnv == 'PROD'
                            ? 'Twilio Verification is server-enforced in PROD'
                            : 'Toggle Twilio Verification preview status (Server controlled via TWILIO_VERIFY_ENABLED)',
                        child: InkWell(
                          borderRadius: BorderRadius.circular(999),
                          onTap: activeEnv == 'PROD'
                              ? null
                              : () {
                                  ref
                                      .read(dashboardMetricsProvider.notifier)
                                      .toggleTwilioPreview(!twilioOn);
                                },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: twilioOn
                                  ? AdminColors.emeraldSoft
                                  : AdminColors.warmIvoryBlush,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: twilioOn
                                    ? AdminColors.auspiciousEmerald
                                        .withValues(alpha: 0.4)
                                    : AdminColors.border,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  twilioOn
                                      ? Icons.sms_rounded
                                      : Icons.sms_failed_outlined,
                                  size: 14,
                                  color: twilioOn
                                      ? AdminColors.auspiciousEmerald
                                      : AdminColors.warmSlate,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Twilio: ${twilioOn ? 'ON' : 'OFF'}',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: twilioOn
                                        ? AdminColors.auspiciousEmerald
                                        : AdminColors.warmSlate,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),

                      // Active Admin Role Badge
                      StatusPill.role(session?.normalizedRole ?? 'SUPER_ADMIN'),
                      const SizedBox(width: 12),

                      // Logout Button
                      OutlinedButton.icon(
                        onPressed: () {
                          ref.read(adminAuthProvider.notifier).logout();
                          context.go('/admin/login');
                        },
                        icon: const Icon(Icons.logout_rounded, size: 16),
                        label: const Text('Logout'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Active Module Body
                Expanded(child: child),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SidebarLink extends StatelessWidget {
  const _SidebarLink({
    required this.item,
    required this.isSelected,
    required this.onTap,
  });

  final _NavItem item;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: isSelected
            ? AdminColors.pureWarmWhite.withValues(alpha: 0.16)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            decoration: isSelected
                ? BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: AdminColors.bridalGold.withValues(alpha: 0.55),
                    ),
                  )
                : null,
            child: Row(
              children: [
                Icon(
                  item.icon,
                  size: 19,
                  color: isSelected
                      ? AdminColors.bridalGold
                      : AdminColors.pureWarmWhite.withValues(alpha: 0.82),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Text(
                    item.label,
                    style: TextStyle(
                      color: AdminColors.pureWarmWhite,
                      fontSize: 13.5,
                      fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.w500,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (item.badgeCount > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AdminColors.bridalGold,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '${item.badgeCount}',
                      style: const TextStyle(
                        color: AdminColors.charcoalInk,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
