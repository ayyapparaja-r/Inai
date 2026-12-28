import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:inai_matrimony_user/l10n/app_localizations.dart';

import '../../core/data/master_data.dart';
import '../../core/providers/app_providers.dart';
import '../../core/theme/inai_theme.dart';
import '../../core/widgets/common_widgets.dart';

/// Screen 30: My Profile live preview.
class MyProfileScreen extends ConsumerWidget {
  const MyProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final auth = ref.watch(authProvider);
    final draft = ref.watch(profileDraftProvider);
    final isWide = MediaQuery.of(context).size.width > 1024;
    final name = draft.fullName.isEmpty ? auth.fullName : draft.fullName;
    final initials = name
        .split(' ')
        .where((p) => p.isNotEmpty)
        .take(2)
        .map((p) => p[0].toUpperCase())
        .join();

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
        title: Text(l10n.navMyProfile),
        actions: [
          FilledButton.icon(
            onPressed: () => context.go('/wizard'),
            icon: const Icon(Icons.edit_rounded, size: 17),
            label: const Text('Edit'),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  ProfileAvatar(
                    initials: initials.isEmpty ? 'IM' : initials,
                    size: 76,
                    highlightGold: true,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(name, style: Theme.of(context).textTheme.headlineSmall),
                        const SizedBox(height: 4),
                        Text('ID: ${auth.profileCode} • ${draft.createdFor}'),
                        const SizedBox(height: 6),
                        if (auth.isDualVerified)
                          const VerifiedBadge(label: 'Dual-Verified'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          SectionCard(
            title: l10n.stepReligionCulture,
            child: Column(
              children: [
                InfoRow(label: l10n.religion, value: draft.religion),
                InfoRow(label: l10n.motherTongue, value: draft.motherTongue),
                if (draft.religion == 'Hindu') ...[
                  InfoRow(label: l10n.casteCommunity, value: draft.caste),
                  InfoRow(label: l10n.rasi, value: draft.rasi),
                  InfoRow(label: l10n.nakshatra, value: draft.nakshatra),
                  InfoRow(label: l10n.dosham, value: draft.dosham),
                ] else if (draft.religion == 'Muslim') ...[
                  InfoRow(label: l10n.sect, value: draft.sect),
                  InfoRow(label: l10n.religiousPractice, value: draft.religiousPractice),
                ] else if (draft.religion == 'Christian') ...[
                  InfoRow(label: l10n.denomination, value: draft.denomination),
                  InfoRow(label: l10n.dioceseParish, value: draft.dioceseParish),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          SectionCard(
            title: l10n.educationCareer,
            child: Column(
              children: [
                InfoRow(label: l10n.qualification, value: draft.qualification),
                InfoRow(label: l10n.occupation, value: draft.occupation),
                InfoRow(label: l10n.annualIncome, value: draft.annualIncome),
                InfoRow(label: l10n.workLocation, value: draft.workCity),
                InfoRow(
                    label: l10n.heightLabel,
                    value: MasterData.formatHeight(draft.heightCm)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SectionCard(
            title: l10n.photoPrivacy,
            child: InfoRow(
              label: 'Current setting',
              value: photoPrivacyLabel(draft.photoPrivacy),
            ),
          ),
        ],
      ),
    );
  }
}
