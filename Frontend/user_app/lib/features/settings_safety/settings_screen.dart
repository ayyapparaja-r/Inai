import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:inai_matrimony_user/l10n/app_localizations.dart';

import '../../core/models/models.dart';
import '../../core/providers/app_providers.dart';
import '../../core/theme/inai_theme.dart';
import '../../core/widgets/common_widgets.dart';

/// Screen 29: Settings & Privacy Center — live 6-language switcher, Photo Privacy,
/// Contact Sharing Audit with Revoke, Blocked Users, Hide/Delete Account.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final activeLang = ref.watch(localeProvider).languageCode;
    final draft = ref.watch(profileDraftProvider);
    final auth = ref.watch(authProvider);
    final shares = ref
        .watch(contactSharesProvider)
        .where((s) => s.status == ContactShareStatus.approved)
        .toList();
    final blocked = ref.watch(conversationsProvider).where((c) => c.isBlocked).toList();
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
        title: Text(l10n.navSettings),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Live 6-Language Switcher
          SectionCard(
            title: l10n.settingsLanguage,
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: LanguageOption.all
                  .map(
                    (lang) => ChoiceChip(
                      label: Text(lang.nativeName),
                      selected: activeLang == lang.code,
                      onSelected: (_) =>
                          ref.read(localeProvider.notifier).setLocale(lang.code),
                    ),
                  )
                  .toList(),
            ),
          ),
          const SizedBox(height: 16),

          // Photo Privacy
          SectionCard(
            title: l10n.photoPrivacy,
            child: RadioGroup<PhotoPrivacyOption>(
              groupValue: draft.photoPrivacy,
              onChanged: (v) {
                if (v == null) return;
                ref
                    .read(profileDraftProvider.notifier)
                    .update((d) => d.copyWith(photoPrivacy: v));
              },
              child: Column(
                children: PhotoPrivacyOption.values
                    .map(
                      (opt) => RadioListTile<PhotoPrivacyOption>(
                        contentPadding: EdgeInsets.zero,
                        value: opt,
                        title: Text(photoPrivacyLabel(opt)),
                      ),
                    )
                    .toList(),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Contact Sharing Audit with 1-tap Revoke
          SectionCard(
            title: l10n.contactSharingAudit,
            trailing: TextButton(
              onPressed: () => context.go('/interests?tab=2'),
              child: const Text('Manage All'),
            ),
            child: shares.isEmpty
                ? const Text('Your contact details are currently hidden from everyone.')
                : Column(
                    children: shares
                        .map(
                          (s) => ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(Icons.lock_open_rounded,
                                color: InaiColors.trustEmerald),
                            title: Text('${s.fullName} (${s.profileCode})'),
                            subtitle: Text('Approved • ${s.requestedAt}'),
                            trailing: TextButton(
                              onPressed: () => ref
                                  .read(contactSharesProvider.notifier)
                                  .updateStatus(s.id, ContactShareStatus.revoked),
                              child: Text(
                                l10n.revokeAccess,
                                style: const TextStyle(color: InaiColors.danger),
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
          ),
          const SizedBox(height: 16),

          // Blocked Users
          SectionCard(
            title: l10n.blockedUsers,
            child: blocked.isEmpty
                ? const Text('No blocked profiles.')
                : Column(
                    children: blocked
                        .map(
                          (c) => ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text('${c.fullName} (${c.profileCode})'),
                            trailing: TextButton(
                              onPressed: () => ref
                                  .read(conversationsProvider.notifier)
                                  .unblockConversation(c.id),
                              child: const Text('Unblock'),
                            ),
                          ),
                        )
                        .toList(),
                  ),
          ),
          const SizedBox(height: 16),

          // Account Visibility / Hide / Delete
          SectionCard(
            title: 'Account Control',
            child: Column(
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.hideAccount),
                  subtitle: const Text(
                      'Pause visibility in searches while keeping your matches safe.'),
                  value: auth.isHidden,
                  onChanged: (v) => ref.read(authProvider.notifier).toggleHidden(v),
                ),
                const Divider(),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading:
                      const Icon(Icons.delete_outline_rounded, color: InaiColors.danger),
                  title: Text(
                    l10n.deleteAccount,
                    style: const TextStyle(
                        color: InaiColors.danger, fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text('Permanently remove profile & contact data.'),
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content:
                            Text('Account deletion requires confirmation via verified OTP.'),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
