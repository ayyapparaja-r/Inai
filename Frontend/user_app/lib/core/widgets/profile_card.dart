import 'package:flutter/material.dart';
import 'package:inai_matrimony_user/l10n/app_localizations.dart';

import '../models/models.dart';
import '../theme/inai_theme.dart';
import 'common_widgets.dart';

/// Respectful traditional Indian alliance card (never swipe-left/right).
class AllianceProfileCard extends StatelessWidget {
  const AllianceProfileCard({
    super.key,
    required this.profile,
    required this.onTap,
    required this.onSendInterest,
    required this.onToggleShortlist,
    required this.onChat,
    this.compact = false,
  });

  final MatchProfile profile;
  final VoidCallback onTap;
  final VoidCallback onSendInterest;
  final VoidCallback onToggleShortlist;
  final VoidCallback onChat;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final interestSent = profile.interestStatus == InterestStatus.sent ||
        profile.interestStatus == InterestStatus.accepted;
    final photoLocked = !profile.hasPhoto ||
        profile.photoPrivacy == PhotoPrivacyOption.acceptedMatchesOnly;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ProfileAvatar(
                    initials: profile.initials,
                    size: compact ? 58 : 72,
                    hasPhoto: profile.hasPhoto,
                    privacyLocked: photoLocked,
                    highlightGold: profile.isDailyPick,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                profile.fullName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: InaiColors.accentGoldSoft,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                '${profile.compatibilityScore}%',
                                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                      color: InaiColors.amberText,
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              profile.profileCode,
                              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: InaiColors.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                            if (profile.isVerified)
                              const VerifiedBadge(compact: true, label: 'Verified'),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: InaiColors.background,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: InaiColors.border),
                              ),
                              child: Text(
                                '${l10n.createdByLabel}: ${profile.createdBy}',
                                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                      color: InaiColors.textSecondary,
                                      fontSize: 11,
                                    ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${profile.age} yrs • ${profile.heightDisplay} • ${profile.motherTongue}',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: InaiColors.textPrimary,
                              ),
                        ),
                        Text(
                          '${profile.religion} • ${profile.community}${profile.subCaste.isNotEmpty ? ' (${profile.subCaste})' : ''}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 12,
                runSpacing: 6,
                children: [
                  _MetaChip(icon: Icons.school_outlined, text: profile.education),
                  _MetaChip(icon: Icons.work_outline_rounded, text: profile.occupation),
                  _MetaChip(icon: Icons.location_on_outlined, text: profile.city),
                ],
              ),
              if (!compact && profile.contactVisible == false) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.lock_outline_rounded,
                        size: 14, color: InaiColors.textSecondary),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        '${profile.maskedPhone} • Privacy protected until approved',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: InaiColors.textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    flex: 5,
                    child: FilledButton.icon(
                      onPressed: interestSent ? null : onSendInterest,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(48, 44),
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                      ),
                      icon: Icon(
                        interestSent ? Icons.check_rounded : Icons.favorite_border_rounded,
                        size: 17,
                      ),
                      label: Text(
                        interestSent ? l10n.interestSent : l10n.sendInterest,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton(
                    onPressed: onToggleShortlist,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(48, 44),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      backgroundColor: profile.isShortlisted ? InaiColors.accentGoldSoft : null,
                      side: BorderSide(
                        color: profile.isShortlisted ? InaiColors.accentGold : InaiColors.border,
                      ),
                    ),
                    child: Icon(
                      profile.isShortlisted
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_border_rounded,
                      size: 20,
                      color: profile.isShortlisted ? InaiColors.amberText : InaiColors.primary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton(
                    onPressed: onChat,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(48, 44),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                    ),
                    child: const Icon(Icons.chat_bubble_outline_rounded, size: 19),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: InaiColors.primary),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: InaiColors.textPrimary,
                ),
          ),
        ),
      ],
    );
  }
}
