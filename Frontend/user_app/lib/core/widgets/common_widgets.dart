import 'package:flutter/material.dart';

import '../models/models.dart';
import '../theme/inai_theme.dart';

class VerifiedBadge extends StatelessWidget {
  const VerifiedBadge({super.key, this.label = 'Dual Verified', this.compact = false});

  final String label;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: compact ? 7 : 10, vertical: compact ? 3 : 5),
      decoration: BoxDecoration(
        color: InaiColors.trustEmeraldSoft,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: InaiColors.trustEmerald.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.verified_rounded,
            size: compact ? 13 : 15,
            color: InaiColors.trustEmerald,
          ),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: InaiColors.trustEmerald,
                    fontWeight: FontWeight.w700,
                    fontSize: compact ? 11 : 12,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({
    super.key,
    required this.initials,
    this.size = 56,
    this.privacyLocked = false,
    this.hasPhoto = true,
    this.highlightGold = false,
  });

  final String initials;
  final double size;
  final bool privacyLocked;
  final bool hasPhoto;
  final bool highlightGold;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: privacyLocked || !hasPhoto
              ? const [Color(0xFFEDE2E6), Color(0xFFDDCAD1)]
              : const [InaiColors.primary, InaiColors.primaryDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(size * 0.28),
        border: Border.all(
          color: highlightGold ? InaiColors.accentGold : InaiColors.border,
          width: highlightGold ? 2.2 : 1,
        ),
      ),
      alignment: Alignment.center,
      child: privacyLocked
          ? Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.lock_outline_rounded,
                  color: InaiColors.primaryDark,
                  size: size * 0.34,
                ),
                if (size >= 64)
                  Text(
                    initials,
                    style: TextStyle(
                      fontSize: size * 0.17,
                      fontWeight: FontWeight.w700,
                      color: InaiColors.primaryDark,
                    ),
                  ),
              ],
            )
          : Text(
              initials,
              style: TextStyle(
                color: hasPhoto ? Colors.white : InaiColors.primaryDark,
                fontSize: size * 0.34,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.6,
              ),
            ),
    );
  }
}

class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    required this.child,
    this.title,
    this.trailing,
    this.padding = const EdgeInsets.all(16),
    this.borderColor,
    this.color,
  });

  final Widget child;
  final String? title;
  final Widget? trailing;
  final EdgeInsetsGeometry padding;
  final Color? borderColor;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: color ?? InaiColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: borderColor ?? InaiColors.border, width: 1),
      ),
      child: Padding(
        padding: padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (title != null) ...[
              Row(
                children: [
                  Expanded(
                    child: Text(
                      title!,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: InaiColors.textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ),
                  ?trailing,
                ],
              ),
              const SizedBox(height: 12),
              const Divider(),
              const SizedBox(height: 12),
            ],
            child,
          ],
        ),
      ),
    );
  }
}

class InfoRow extends StatelessWidget {
  const InfoRow({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 4,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: InaiColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 6,
            child: Text(
              value.isEmpty ? '—' : value,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: InaiColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

String photoPrivacyLabel(PhotoPrivacyOption opt) {
  switch (opt) {
    case PhotoPrivacyOption.visibleToAll:
      return 'Visible to All';
    case PhotoPrivacyOption.verifiedMembersOnly:
      return 'Verified Members Only';
    case PhotoPrivacyOption.acceptedMatchesOnly:
      return 'Accepted Matches Only';
  }
}
