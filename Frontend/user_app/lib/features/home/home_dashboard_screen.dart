import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:inai_matrimony_user/l10n/app_localizations.dart';

import '../../core/providers/app_providers.dart';
import '../../core/theme/inai_theme.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/profile_card.dart';

/// Screens 12–13: Home Dashboard with greeting, completion meter, 3 KPI tiles,
/// Gold upgrade callout, Today's Recommendations & New Matches carousels.
class HomeDashboardScreen extends ConsumerWidget {
  const HomeDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final auth = ref.watch(authProvider);
    final draft = ref.watch(profileDraftProvider);
    final matches = ref.watch(matchesProvider);
    final interests = ref.watch(interestsProvider);
    final unreadNotifs =
        ref.watch(notificationsProvider).where((n) => !n.isRead).length;

    final receivedCount = interests.where((i) => i.incoming).length;
    final shortlistedCount = matches.where((m) => m.isShortlisted).length;
    final dailyPicks = matches.where((m) => m.isDailyPick).toList();
    final newMatches = matches.where((m) => m.isNew).toList();
    final completion = draft.completionPercent;
    final isWide = MediaQuery.of(context).size.width > 1024;

    return Scaffold(
      backgroundColor: InaiColors.background,
      appBar: AppBar(
        leading: isWide
            ? null
            : Builder(
                builder: (ctx) => IconButton(
                  icon: const Icon(Icons.menu_rounded),
                  onPressed: () => Scaffold.of(ctx).openDrawer(),
                ),
              ),
        automaticallyImplyLeading: false,
        title: Text(l10n.appTitle),
        actions: [
          IconButton(
            tooltip: l10n.settingsLanguage,
            icon: const Icon(Icons.language_rounded),
            onPressed: () => context.go('/language'),
          ),
          IconButton(
            tooltip: l10n.navNotifications,
            onPressed: () => context.go('/notifications'),
            icon: Badge(
              isLabelVisible: unreadNotifs > 0,
              label: Text('$unreadNotifs'),
              backgroundColor: InaiColors.primary,
              child: const Icon(Icons.notifications_outlined),
            ),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Greeting banner + completion meter
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [InaiColors.primary, InaiColors.primaryDark],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${l10n.greetingPrefix}, ${auth.fullName.split(' ').first}',
                            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  color: Colors.white,
                                ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Profile ID: ${auth.profileCode} • ${auth.subscriptionTier} Member',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: InaiColors.accentGoldSoft,
                                ),
                          ),
                        ],
                      ),
                    ),
                    if (auth.isDualVerified) const VerifiedBadge(label: 'Verified'),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      l10n.profileCompletion,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    Text(
                      '$completion%',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            color: InaiColors.accentGold,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: completion / 100,
                    minHeight: 8,
                    backgroundColor: Colors.white.withValues(alpha: 0.22),
                    valueColor: const AlwaysStoppedAnimation(InaiColors.accentGold),
                  ),
                ),
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: () => context.go('/wizard'),
                    style: TextButton.styleFrom(
                      foregroundColor: InaiColors.accentGoldSoft,
                      padding: EdgeInsets.zero,
                    ),
                    icon: const Icon(Icons.edit_outlined, size: 16),
                    label: const Text('Enhance Profile & Horoscope'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // 3 KPI tiles
          Row(
            children: [
              Expanded(
                child: _KpiTile(
                  icon: Icons.favorite_rounded,
                  value: '$receivedCount',
                  label: l10n.interestsReceived,
                  color: InaiColors.primary,
                  onTap: () => context.go('/interests'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _KpiTile(
                  icon: Icons.bookmark_rounded,
                  value: '$shortlistedCount',
                  label: l10n.shortlistedCount,
                  color: InaiColors.amberText,
                  onTap: () => context.go('/matches'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _KpiTile(
                  icon: Icons.visibility_rounded,
                  value: '34',
                  label: l10n.profileViews,
                  color: InaiColors.trustEmerald,
                  onTap: () => context.go('/visitors'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // Gold Upgrade Callout
          Card(
            color: InaiColors.accentGoldSoft,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: InaiColors.accentGold.withValues(alpha: 0.65)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: InaiColors.accentGold.withValues(alpha: 0.28),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.workspace_premium_rounded,
                        color: InaiColors.amberText),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.goldUpgradeTitle,
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                color: InaiColors.amberText,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          l10n.goldUpgradeSubtitle,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: InaiColors.amberText,
                              ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: InaiColors.primary,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                    ),
                    onPressed: () => context.go('/premium'),
                    child: const Text('Plans'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Today's Recommendations
          _SectionHeader(
            title: l10n.todaysRecommendations,
            actionLabel: l10n.viewAll,
            onAction: () => context.go('/matches'),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 256,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: dailyPicks.length,
              separatorBuilder: (_, _) => const SizedBox(width: 14),
              itemBuilder: (ctx, i) {
                final m = dailyPicks[i];
                return SizedBox(
                  width: 330,
                  child: AllianceProfileCard(
                    profile: m,
                    compact: true,
                    onTap: () => context.go('/profile/${m.profileCode}'),
                    onSendInterest: () =>
                        ref.read(matchesProvider.notifier).sendInterest(m.profileCode),
                    onToggleShortlist: () =>
                        ref.read(matchesProvider.notifier).toggleShortlist(m.profileCode),
                    onChat: () {
                      ref.read(conversationsProvider.notifier).openOrCreateForProfile(m);
                      context.go('/chats');
                    },
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 24),

          // New Matches
          _SectionHeader(
            title: l10n.newMatches,
            actionLabel: l10n.viewAll,
            onAction: () => context.go('/matches'),
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (ctx, constraints) {
              final cols = constraints.maxWidth >= 780 ? 2 : 1;
              if (cols == 1) {
                return Column(
                  children: newMatches
                      .map(
                        (m) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: AllianceProfileCard(
                            profile: m,
                            onTap: () => context.go('/profile/${m.profileCode}'),
                            onSendInterest: () => ref
                                .read(matchesProvider.notifier)
                                .sendInterest(m.profileCode),
                            onToggleShortlist: () => ref
                                .read(matchesProvider.notifier)
                                .toggleShortlist(m.profileCode),
                            onChat: () {
                              ref
                                  .read(conversationsProvider.notifier)
                                  .openOrCreateForProfile(m);
                              context.go('/chats');
                            },
                          ),
                        ),
                      )
                      .toList(),
                );
              }
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: newMatches.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 14,
                  crossAxisSpacing: 14,
                  mainAxisExtent: 264,
                ),
                itemBuilder: (ctx, i) {
                  final m = newMatches[i];
                  return AllianceProfileCard(
                    profile: m,
                    onTap: () => context.go('/profile/${m.profileCode}'),
                    onSendInterest: () =>
                        ref.read(matchesProvider.notifier).sendInterest(m.profileCode),
                    onToggleShortlist: () =>
                        ref.read(matchesProvider.notifier).toggleShortlist(m.profileCode),
                    onChat: () {
                      ref.read(conversationsProvider.notifier).openOrCreateForProfile(m);
                      context.go('/chats');
                    },
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }
}

class _KpiTile extends StatelessWidget {
  const _KpiTile({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String value;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
          child: Column(
            children: [
              Icon(icon, color: color, size: 22),
              const SizedBox(height: 6),
              Text(
                value,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: InaiColors.textPrimary,
                    ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 2,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: InaiColors.textSecondary,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.actionLabel,
    required this.onAction,
  });

  final String title;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(title, style: Theme.of(context).textTheme.titleLarge)),
        TextButton(onPressed: onAction, child: Text(actionLabel)),
      ],
    );
  }
}
