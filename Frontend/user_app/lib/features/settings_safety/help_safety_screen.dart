import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inai_matrimony_user/l10n/app_localizations.dart';

import '../../core/providers/app_providers.dart';
import '../../core/theme/inai_theme.dart';
import '../../core/widgets/common_widgets.dart';

/// Screen 32: Help & Safety — Traditional Indian safety checklist, Report Fraud form,
/// FAQs, and Contact Support.
class HelpSafetyScreen extends ConsumerStatefulWidget {
  const HelpSafetyScreen({super.key});

  @override
  ConsumerState<HelpSafetyScreen> createState() => _HelpSafetyScreenState();
}

class _HelpSafetyScreenState extends ConsumerState<HelpSafetyScreen> {
  final _targetIdCtrl = TextEditingController();
  final _detailsCtrl = TextEditingController();
  String _category = 'Suspicious Financial Request';

  @override
  void dispose() {
    _targetIdCtrl.dispose();
    _detailsCtrl.dispose();
    super.dispose();
  }

  void _submitReport() {
    if (_detailsCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please share brief details so our Trust Team can act.')),
      );
      return;
    }
    try {
      ref.read(apiClientProvider).submitReport({
        'targetProfileCode': _targetIdCtrl.text.trim(),
        'category': _category,
        'details': _detailsCtrl.text.trim(),
      });
    } catch (_) {}
    _targetIdCtrl.clear();
    _detailsCtrl.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Safety report received. Our Trust & Safety team will review promptly.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isWide = MediaQuery.of(context).size.width > 1024;

    const checklist = [
      'Involve parents or trusted elders early before moving outside Inai chat.',
      'Never transfer money, gifts, customs fees, or share bank OTPs with anyone.',
      'Use Contact Share Request so phone numbers remain protected until approved.',
      'Verify workplace, family background, and meet initially in safe public places.',
      'Report impersonation, abusive language, or financial requests immediately.',
    ];

    const faqs = [
      (
        'Can Gold/Diamond members view my phone number without asking?',
        'Never. Contact details are strictly masked for everyone—including paid plans—until you explicitly click Approve Share.'
      ),
      (
        'Can I revoke contact access after approving it?',
        'Yes. Open Settings → Contact Sharing Audit (or Interests → Active Shares) and tap Revoke Access anytime.'
      ),
      (
        'How does Dual Verification protect families?',
        'Every account must verify both Mobile OTP and Email OTP before accessing search, matches, or chat.'
      ),
    ];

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
        title: Text(l10n.navHelpSafety),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          SectionCard(
            title: l10n.safetyChecklist,
            borderColor: InaiColors.trustEmerald.withValues(alpha: 0.35),
            child: Column(
              children: checklist
                  .map(
                    (tip) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.verified_user_rounded,
                              color: InaiColors.trustEmerald, size: 19),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(tip, style: Theme.of(context).textTheme.bodyMedium),
                          ),
                        ],
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          const SizedBox(height: 16),

          SectionCard(
            title: l10n.reportFraud,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _targetIdCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Profile ID (Optional, e.g. IM10248)',
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _category,
                  decoration: const InputDecoration(labelText: 'Reason'),
                  items: const [
                    'Suspicious Financial Request',
                    'Fake / Impersonated Profile',
                    'Harassment or Inappropriate Message',
                    'Incorrect Marital Status / Details',
                  ].map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                  onChanged: (v) =>
                      setState(() => _category = v ?? 'Suspicious Financial Request'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _detailsCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Describe the concern',
                  ),
                ),
                const SizedBox(height: 14),
                FilledButton.icon(
                  onPressed: _submitReport,
                  icon: const Icon(Icons.flag_outlined, size: 18),
                  label: Text(l10n.reportFraud),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          SectionCard(
            title: l10n.faqsTitle,
            child: Column(
              children: faqs
                  .map(
                    (item) => ExpansionTile(
                      tilePadding: EdgeInsets.zero,
                      title: Text(item.$1,
                          style: Theme.of(context).textTheme.titleSmall),
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Text(item.$2,
                              style: Theme.of(context).textTheme.bodySmall),
                        ),
                      ],
                    ),
                  )
                  .toList(),
            ),
          ),
          const SizedBox(height: 16),

          SectionCard(
            title: l10n.contactSupport,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const InfoRow(label: 'Trust Helpline', value: '+91 44 4000 1800 (9 AM – 8 PM IST)'),
                const InfoRow(label: 'Safety Desk Email', value: 'safety@inaimatrimony.example'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
