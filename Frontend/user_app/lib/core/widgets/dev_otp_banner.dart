import 'package:flutter/material.dart';
import 'package:inai_matrimony_user/l10n/app_localizations.dart';

import '../theme/inai_theme.dart';

/// Soft Turmeric Amber banner shown when backend runs with Twilio disabled
/// and returns a `devOtp` code. Includes a 1-tap Autofill button.
class DevOtpBanner extends StatelessWidget {
  const DevOtpBanner({
    super.key,
    required this.devOtp,
    required this.onAutofill,
  });

  final String devOtp;
  final VoidCallback onAutofill;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: InaiColors.amberBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: InaiColors.accentGold.withValues(alpha: 0.7)),
      ),
      child: Row(
        children: [
          const Icon(Icons.developer_mode_rounded, color: InaiColors.amberText, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              l10n.devOtpBanner(devOtp),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: InaiColors.amberText,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
          const SizedBox(width: 8),
          TextButton.icon(
            onPressed: onAutofill,
            style: TextButton.styleFrom(
              foregroundColor: InaiColors.amberText,
              backgroundColor: Colors.white.withValues(alpha: 0.75),
              minimumSize: const Size(48, 36),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            icon: const Icon(Icons.auto_fix_high_rounded, size: 16),
            label: Text(l10n.autofill),
          ),
        ],
      ),
    );
  }
}
