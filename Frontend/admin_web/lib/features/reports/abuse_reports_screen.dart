import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/admin_models.dart';
import '../../core/providers/admin_providers.dart';
import '../../core/theme/admin_theme.dart';
import '../../core/widgets/status_badges.dart';

class AbuseReportsScreen extends ConsumerStatefulWidget {
  const AbuseReportsScreen({super.key});

  @override
  ConsumerState<AbuseReportsScreen> createState() => _AbuseReportsScreenState();
}

class _AbuseReportsScreenState extends ConsumerState<AbuseReportsScreen> {
  String _statusFilter = 'OPEN';
  final Map<String, TextEditingController> _noteControllers = {};

  TextEditingController _controllerFor(String reportId, String? initial) {
    return _noteControllers.putIfAbsent(
      reportId,
      () => TextEditingController(text: initial ?? ''),
    );
  }

  @override
  void dispose() {
    for (final c in _noteControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _takeAction(AbuseReportItem report, String action) async {
    final note = _controllerFor(report.reportId, report.resolutionNote)
        .text
        .trim();
    if (note.length < 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please enter a resolution note (min 4 characters) before applying an enforcement action.',
          ),
        ),
      );
      return;
    }

    await ref.read(adminApiClientProvider).resolveAbuseReport(
          reportId: report.reportId,
          action: action,
          resolutionNote: note,
        );
    ref.invalidate(abuseReportsListProvider);
    ref.invalidate(usersListProvider);
    ref.read(dashboardMetricsProvider.notifier).refresh();
    ref.invalidate(auditLogsListProvider);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Report ${report.reportId} updated with action $action.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final reportsAsync = ref.watch(abuseReportsListProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            title: 'Trust, Safety & Abuse Reports Queue',
            subtitle:
                'Investigate Fake Profile, Harassment, Financial Scam, and Inappropriate Chat escalations with full audit traceability.',
            trailing: SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'OPEN', label: Text('Open')),
                ButtonSegment(value: 'RESOLVED', label: Text('Resolved')),
                ButtonSegment(value: 'DISMISSED', label: Text('Dismissed')),
                ButtonSegment(value: 'ALL', label: Text('All')),
              ],
              selected: {_statusFilter},
              onSelectionChanged: (set) =>
                  setState(() => _statusFilter = set.first),
            ),
          ),
          const SizedBox(height: 20),
          reportsAsync.when(
            loading: () => const Center(
              child: Padding(
                padding: EdgeInsets.all(40),
                child: CircularProgressIndicator(),
              ),
            ),
            error: (err, _) => Text('Failed to load abuse reports: $err'),
            data: (reports) {
              final filtered = _statusFilter == 'ALL'
                  ? reports
                  : reports.where((r) => r.status == _statusFilter).toList();
              if (filtered.isEmpty) {
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(48),
                    child: Column(
                      children: const [
                        Icon(
                          Icons.verified_user_rounded,
                          size: 42,
                          color: AdminColors.auspiciousEmerald,
                        ),
                        SizedBox(height: 12),
                        Text(
                          'No abuse reports in this queue.',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }

              return Column(
                children: [
                  for (final report in filtered) ...[
                    _AbuseReportCard(
                      report: report,
                      noteController: _controllerFor(
                        report.reportId,
                        report.resolutionNote,
                      ),
                      onAction: (action) => _takeAction(report, action),
                    ),
                    const SizedBox(height: 16),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _AbuseReportCard extends StatelessWidget {
  const _AbuseReportCard({
    required this.report,
    required this.noteController,
    required this.onAction,
  });

  final AbuseReportItem report;
  final TextEditingController noteController;
  final ValueChanged<String> onAction;

  @override
  Widget build(BuildContext context) {
    final isOpen = report.status == 'OPEN';
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                StatusPill.reportCategory(report.category),
                const SizedBox(width: 10),
                StatusPill(
                  label: report.status,
                  backgroundColor: isOpen
                      ? AdminColors.softTurmericBg
                      : (report.status == 'RESOLVED'
                          ? AdminColors.emeraldSoft
                          : AdminColors.warmIvoryBlush),
                  foregroundColor: isOpen
                      ? AdminColors.softTurmericText
                      : (report.status == 'RESOLVED'
                          ? AdminColors.auspiciousEmerald
                          : AdminColors.warmSlate),
                ),
                if (report.actionTaken != null) ...[
                  const SizedBox(width: 8),
                  StatusPill(
                    label: 'Action: ${report.actionTaken}',
                    backgroundColor: AdminColors.warmIvoryBlush,
                    foregroundColor: AdminColors.kumkumMaroon,
                    borderColor: AdminColors.border,
                  ),
                ],
                const Spacer(),
                Text(
                  '${report.reportId} · Filed ${report.createdAt}',
                  style: const TextStyle(
                    color: AdminColors.warmSlate,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Reporter vs Reported Summary
            Row(
              children: [
                Expanded(
                  child: _PartyBox(
                    label: 'REPORTED MEMBER',
                    name: report.reportedName,
                    profileId: report.reportedProfileId,
                    highlight: true,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: _PartyBox(
                    label: 'REPORTED BY',
                    name: report.reporterName,
                    profileId: report.reporterProfileId,
                    highlight: false,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Context Snapshot
            const Text(
              'EVIDENCE / CONTEXT SNAPSHOT',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.9,
                color: AdminColors.warmSlate,
              ),
            ),
            const SizedBox(height: 6),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AdminColors.warmIvoryBlush,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AdminColors.border),
              ),
              child: Text(
                report.contextSnapshot,
                style: const TextStyle(
                  fontSize: 13.5,
                  height: 1.5,
                  color: AdminColors.charcoalInk,
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Resolution Note & Actions
            TextField(
              controller: noteController,
              enabled: isOpen,
              decoration: const InputDecoration(
                labelText: 'Resolution Note (Required for Enforcement)',
                hintText:
                    'Document verification findings and rationale for Audit Log...',
              ),
            ),
            if (isOpen) ...[
              const SizedBox(height: 14),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => onAction('DISMISS'),
                    icon: const Icon(Icons.done_all_rounded, size: 17),
                    label: const Text('Dismiss'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => onAction('WARN'),
                    icon: const Icon(
                      Icons.warning_amber_rounded,
                      size: 17,
                      color: AdminColors.softTurmericText,
                    ),
                    label: const Text(
                      'Warn User',
                      style: TextStyle(color: AdminColors.softTurmericText),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AdminColors.bridalGold),
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => onAction('MUTE_CHAT'),
                    icon: const Icon(
                      Icons.voice_over_off_rounded,
                      size: 17,
                      color: AdminColors.infoBlue,
                    ),
                    label: const Text(
                      'Mute Chat',
                      style: TextStyle(color: AdminColors.infoBlue),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AdminColors.infoBlue),
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: () => onAction('BAN'),
                    icon: const Icon(Icons.block_rounded, size: 17),
                    label: const Text('Permanent Ban'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AdminColors.dangerRed,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PartyBox extends StatelessWidget {
  const _PartyBox({
    required this.label,
    required this.name,
    required this.profileId,
    required this.highlight,
  });

  final String label;
  final String name;
  final String profileId;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: highlight ? AdminColors.dangerSoft.withValues(alpha: 0.45) : AdminColors.warmIvoryBlush,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: highlight
              ? AdminColors.dangerRed.withValues(alpha: 0.3)
              : AdminColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
              color: highlight ? AdminColors.dangerRed : AdminColors.warmSlate,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '$name · $profileId',
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 13.5,
              color: AdminColors.charcoalInk,
            ),
          ),
        ],
      ),
    );
  }
}
