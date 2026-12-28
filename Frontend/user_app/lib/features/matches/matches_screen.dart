import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:inai_matrimony_user/l10n/app_localizations.dart';

import '../../core/providers/app_providers.dart';
import '../../core/theme/inai_theme.dart';
import '../../core/widgets/profile_card.dart';

/// Screen 15: Matches screen with filter chips & respectful vertical/grid cards
/// (NEVER swipe-left/right).
class MatchesScreen extends ConsumerStatefulWidget {
  const MatchesScreen({super.key});

  @override
  ConsumerState<MatchesScreen> createState() => _MatchesScreenState();
}

class _MatchesScreenState extends ConsumerState<MatchesScreen> {
  int _selectedTab = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final all = ref.watch(matchesProvider);
    final isWide = MediaQuery.of(context).size.width > 1024;

    final tabs = [
      l10n.allMatches,
      l10n.dailyPicks,
      l10n.newMatches,
      l10n.shortlistedLabel,
      l10n.mutualPreferences,
    ];

    final filtered = switch (_selectedTab) {
      1 => all.where((m) => m.isDailyPick).toList(),
      2 => all.where((m) => m.isNew).toList(),
      3 => all.where((m) => m.isShortlisted).toList(),
      4 => all.where((m) => m.isMutualPreference).toList(),
      _ => all,
    };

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
        title: Text(l10n.navMatches),
        actions: [
          IconButton(
            tooltip: l10n.navSearch,
            icon: const Icon(Icons.tune_rounded),
            onPressed: () => context.go('/search'),
          ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 58,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              scrollDirection: Axis.horizontal,
              itemCount: tabs.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (ctx, i) => ChoiceChip(
                label: Text(tabs[i]),
                selected: _selectedTab == i,
                onSelected: (_) => setState(() => _selectedTab = i),
              ),
            ),
          ),
          const Divider(),
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.bookmark_border_rounded,
                            size: 48, color: InaiColors.textSecondary),
                        const SizedBox(height: 10),
                        Text(
                          'No matches in this filter yet.',
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      ],
                    ),
                  )
                : LayoutBuilder(
                    builder: (ctx, constraints) {
                      final cols = constraints.maxWidth >= 820 ? 2 : 1;
                      if (cols == 1) {
                        return ListView.separated(
                          padding: const EdgeInsets.all(16),
                          itemCount: filtered.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 14),
                          itemBuilder: (ctx, i) {
                            final m = filtered[i];
                            return AllianceProfileCard(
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
                            );
                          },
                        );
                      }
                      return GridView.builder(
                        padding: const EdgeInsets.all(20),
                        itemCount: filtered.length,
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 16,
                          crossAxisSpacing: 16,
                          mainAxisExtent: 268,
                        ),
                        itemBuilder: (ctx, i) {
                          final m = filtered[i];
                          return AllianceProfileCard(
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
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
