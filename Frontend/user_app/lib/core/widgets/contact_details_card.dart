import 'package:flutter/material.dart';
import 'package:inai_matrimony_user/l10n/app_localizations.dart';

import '../models/models.dart';
import '../theme/inai_theme.dart';

/// Privacy-Gated Contact Details Card (BR-04 core invariant).
/// Never reveals raw phone/email unless `profile.contactVisible == true`.
class ContactDetailsCard extends StatelessWidget {
  const ContactDetailsCard({
    super.key,
    required this.profile,
    required this.onRequestContact,
    this.onManageSharing,
  });

  final MatchProfile profile;
  final VoidCallback onRequestContact;
  final VoidCallback? onManageSharing;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final visible = profile.contactVisible;
    final status = profile.contactStatus;

    final phoneToDisplay = visible
        ? (profile.realPhone ?? profile.maskedPhone)
        : profile.maskedPhone;
    final emailToDisplay = visible
        ? (profile.realEmail ?? profile.maskedEmail)
        : profile.maskedEmail;

    final isPending = status == ContactShareStatus.pendingOutgoing;
    final isPrivateClosed = status == ContactShareStatus.declined ||
        status == ContactShareStatus.revoked;

    return Card(
      color: visible ? InaiColors.trustEmeraldSoft : InaiColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: visible
              ? InaiColors.trustEmerald.withValues(alpha: 0.4)
              : InaiColors.border,
          width: 1.2,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  visible ? Icons.lock_open_rounded : Icons.lock_rounded,
                  color: visible ? InaiColors.trustEmerald : InaiColors.primary,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    visible ? l10n.contactDetailsApproved : l10n.contactDetailsPrivate,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: visible ? InaiColors.trustEmerald : InaiColors.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _ContactLine(
              icon: Icons.phone_outlined,
              label: l10n.phoneLabel,
              value: phoneToDisplay,
              locked: !visible,
            ),
            const SizedBox(height: 8),
            _ContactLine(
              icon: Icons.email_outlined,
              label: l10n.emailLabel,
              value: emailToDisplay,
              locked: !visible,
            ),
            const SizedBox(height: 14),
            if (visible) ...[
              Row(
                children: [
                  const Icon(Icons.verified_user_rounded,
                      size: 16, color: InaiColors.trustEmerald),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Mutually approved. You can revoke access anytime in Settings.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: InaiColors.trustEmerald,
                          ),
                    ),
                  ),
                ],
              ),
              if (onManageSharing != null) ...[
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: onManageSharing,
                  icon: const Icon(Icons.security_rounded, size: 18),
                  label: Text(l10n.contactSharingAudit),
                ),
              ],
            ] else if (isPending) ...[
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: null,
                  icon: const Icon(Icons.hourglass_top_rounded, size: 18),
                  label: Text(l10n.contactRequestPending),
                ),
              ),
            ] else if (isPrivateClosed) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: InaiColors.background,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: InaiColors.border),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.shield_outlined,
                        color: InaiColors.textSecondary, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n.contactDetailsPrivate,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: InaiColors.textSecondary,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
            ] else ...[
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: onRequestContact,
                  icon: const Icon(Icons.vpn_key_outlined, size: 18),
                  label: Text(l10n.requestContactDetails),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Phone and email are shared only after ${profile.fullName.split(' ').first} explicitly approves your request.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ContactLine extends StatelessWidget {
  const _ContactLine({
    required this.icon,
    required this.label,
    required this.value,
    required this.locked,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: InaiColors.border),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: InaiColors.textSecondary),
          const SizedBox(width: 10),
          Text(
            '$label: ',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    letterSpacing: locked ? 0.6 : 0.1,
                    color: locked ? InaiColors.textSecondary : InaiColors.textPrimary,
                  ),
            ),
          ),
          if (locked)
            const Icon(Icons.lock_outline_rounded, size: 16, color: InaiColors.primary),
        ],
      ),
    );
  }
}
