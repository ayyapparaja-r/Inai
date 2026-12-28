import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:inai_matrimony_user/l10n/app_localizations.dart';

import '../providers/app_providers.dart';
import '../theme/inai_theme.dart';
import 'common_widgets.dart';

/// Adaptive responsive shell (BR-01):
/// - `< 600px`: Bottom NavigationBar (explicit text labels) + Screen 14 Drawer
/// - `600px – 1024px`: NavigationRail with labels + Drawer
/// - `> 1024px`: Permanent left sidebar (`260px`) + centered `1280px` content max width.
class AdaptiveShell extends ConsumerWidget {
  const AdaptiveShell({
    super.key,
    required this.currentLocation,
    required this.child,
  });

  final String currentLocation;
  final Widget child;

  int _selectedIndex() {
    if (currentLocation.startsWith('/matches')) return 1;
    if (currentLocation.startsWith('/search')) return 2;
    if (currentLocation.startsWith('/interests')) return 3;
    if (currentLocation.startsWith('/chats')) return 4;
    return 0;
  }

  void _goIndex(BuildContext context, int idx) {
    switch (idx) {
      case 0:
        context.go('/home');
      case 1:
        context.go('/matches');
      case 2:
        context.go('/search');
      case 3:
        context.go('/interests');
      case 4:
        context.go('/chats');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final selectedIdx = _selectedIndex();

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final isDesktop = width > 1024;
        final isTablet = width >= 600 && width <= 1024;

        final destinations = [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home_rounded),
            label: l10n.navHome,
          ),
          NavigationDestination(
            icon: const Icon(Icons.people_outline_rounded),
            selectedIcon: const Icon(Icons.people_rounded),
            label: l10n.navMatches,
          ),
          NavigationDestination(
            icon: const Icon(Icons.search_rounded),
            selectedIcon: const Icon(Icons.search_rounded),
            label: l10n.navSearch,
          ),
          NavigationDestination(
            icon: const Icon(Icons.favorite_outline_rounded),
            selectedIcon: const Icon(Icons.favorite_rounded),
            label: l10n.navInterests,
          ),
          NavigationDestination(
            icon: const Icon(Icons.chat_bubble_outline_rounded),
            selectedIcon: const Icon(Icons.chat_bubble_rounded),
            label: l10n.navChats,
          ),
        ];

