import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:inai_matrimony_user/l10n/app_localizations.dart';

import '../../core/models/models.dart';
import '../../core/providers/app_providers.dart';
import '../../core/theme/inai_theme.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/contact_details_card.dart';

/// Screens 18–20: Alliance Profile Detail with hero banner, adaptive religion card,
/// Privacy-Gated Contact Details Card, Partner Preference Match, and sticky bottom bar.
class ProfileDetailScreen extends ConsumerStatefulWidget {
  const ProfileDetailScreen({super.key, required this.profileCode});

  final String profileCode;

  @override
  ConsumerState<ProfileDetailScreen> createState() => _ProfileDetailScreenState();
}

class _ProfileDetailScreenState extends ConsumerState<ProfileDetailScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref.read(matchesProvider.notifier).loadProfileDetail(widget.profileCode),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final matches = ref.watch(matchesProvider);
    final profile = matches.firstWhere(
      (m) => m.profileCode == widget.profileCode,
      orElse: () => matches.first,
    );

    final interestSent = profile.interestStatus == InterestStatus.sent ||
        profile.interestStatus == InterestStatus.accepted;
    final photoLocked = !profile.hasPhoto ||
        profile.photoPrivacy == PhotoPrivacyOption.acceptedMatchesOnly;

    return Scaffold(
      backgroundColor: InaiColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.canPop() ? context.pop() : context.go('/matches'),
        ),
        title: Text('${profile.fullName} (${profile.profileCode})'),
        actions: [
          IconButton(
            tooltip: l10n.shortlistAction,
            icon: Icon(
              profile.isShortlisted
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_border_rounded,
              color: profile.isShortlisted ? InaiColors.amberText : null,
            ),
            onPressed: () =>
                ref.read(matchesProvider.notifier).toggleShortlist(profile.profileCode),
          ),
          PopupMenuButton<String>(
            onSelected: (v) {
              if (v == 'report') {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Report dialog opened for ${profile.profileCode}.')),
                );
              } else if (v == 'compat') {
                context.go('/compatibility/${profile.profileCode}');
              }
            },
            itemBuilder: (_) => [
              PopupMenuItem(
                value: 'compat',
                child: Text(l10n.compatibilityTitle),
              ),
              PopupMenuItem(
                value: 'report',
                child: Text(l10n.reportUser),
              ),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        children: [
          // Hero Banner
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ProfileAvatar(
                    initials: profile.initials,
                    size: 92,
                    hasPhoto: profile.hasPhoto,
                    privacyLocked: photoLocked,
                    highlightGold: true,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          profile.fullName,
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            if (profile.isVerified)
                              const VerifiedBadge(label: 'Dual-Verified'),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: InaiColors.primaryLight,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Text(
                                '${l10n.createdByLabel}: ${profile.createdBy}',
                                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                      color: InaiColors.primaryDark,
                                    ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: InaiColors.accentGoldSoft,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Text(
                                '${profile.compatibilityScore}% Match',
                                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                      color: InaiColors.amberText,
                                    ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${profile.age} yrs • ${profile.heightDisplay} • ${profile.maritalStatus}',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        Text(
                          '${profile.city}, ${profile.state}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Privacy-Gated Contact Details Card (BR-04)
          ContactDetailsCard(
            profile: profile,
            onRequestContact: () {
              ref.read(matchesProvider.notifier).requestContact(profile.profileCode);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Contact Share request sent. Awaiting explicit approval.'),
                ),
              );
            },
            onManageSharing: () => context.go('/interests?tab=2'),
          ),
          const SizedBox(height: 16),

          // About
          SectionCard(
            title: l10n.aboutMe,
            child: Text(profile.about, style: Theme.of(context).textTheme.bodyLarge),
          ),
          const SizedBox(height: 16),

          // Adaptive Religion & Cultural / Horoscope Card
          SectionCard(
            title: l10n.stepReligionCulture,
            trailing: TextButton.icon(
              onPressed: () => context.go('/compatibility/${profile.profileCode}'),
              icon: const Icon(Icons.auto_awesome_rounded, size: 17),
              label: const Text('Check Match'),
            ),
            child: Column(
              children: [
                InfoRow(label: l10n.religion, value: profile.religion),
                InfoRow(label: l10n.motherTongue, value: profile.motherTongue),
                if (profile.religion == 'Hindu') ...[
                  InfoRow(label: l10n.casteCommunity, value: profile.community),
                  InfoRow(label: l10n.subCaste, value: profile.subCaste),
                  InfoRow(label: l10n.rasi, value: profile.rasi),
                  InfoRow(label: l10n.nakshatra, value: profile.nakshatra),
                  InfoRow(label: l10n.dosham, value: profile.dosham),
                ] else ...[
                  InfoRow(label: 'Community / Heritage', value: profile.community),
                  InfoRow(label: 'Tradition / Practice', value: profile.sectOrDenomination),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Education & Career
          SectionCard(
            title: l10n.educationCareer,
            child: Column(
              children: [
                InfoRow(label: l10n.qualification, value: profile.education),
                InfoRow(label: l10n.occupation, value: profile.occupation),
                InfoRow(label: l10n.annualIncome, value: profile.income),
                InfoRow(label: l10n.workLocation, value: '${profile.city}, ${profile.state}'),
                InfoRow(label: l10n.dietLabel, value: profile.diet),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Family Details
          SectionCard(
            title: l10n.familyDetails,
            child: Column(
              children: [
                InfoRow(label: l10n.familyType, value: profile.familyType),
                InfoRow(label: l10n.familyValues, value: profile.familyValues),
                InfoRow(label: l10n.fathersOccupation, value: profile.fathersOccupation),
                InfoRow(label: l10n.mothersOccupation, value: profile.mothersOccupation),
                InfoRow(label: 'Siblings', value: profile.siblingsText),
                InfoRow(label: l10n.nativePlace, value: profile.nativePlace),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Partner Preference Match Card
          SectionCard(
            title: l10n.partnerMatch,
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: profile.matchHighlights
                  .map(
                    (h) => Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                      decoration: BoxDecoration(
                        color: InaiColors.trustEmeraldSoft,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.check_circle_rounded,
                              size: 16, color: InaiColors.trustEmerald),
                          const SizedBox(width: 6),
                          Text(
                            h,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: InaiColors.trustEmerald,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ],
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: const BoxDecoration(
            color: InaiColors.surface,
            border: Border(top: BorderSide(color: InaiColors.border)),
          ),
          child: Row(
            children: [
              Expanded(
                flex: 2,
                child: FilledButton.icon(
                  onPressed: interestSent
                      ? null
                      : () => ref
                          .read(matchesProvider.notifier)
                          .sendInterest(profile.profileCode),
                  icon: Icon(
                    interestSent ? Icons.check_rounded : Icons.favorite_rounded,
                    size: 18,
                  ),
                  label: Text(interestSent ? l10n.interestSent : l10n.sendInterest),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    ref.read(conversationsProvider.notifier).openOrCreateForProfile(profile);
                    context.go('/chats');
                  },
                  icon: const Icon(Icons.chat_bubble_outline_rounded, size: 18),
                  label: Text(l10n.chatAction),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
