import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:inai_matrimony_user/l10n/app_localizations.dart';

import '../../core/models/models.dart';
import '../../core/providers/app_providers.dart';
import '../../core/theme/inai_theme.dart';
import '../../core/widgets/common_widgets.dart';

/// Screens 23–24: Interests & Contact Share Requests Hub
/// (Received, Sent, Contact Requests with Approve Share / Decline, Active Shares with Revoke).
class InterestsContactsScreen extends ConsumerWidget {
  const InterestsContactsScreen({super.key, this.initialTab = 0});

  final int initialTab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final interests = ref.watch(interestsProvider);
    final shares = ref.watch(contactSharesProvider);
    final isWide = MediaQuery.of(context).size.width > 1024;

    final received = interests.where((i) => i.incoming).toList();
    final sent = interests.where((i) => !i.incoming).toList();
    final pendingShares = shares
        .where((s) =>
            s.status == ContactShareStatus.pendingIncoming ||
            s.status == ContactShareStatus.pendingOutgoing)
        .toList();
    final activeShares =
        shares.where((s) => s.status == ContactShareStatus.approved).toList();

    return DefaultTabController(
      length: 3,
      initialIndex: initialTab.clamp(0, 2),
      child: Scaffold(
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
          title: Text(l10n.navInterests),
          bottom: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            labelColor: InaiColors.primary,
            unselectedLabelColor: InaiColors.textSecondary,
            indicatorColor: InaiColors.primary,
            tabs: [
              Tab(text: '${l10n.receivedInterests} (${received.length})'),
              Tab(text: '${l10n.sentInterests} (${sent.length})'),
              Tab(text: '${l10n.contactRequests} (${shares.length})'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // Received Interests
            ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: received.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (ctx, i) {
                final item = received[i];
                return _InterestCard(
                  item: item,
                  onViewProfile: () => context.go('/profile/${item.profileCode}'),
                  onAccept: () => ref
                      .read(interestsProvider.notifier)
                      .updateStatus(item.id, 'ACCEPTED'),
                  onDecline: () => ref
                      .read(interestsProvider.notifier)
                      .updateStatus(item.id, 'DECLINED'),
                );
              },
            ),

            // Sent Interests
            ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: sent.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (ctx, i) {
                final item = sent[i];
                return _InterestCard(
                  item: item,
                  onViewProfile: () => context.go('/profile/${item.profileCode}'),
                  onWithdraw: () => ref
                      .read(interestsProvider.notifier)
                      .updateStatus(item.id, 'WITHDRAWN'),
                );
              },
            ),

            // Contact Share Requests + Active Shares with Revoke Access
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  l10n.contactRequests,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 10),
                if (pendingShares.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Text('No pending contact share requests.'),
                    ),
                  )
                else
                  ...pendingShares.map(
                    (s) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.vpn_key_outlined,
                                      color: InaiColors.primary),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      '${s.fullName} (${s.profileCode})',
                                      style: Theme.of(context).textTheme.titleSmall,
                                    ),
                                  ),
                                  Text(
                                    s.requestedAt,
                                    style: Theme.of(context).textTheme.labelSmall,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                s.incoming
                                    ? 'Requested your phone & email details. You stay in complete control.'
                                    : l10n.contactRequestPending,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              if (s.incoming) ...[
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Expanded(
                                      child: FilledButton.icon(
                                        onPressed: () {
                                          ref
                                              .read(contactSharesProvider.notifier)
                                              .updateStatus(
                                                  s.id, ContactShareStatus.approved);
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            const SnackBar(
                                                content: Text('Contact share approved.')),
                                          );
                                        },
                                        icon: const Icon(Icons.check_rounded, size: 18),
                                        label: Text(l10n.approveShare),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: OutlinedButton(
                                        onPressed: () => ref
                                            .read(contactSharesProvider.notifier)
                                            .updateStatus(
                                                s.id, ContactShareStatus.declined),
                                        child: Text(l10n.declineAction),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 20),
                Text(
                  l10n.activeShares,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 10),
                if (activeShares.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Text('No active contact shares right now.'),
                    ),
                  )
                else
                  ...activeShares.map(
                    (s) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: SectionCard(
                        borderColor: InaiColors.trustEmerald.withValues(alpha: 0.4),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    '${s.fullName} (${s.profileCode})',
                                    style: Theme.of(context).textTheme.titleSmall,
                                  ),
                                ),
                                const VerifiedBadge(compact: true, label: 'Approved'),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '${s.phone ?? ''} • ${s.email ?? ''}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(height: 10),
                            OutlinedButton.icon(
                              onPressed: () {
                                ref
                                    .read(contactSharesProvider.notifier)
                                    .updateStatus(s.id, ContactShareStatus.revoked);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                      content: Text('Contact access revoked immediately.')),
                                );
                              },
                              icon: const Icon(Icons.block_rounded,
                                  size: 18, color: InaiColors.danger),
                              label: Text(
                                l10n.revokeAccess,
                                style: const TextStyle(color: InaiColors.danger),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _InterestCard extends StatelessWidget {
  const _InterestCard({
    required this.item,
    required this.onViewProfile,
    this.onAccept,
    this.onDecline,
    this.onWithdraw,
  });

  final InterestRequest item;
  final VoidCallback onViewProfile;
  final VoidCallback? onAccept;
  final VoidCallback? onDecline;
  final VoidCallback? onWithdraw;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isPending = item.status == 'PENDING';

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onViewProfile,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${item.fullName} (${item.profileCode})',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(
                      color: item.status == 'ACCEPTED'
                          ? InaiColors.trustEmeraldSoft
                          : item.status == 'PENDING'
                              ? InaiColors.amberBg
                              : InaiColors.background,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      item.status,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: item.status == 'ACCEPTED'
                                ? InaiColors.trustEmerald
                                : item.status == 'PENDING'
                                    ? InaiColors.amberText
                                    : InaiColors.textSecondary,
                          ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(item.subtitle, style: Theme.of(context).textTheme.bodySmall),
              if (item.note.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  '"${item.note}"',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontStyle: FontStyle.italic,
                        color: InaiColors.textSecondary,
                      ),
                ),
              ],
              const SizedBox(height: 12),
              if (isPending && item.incoming)
                Row(
                  children: [
                    Expanded(
                      child: FilledButton(
                        onPressed: onAccept,
                        child: Text(l10n.acceptAction),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: onDecline,
                        child: Text(l10n.declineAction),
                      ),
                    ),
                  ],
                )
              else if (isPending && !item.incoming && onWithdraw != null)
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: onWithdraw,
                    child: Text(l10n.withdrawAction),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
