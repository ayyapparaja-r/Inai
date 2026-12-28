import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:inai_matrimony_user/l10n/app_localizations.dart';

import '../../core/models/models.dart';
import '../../core/providers/app_providers.dart';
import '../../core/theme/inai_theme.dart';
import '../../core/widgets/common_widgets.dart';

/// Screens 25–26: Chats List & 1-on-1 In-App Chat.
/// On desktop web (`> 1024px`), displays split-pane master-detail!
/// Includes persistent safety banner, interactive Contact Request/Approved cards,
/// regex warning banner if user types a 10-digit phone number or email before approval,
/// and Block / Report actions.
class ChatsHubScreen extends ConsumerWidget {
  const ChatsHubScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final conversations = ref.watch(conversationsProvider);
    final selectedId = ref.watch(selectedChatIdProvider);
    final isWide = MediaQuery.of(context).size.width > 1024;

    if (isWide) {
      final active = conversations.firstWhere(
        (c) => c.id == selectedId,
        orElse: () => conversations.first,
      );
      return Scaffold(
        backgroundColor: InaiColors.background,
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: Text(l10n.navChats),
        ),
        body: Row(
          children: [
            SizedBox(
              width: 340,
              child: Container(
                decoration: const BoxDecoration(
                  color: InaiColors.surface,
                  border: Border(right: BorderSide(color: InaiColors.border)),
                ),
                child: _ConversationList(
                  conversations: conversations,
                  selectedId: active.id,
                  onSelect: (c) => ref.read(selectedChatIdProvider.notifier).state = c.id,
                ),
              ),
            ),
            Expanded(
              child: _ChatPane(conversation: active, showHeader: true),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: InaiColors.background,
      appBar: AppBar(
        leading: Builder(
          builder: (ctx) => IconButton(
            icon: const Icon(Icons.menu_rounded),
            onPressed: () => Scaffold.of(ctx).openDrawer(),
          ),
        ),
        title: Text(l10n.navChats),
      ),
      body: _ConversationList(
        conversations: conversations,
        selectedId: null,
        onSelect: (c) => context.go('/chats/${c.id}'),
      ),
    );
  }
}

class ChatDetailRouteScreen extends ConsumerWidget {
  const ChatDetailRouteScreen({super.key, required this.conversationId});

  final String conversationId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final conversations = ref.watch(conversationsProvider);
    final conv = conversations.firstWhere(
      (c) => c.id == conversationId,
      orElse: () => conversations.first,
    );

    return Scaffold(
      backgroundColor: InaiColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.go('/chats'),
        ),
        title: Text('${conv.fullName} (${conv.profileCode})'),
        actions: _chatMenuActions(context, ref, conv),
      ),
      body: _ChatPane(conversation: conv, showHeader: false),
    );
  }
}

List<Widget> _chatMenuActions(
  BuildContext context,
  WidgetRef ref,
  ChatConversation conv,
) {
  final l10n = AppLocalizations.of(context)!;
  return [
    PopupMenuButton<String>(
      onSelected: (val) {
        if (val == 'profile') {
          context.go('/profile/${conv.profileCode}');
        } else if (val == 'block') {
          ref.read(conversationsProvider.notifier).blockConversation(conv.id);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('${conv.fullName} blocked.')),
          );
        } else if (val == 'report') {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Report submitted for ${conv.profileCode}.')),
          );
        }
      },
      itemBuilder: (_) => [
        const PopupMenuItem(value: 'profile', child: Text('View Full Profile')),
        PopupMenuItem(value: 'block', child: Text(l10n.blockUser)),
        PopupMenuItem(value: 'report', child: Text(l10n.reportUser)),
      ],
    ),
  ];
}

class _ConversationList extends StatelessWidget {
  const _ConversationList({
    required this.conversations,
    required this.selectedId,
    required this.onSelect,
  });

  final List<ChatConversation> conversations;
  final String? selectedId;
  final ValueChanged<ChatConversation> onSelect;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      itemCount: conversations.length,
      separatorBuilder: (_, _) => const Divider(),
      itemBuilder: (ctx, i) {
        final c = conversations[i];
        final selected = c.id == selectedId;
        return ListTile(
          selected: selected,
          selectedTileColor: InaiColors.primaryLight,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          leading: ProfileAvatar(initials: c.initials, size: 48),
          title: Row(
            children: [
              Expanded(
                child: Text(
                  c.fullName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
              Text(c.lastTime, style: Theme.of(context).textTheme.labelSmall),
            ],
          ),
          subtitle: Row(
            children: [
              Expanded(
                child: Text(
                  c.isBlocked ? 'Blocked conversation' : c.lastMessage,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
              if (c.unreadCount > 0)
                Container(
                  margin: const EdgeInsets.only(left: 6),
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: InaiColors.primary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${c.unreadCount}',
                    style: const TextStyle(color: Colors.white, fontSize: 11),
                  ),
                ),
            ],
          ),
          onTap: () => onSelect(c),
        );
      },
    );
  }
}

class _ChatPane extends ConsumerStatefulWidget {
  const _ChatPane({required this.conversation, required this.showHeader});

  final ChatConversation conversation;
  final bool showHeader;

  @override
  ConsumerState<_ChatPane> createState() => _ChatPaneState();
}

class _ChatPaneState extends ConsumerState<_ChatPane> {
  final _msgCtrl = TextEditingController();
  bool _hasPiiWarning = false;

