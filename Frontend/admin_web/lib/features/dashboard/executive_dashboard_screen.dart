import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/admin_models.dart';
import '../../core/providers/admin_providers.dart';
import '../../core/theme/admin_theme.dart';
import '../../core/widgets/status_badges.dart';

class ExecutiveDashboardScreen extends ConsumerWidget {
  const ExecutiveDashboardScreen({super.key});

  static const Map<String, String> _localeNames = {
    'en': 'English (en)',
    'ta': 'Tamil (ta)',
    'te': 'Telugu (te)',
    'ml': 'Malayalam (ml)',
    'kn': 'Kannada (kn)',
    'hi': 'Hindi (hi)',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final metricsAsync = ref.watch(dashboardMetricsProvider);

    return metricsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Failed to load dashboard metrics: $err'),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () =>
                  ref.read(dashboardMetricsProvider.notifier).refresh(),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
      data: (metrics) => SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SectionHeader(
              title: 'Executive Overview',
              subtitle:
                  'Live registration telemetry, dual-verification compliance, matchmaking activity, and safety queues.',
              trailing: OutlinedButton.icon(
                onPressed: () =>
                    ref.read(dashboardMetricsProvider.notifier).refresh(),
                icon: const Icon(Icons.refresh_rounded, size: 17),
                label: const Text('Refresh Metrics'),
              ),
            ),
            const SizedBox(height: 18),

            // Read-Only System Status Banner
            _SystemStatusBanner(metrics: metrics),
            const SizedBox(height: 20),

            // KPI Cards Grid (3 columns on desktop)
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 1100 ? 3 : 2;
                final cardWidth =
                    (constraints.maxWidth - (columns - 1) * 16) / columns;
                return Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: [
                    _KpiCard(
                      width: cardWidth,
                      title: 'Total Registered Users',
                      value: _formatInt(metrics.totalRegisteredUsers),
                      subtitle: 'All active & pending member profiles',
                      icon: Icons.groups_rounded,
                      accentColor: AdminColors.kumkumMaroon,
                    ),
                    _KpiCard(
                      width: cardWidth,
                      title: 'Dual-Verified Users',
                      value: _formatInt(metrics.dualVerifiedUsers),
                      subtitle:
                          '${_pct(metrics.dualVerifiedUsers, metrics.totalRegisteredUsers)}% Mobile + Email verified',
                      icon: Icons.verified_rounded,
                      accentColor: AdminColors.auspiciousEmerald,
                    ),
                    _KpiCard(
                      width: cardWidth,
                      title: 'Pending Verification',
                      value: _formatInt(metrics.pendingVerification),
                      subtitle: 'Awaiting mobile OTP or email confirmation',
                      icon: Icons.hourglass_top_rounded,
                      accentColor: AdminColors.softTurmericText,
                    ),
                    _KpiCard(
                      width: cardWidth,
                      title: 'Active Chats Today',
                      value: _formatInt(metrics.activeChatsToday),
                      subtitle: 'Mutual interest conversations active 24h',
                      icon: Icons.forum_rounded,
                      accentColor: AdminColors.infoBlue,
                    ),
                    _KpiCard(
                      width: cardWidth,
                      title: 'Contact Share Requests',
                      value:
                          '${metrics.contactSharesApproved} / ${metrics.contactSharesDenied}',
                      subtitle:
                          '${metrics.contactSharesApproved} Approved · ${metrics.contactSharesDenied} Denied',
                      icon: Icons.contact_phone_rounded,
                      accentColor: AdminColors.bridalGold,
                    ),
                    _KpiCard(
                      width: cardWidth,
                      title: 'Open Abuse Reports',
                      value: '${metrics.openAbuseReports}',
                      subtitle:
                          '${metrics.pendingPhotoModerations} photos also awaiting moderation',
                      icon: Icons.gpp_maybe_rounded,
                      accentColor: AdminColors.dangerRed,
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 24),

            // Distribution Charts Row
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _DistributionCard(
                    title: 'Registrations by Religion',
                    subtitle: 'Community breakdown across verified members',
                    data: metrics.byReligion,
                    barColor: AdminColors.kumkumMaroon,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _DistributionCard(
                    title: 'Registrations by Language',
                    subtitle: '6 launch locales (en, ta, te, ml, kn, hi)',
                    data: metrics.byLanguage.map(
                      (k, v) => MapEntry(_localeNames[k] ?? k, v),
                    ),
                    barColor: AdminColors.bridalGold,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _DistributionCard(
                    title: 'Registrations by Gender',
                    subtitle: 'Active matchmaking pool balance',
                    data: metrics.byGender,
                    barColor: AdminColors.auspiciousEmerald,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static String _formatInt(int value) {
    final s = value.toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      final remaining = s.length - i;
      if (i > 0 && remaining % 3 == 0) {
        buf.write(',');
      }
      buf.write(s[i]);
    }
    return buf.toString();
  }

  static String _pct(int part, int total) {
    if (total <= 0) return '0.0';
    return ((part / total) * 100).toStringAsFixed(1);
  }
}

class _SystemStatusBanner extends StatelessWidget {
  const _SystemStatusBanner({required this.metrics});

  final DashboardMetrics metrics;

  @override
  Widget build(BuildContext context) {
    final twilioLabel = metrics.twilioEnabled ? 'ON' : 'OFF';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: AdminColors.pureWarmWhite,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: metrics.twilioEnabled
              ? AdminColors.auspiciousEmerald.withValues(alpha: 0.45)
              : AdminColors.bridalGold.withValues(alpha: 0.65),
          width: 1.2,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: metrics.twilioEnabled
                  ? AdminColors.emeraldSoft
                  : AdminColors.softTurmericBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              Icons.settings_input_antenna_rounded,
              color: metrics.twilioEnabled
                  ? AdminColors.auspiciousEmerald
                  : AdminColors.softTurmericText,
              size: 20,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'System Verification & Runtime Status (Read-Only)',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13.5,
                    color: AdminColors.charcoalInk,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  metrics.twilioEnabled
                      ? 'Production SMS & OTP delivery active via Twilio Verify.'
                      : 'Running in non-production verification mode; Dev OTP responses ${metrics.devOtpExposed ? 'exposed for QA' : 'masked'}.',
                  style: const TextStyle(
                    color: AdminColors.warmSlate,
                    fontSize: 12.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          StatusPill(
            label: 'Environment: ${metrics.activeProfile}',
            backgroundColor: metrics.activeProfile == 'PROD'
                ? AdminColors.emeraldSoft
                : AdminColors.softTurmericBg,
            foregroundColor: metrics.activeProfile == 'PROD'
                ? AdminColors.auspiciousEmerald
                : AdminColors.softTurmericText,
          ),
          const SizedBox(width: 10),
          StatusPill(
            label: 'Twilio Verification: $twilioLabel',
            backgroundColor: metrics.twilioEnabled
                ? AdminColors.emeraldSoft
                : AdminColors.warmIvoryBlush,
            foregroundColor: metrics.twilioEnabled
                ? AdminColors.auspiciousEmerald
                : AdminColors.kumkumMaroon,
            borderColor: AdminColors.border,
            icon: metrics.twilioEnabled
                ? Icons.check_circle_rounded
                : Icons.toggle_off_rounded,
          ),
        ],
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.width,
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
  });

  final double width;
  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.11),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(icon, color: accentColor, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: AdminColors.warmSlate,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      value,
                      style: const TextStyle(
                        color: AdminColors.charcoalInk,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: AdminColors.warmSlate,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DistributionCard extends StatelessWidget {
  const _DistributionCard({
    required this.title,
    required this.subtitle,
    required this.data,
    required this.barColor,
  });

  final String title;
  final String subtitle;
  final Map<String, int> data;
  final Color barColor;

  @override
  Widget build(BuildContext context) {
    final total = data.values.fold<int>(0, (sum, v) => sum + v);
    final entries = data.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 15,
                color: AdminColors.charcoalInk,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              subtitle,
              style: const TextStyle(
                color: AdminColors.warmSlate,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 16),
            for (final entry in entries) ...[
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            entry.key,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AdminColors.charcoalInk,
                            ),
                          ),
                        ),
                        Text(
                          '${entry.value} (${total > 0 ? ((entry.value / total) * 100).toStringAsFixed(1) : '0'}%)',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AdminColors.warmSlate,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: total > 0 ? entry.value / total : 0,
                        minHeight: 8,
                        backgroundColor: AdminColors.warmIvoryBlush,
                        valueColor: AlwaysStoppedAnimation<Color>(barColor),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
