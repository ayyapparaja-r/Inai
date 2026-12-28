import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:inai_matrimony_user/l10n/app_localizations.dart';

import '../../core/providers/app_providers.dart';
import '../../core/theme/inai_theme.dart';

/// Screen 27: Notifications center.
class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final items = ref.watch(notificationsProvider);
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
        title: Text(l10n.navNotifications),
        actions: [
          TextButton(
            onPressed: () => ref.read(notificationsProvider.notifier).markAllRead(),
            child: const Text('Mark all read'),
          ),
        ],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (ctx, i) {
          final n = items[i];
          return Card(
            color: n.isRead ? InaiColors.surface : InaiColors.primaryLight.withValues(alpha: 0.45),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              leading: CircleAvatar(
                backgroundColor: InaiColors.primaryLight,
                child: Icon(
                  n.category == 'Privacy'
                      ? Icons.vpn_key_outlined
                      : n.category == 'Interest'
                          ? Icons.favorite_outline_rounded
                          : n.category == 'Trust'
                              ? Icons.verified_user_outlined
                              : Icons.notifications_outlined,
                  color: InaiColors.primary,
                ),
              ),
              title: Text(
                n.title,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: n.isRead ? FontWeight.w500 : FontWeight.w700,
                    ),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  Text(n.body, style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height: 4),
                  Text(n.time, style: Theme.of(context).textTheme.labelSmall),
                ],
              ),
              onTap: n.targetProfileCode != null
                  ? () => context.go('/profile/${n.targetProfileCode}')
                  : null,
            ),
          );
        },
      ),
    );
  }
}