  static final _phoneRegex = RegExp(r'\b\d{10}\b|\+?\d{2}[\s-]?\d{5}[\s-]?\d{5}');
  static final _emailRegex = RegExp(r'[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}');

  @override
  void dispose() {
    _msgCtrl.dispose();
    super.dispose();
  }

  void _checkPii(String text) {
    final containsPii = !widget.conversation.contactApproved &&
        (_phoneRegex.hasMatch(text) || _emailRegex.hasMatch(text));
    if (containsPii != _hasPiiWarning) {
      setState(() => _hasPiiWarning = containsPii);
    }
  }

  void _send() {
    final text = _msgCtrl.text.trim();
    if (text.isEmpty || widget.conversation.isBlocked) return;
    ref.read(conversationsProvider.notifier).sendMessage(widget.conversation.id, text);
    _msgCtrl.clear();
    setState(() => _hasPiiWarning = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final conv = widget.conversation;

    return Column(
      children: [
        if (widget.showHeader)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: const BoxDecoration(
              color: InaiColors.surface,
              border: Border(bottom: BorderSide(color: InaiColors.border)),
            ),
            child: Row(
              children: [
                ProfileAvatar(initials: conv.initials, size: 40),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${conv.fullName} (${conv.profileCode})',
                          style: Theme.of(context).textTheme.titleSmall),
                      Text(
                        conv.contactApproved
                            ? 'Contact Share Approved'
                            : 'Contact details masked until approved',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: conv.contactApproved
                                  ? InaiColors.trustEmerald
                                  : InaiColors.textSecondary,
                            ),
                      ),
                    ],
                  ),
                ),
                ..._chatMenuActions(context, ref, conv),
              ],
            ),
          ),

        // Persistent top safety banner
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          color: InaiColors.amberBg,
          child: Row(
            children: [
              const Icon(Icons.shield_outlined, size: 18, color: InaiColors.amberText),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.chatSafetyBanner,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: InaiColors.amberText,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
            ],
          ),
        ),

        // Message list
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: conv.messages.length,
            itemBuilder: (ctx, i) {
              final m = conv.messages[i];
              if (m.kind == ChatMessageKind.contactRequestCard) {
                return _SystemActionCard(
                  icon: Icons.vpn_key_outlined,
                  title: 'Contact Share Requested',
                  body: m.text,
                  color: InaiColors.primary,
                  actionLabel: conv.contactApproved ? null : l10n.approveShare,
                  onAction: () {
                    ref
                        .read(conversationsProvider.notifier)
                        .markContactApproved(conv.id);
                    ref
                        .read(matchesProvider.notifier)
                        .setContactStatus(conv.profileCode, ContactShareStatus.approved);
                  },
                );
              }
              if (m.kind == ChatMessageKind.contactApprovedCard) {
                return _SystemActionCard(
                  icon: Icons.verified_user_rounded,
                  title: 'Contact Share Approved',
                  body: m.text,
                  color: InaiColors.trustEmerald,
                );
              }
              if (m.kind == ChatMessageKind.system) {
                return Center(
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: InaiColors.border.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      m.text,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ),
                );
              }
              return Align(
                alignment: m.senderMe ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 420),
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: m.senderMe ? InaiColors.primary : InaiColors.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: m.senderMe ? null : Border.all(color: InaiColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment:
                        m.senderMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                    children: [
                      Text(
                        m.text,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: m.senderMe ? Colors.white : InaiColors.textPrimary,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        m.timestamp,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: m.senderMe
                                  ? Colors.white.withValues(alpha: 0.78)
                                  : InaiColors.textSecondary,
                              fontSize: 11,
                            ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),

        // PII regex warning banner
        if (_hasPiiWarning)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            color: InaiColors.dangerSoft,
            child: Row(
              children: [
                const Icon(Icons.warning_amber_rounded,
                    color: InaiColors.danger, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.chatPiiWarning,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: InaiColors.danger,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
              ],
            ),
          ),

        // Composer
        SafeArea(
          child: Container(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
            decoration: const BoxDecoration(
              color: InaiColors.surface,
              border: Border(top: BorderSide(color: InaiColors.border)),
            ),
            child: conv.isBlocked
                ? Center(
                    child: TextButton(
                      onPressed: () => ref
                          .read(conversationsProvider.notifier)
                          .unblockConversation(conv.id),
                      child: const Text('You blocked this member. Tap to unblock.'),
                    ),
                  )
                : Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _msgCtrl,
                          onChanged: _checkPii,
                          onSubmitted: (_) => _send(),
                          decoration: InputDecoration(
                            hintText: l10n.typeMessageHint,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filled(
                        style: IconButton.styleFrom(
                          backgroundColor: InaiColors.primary,
                          minimumSize: const Size(48, 48),
                        ),
                        onPressed: _send,
                        icon: const Icon(Icons.send_rounded),
                      ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }
}

class _SystemActionCard extends StatelessWidget {
  const _SystemActionCard({
    required this.icon,
    required this.title,
    required this.body,
    required this.color,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String body;
  final Color color;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 19),
              const SizedBox(width: 8),
              Text(
                title,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: color,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(body, style: Theme.of(context).textTheme.bodySmall),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 10),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: color),
              onPressed: onAction,
              child: Text(actionLabel!),
            ),
          ],
        ],
      ),
    );
  }
}
