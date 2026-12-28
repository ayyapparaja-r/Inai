import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:inai_matrimony_user/l10n/app_localizations.dart';

import '../../core/providers/app_providers.dart';
import '../../core/theme/inai_theme.dart';
import '../../core/widgets/common_widgets.dart';

/// Screen 31: Profile Visitors.
class VisitorsScreen extends ConsumerWidget {
  const VisitorsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final visitors = ref.watch(matchesProvider).take(5).toList();
    final isWide = MediaQuery.of(context).size.width > 1024;
    const visitTimes = ['2 hours ago', '5 hours ago', 'Yesterday', '2 days ago', '4 days ago'];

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
        title: Text(l10n.navVisitors),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: visitors.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (ctx, i) {
          final v = visitors[i];
          return Card(
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              leading: ProfileAvatar(initials: v.initials, size: 52),
              title: Row(
                children: [
                  Expanded(
                    child: Text(
                      v.fullName,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ),
                  Text(visitTimes[i], style: Theme.of(context).textTheme.labelSmall),
                ],
              ),
              subtitle: Text(
                '${v.age} yrs • ${v.education} • ${v.city}\nID: ${v.profileCode}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              isThreeLine: true,
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.go('/profile/${v.profileCode}'),
            ),
          );
        },
      ),
    );
  }
}