        if (isDesktop) {
          return Scaffold(
            body: Row(
              children: [
                SizedBox(
                  width: 268,
                  child: Material(
                    color: InaiColors.surface,
                    child: Container(
                      decoration: const BoxDecoration(
                        border: Border(right: BorderSide(color: InaiColors.border)),
                      ),
                      child: _DrawerContent(
                        currentLocation: currentLocation,
                        isPermanent: true,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: ColoredBox(
                    color: InaiColors.background,
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: InaiTheme.desktopMaxWidth),
                        child: child,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        if (isTablet) {
          return Scaffold(
            drawer: Drawer(
              backgroundColor: InaiColors.surface,
              child: _DrawerContent(currentLocation: currentLocation),
            ),
            body: Row(
              children: [
                NavigationRail(
                  selectedIndex: selectedIdx,
                  onDestinationSelected: (i) => _goIndex(context, i),
                  labelType: NavigationRailLabelType.all,
                  backgroundColor: InaiColors.surface,
                  indicatorColor: InaiColors.primaryLight,
                  selectedIconTheme: const IconThemeData(color: InaiColors.primary),
                  selectedLabelTextStyle: const TextStyle(
                    color: InaiColors.primary,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                  leading: Padding(
                    padding: const EdgeInsets.only(top: 12, bottom: 16),
                    child: Builder(
                      builder: (ctx) => IconButton(
                        tooltip: 'Menu',
                        icon: const Icon(Icons.menu_rounded, color: InaiColors.primary),
                        onPressed: () => Scaffold.of(ctx).openDrawer(),
                      ),
                    ),
                  ),
                  destinations: [
                    NavigationRailDestination(
                      icon: const Icon(Icons.home_outlined),
                      selectedIcon: const Icon(Icons.home_rounded),
                      label: Text(l10n.navHome),
                    ),
                    NavigationRailDestination(
                      icon: const Icon(Icons.people_outline_rounded),
                      selectedIcon: const Icon(Icons.people_rounded),
                      label: Text(l10n.navMatches),
                    ),
                    NavigationRailDestination(
                      icon: const Icon(Icons.search_rounded),
                      selectedIcon: const Icon(Icons.search_rounded),
                      label: Text(l10n.navSearch),
                    ),
                    NavigationRailDestination(
                      icon: const Icon(Icons.favorite_outline_rounded),
                      selectedIcon: const Icon(Icons.favorite_rounded),
                      label: Text(l10n.navInterests),
                    ),
                    NavigationRailDestination(
                      icon: const Icon(Icons.chat_bubble_outline_rounded),
                      selectedIcon: const Icon(Icons.chat_bubble_rounded),
                      label: Text(l10n.navChats),
                    ),
                  ],
                ),
                const VerticalDivider(width: 1),
                Expanded(child: child),
              ],
            ),
          );
        }

        // Mobile (< 600px): Bottom NavigationBar with explicit text labels + Drawer.
        return Scaffold(
          drawer: Drawer(
            backgroundColor: InaiColors.surface,
            child: _DrawerContent(currentLocation: currentLocation),
          ),
          body: child,
          bottomNavigationBar: NavigationBar(
            selectedIndex: selectedIdx,
            onDestinationSelected: (i) => _goIndex(context, i),
            destinations: destinations,
          ),
        );
      },
    );
  }
}

/// Screen 14: Side Navigation Drawer / Desktop Sidebar.
class _DrawerContent extends ConsumerWidget {
  const _DrawerContent({
    required this.currentLocation,
    this.isPermanent = false,
  });

  final String currentLocation;
  final bool isPermanent;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final auth = ref.watch(authProvider);
    final unreadNotifs =
        ref.watch(notificationsProvider).where((n) => !n.isRead).length;

    final initials = auth.fullName
        .split(' ')
        .where((p) => p.isNotEmpty)
        .take(2)
        .map((p) => p[0].toUpperCase())
        .join();

    void nav(String route) {
      if (!isPermanent) {
        Navigator.of(context).pop();
      }
      context.go(route);
    }

    return Column(
      children: [
        // Maroon identity header
        Container(
          width: double.infinity,
          padding: EdgeInsets.fromLTRB(20, isPermanent ? 28 : 48, 20, 22),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [InaiColors.primary, InaiColors.primaryDark],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  ProfileAvatar(
                    initials: initials.isEmpty ? 'IM' : initials,
                    size: 52,
                    highlightGold: true,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          auth.fullName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'ID: ${auth.profileCode} • ${auth.subscriptionTier}',
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: InaiColors.accentGoldSoft,
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (auth.isDualVerified)
                const VerifiedBadge(label: 'Dual-Verified Member')
              else
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: InaiColors.amberBg,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    'Verification Pending',
                    style: Theme.of(context)
                        .textTheme
                        .labelSmall
                        ?.copyWith(color: InaiColors.amberText),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
            children: [
              _DrawerTile(
                icon: Icons.home_rounded,
                label: l10n.navHome,
                selected: currentLocation.startsWith('/home'),
                onTap: () => nav('/home'),
              ),
              _DrawerTile(
                icon: Icons.people_rounded,
                label: l10n.navMatches,
                selected: currentLocation.startsWith('/matches'),
                onTap: () => nav('/matches'),
              ),
              _DrawerTile(
                icon: Icons.search_rounded,
                label: l10n.navSearch,
                selected: currentLocation.startsWith('/search'),
                onTap: () => nav('/search'),
              ),
              _DrawerTile(
                icon: Icons.favorite_rounded,
                label: l10n.navInterests,
                selected: currentLocation.startsWith('/interests'),
                onTap: () => nav('/interests'),
              ),
              _DrawerTile(
                icon: Icons.chat_bubble_rounded,
                label: l10n.navChats,
                selected: currentLocation.startsWith('/chats'),
                onTap: () => nav('/chats'),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                child: Divider(),
              ),
              _DrawerTile(
                icon: Icons.notifications_outlined,
                label: l10n.navNotifications,
                selected: currentLocation.startsWith('/notifications'),
                badge: unreadNotifs > 0 ? '$unreadNotifs' : null,
                onTap: () => nav('/notifications'),
              ),
              _DrawerTile(
                icon: Icons.visibility_outlined,
                label: l10n.navVisitors,
                selected: currentLocation.startsWith('/visitors'),
                onTap: () => nav('/visitors'),
              ),
              _DrawerTile(
                icon: Icons.workspace_premium_outlined,
                label: l10n.navPremium,
                selected: currentLocation.startsWith('/premium'),
                onTap: () => nav('/premium'),
              ),
              _DrawerTile(
                icon: Icons.person_outline_rounded,
                label: l10n.navMyProfile,
                selected: currentLocation.startsWith('/my-profile'),
                onTap: () => nav('/my-profile'),
              ),
              _DrawerTile(
                icon: Icons.settings_outlined,
                label: l10n.navSettings,
                selected: currentLocation.startsWith('/settings'),
                onTap: () => nav('/settings'),
              ),
              _DrawerTile(
                icon: Icons.shield_outlined,
                label: l10n.navHelpSafety,
                selected: currentLocation.startsWith('/help'),
                onTap: () => nav('/help'),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                child: Divider(),
              ),
              _DrawerTile(
                icon: Icons.edit_note_rounded,
                label: 'Edit 5-Step Profile',
                selected: false,
                onTap: () => nav('/wizard'),
              ),
              _DrawerTile(
                icon: Icons.language_rounded,
                label: l10n.settingsLanguage,
                selected: false,
                onTap: () => nav('/language'),
              ),
            ],
          ),
        ),
        const Divider(),
        Padding(
          padding: const EdgeInsets.all(10),
          child: _DrawerTile(
            icon: Icons.logout_rounded,
            label: l10n.logout,
            selected: false,
            onTap: () {
              ref.read(authProvider.notifier).logout();
              nav('/welcome');
            },
          ),
        ),
      ],
    );
  }
}

class _DrawerTile extends StatelessWidget {
  const _DrawerTile({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.badge,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      selected: selected,
      selectedTileColor: InaiColors.primaryLight,
      leading: Icon(
        icon,
        color: selected ? InaiColors.primary : InaiColors.textSecondary,
        size: 22,
      ),
      title: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: selected ? InaiColors.primary : InaiColors.textPrimary,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
      ),
      trailing: badge != null
          ? Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: InaiColors.primary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                badge!,
                style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700),
              ),
            )
          : null,
      onTap: onTap,
    );
  }
}
