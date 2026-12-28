import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/admin_api_client.dart';
import '../../core/providers/admin_providers.dart';
import '../../core/theme/admin_theme.dart';
import '../../core/widgets/status_badges.dart';

class AuditLogsScreen extends ConsumerStatefulWidget {
  const AuditLogsScreen({super.key});

  @override
  ConsumerState<AuditLogsScreen> createState() => _AuditLogsScreenState();
}

class _AuditLogsScreenState extends ConsumerState<AuditLogsScreen> {
  String _roleFilter = 'ALL';
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final metrics = ref.watch(dashboardMetricsProvider).valueOrNull;
    final locales = ref.watch(availableLocalesProvider);
    final logsAsync = ref.watch(auditLogsListProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            title: 'System Configuration & Immutable Audit Logs',
            subtitle:
                'Read-only runtime governance snapshot paired with a tamper-evident chronological record of all administrative actions.',
            trailing: OutlinedButton.icon(
              onPressed: () => ref.invalidate(auditLogsListProvider),
              icon: const Icon(Icons.refresh_rounded, size: 17),
              label: const Text('Reload Audit Trail'),
            ),
          ),
          const SizedBox(height: 18),

          // Read-Only System Configuration Panel
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: const [
                      Icon(
                        Icons.tune_rounded,
                        color: AdminColors.kumkumMaroon,
                        size: 20,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'System Configuration (Read-Only)',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 14,
                    runSpacing: 12,
                    children: [
                      _ConfigTile(
                        label: 'Active Spring Profile',
                        value: metrics?.activeProfile ?? 'DEV',
                      ),
                      _ConfigTile(
                        label: 'Twilio Verification',
                        value: (metrics?.twilioEnabled ?? false)
                            ? 'ON (Live SMS)'
                            : 'OFF (Dev/Mock OTP)',
                      ),
                      _ConfigTile(
                        label: 'Dev OTP Exposure',
                        value: (metrics?.devOtpExposed ?? true)
                            ? 'ENABLED (Non-Prod Only)'
                            : 'DISABLED',
                      ),
                      const _ConfigTile(
                        label: 'Admin API Base URL',
                        value: EnvConfig.apiBaseUrl,
                      ),
                      _ConfigTile(
                        label: 'Configured i18n Locales',
                        value: '${locales.length} (${locales.join(', ')})',
                      ),
                      const _ConfigTile(
                        label: 'RBAC Enforcement',
                        value: 'ROLE_ADMIN_* Isolated',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Audit Log Filter Toolbar
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Expanded(
                    flex: 4,
                    child: TextField(
                      controller: _searchController,
                      decoration: const InputDecoration(
                        hintText:
                            'Filter logs by actor email, action, target ID, or metadata...',
                        prefixIcon: Icon(Icons.search_rounded, size: 19),
                      ),
                      onChanged: (v) => setState(() => _query = v.trim()),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    flex: 2,
                    child: DropdownButtonFormField<String>(
                      initialValue: _roleFilter,
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: 'Actor Role'),
                      items: const [
                        DropdownMenuItem(value: 'ALL', child: Text('All Roles')),
                        DropdownMenuItem(
                          value: 'SUPER_ADMIN',
                          child: Text('SUPER_ADMIN'),
                        ),
                        DropdownMenuItem(
                          value: 'MODERATOR',
                          child: Text('MODERATOR'),
                        ),
                        DropdownMenuItem(
                          value: 'SUPPORT_AGENT',
                          child: Text('SUPPORT_AGENT'),
                        ),
                      ],
                      onChanged: (v) {
                        if (v != null) setState(() => _roleFilter = v);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Chronological Immutable Audit Log Table
          Card(
            clipBehavior: Clip.antiAlias,
            child: logsAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.all(40),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (err, _) => Padding(
                padding: const EdgeInsets.all(24),
                child: Text('Error loading audit logs: $err'),
              ),
              data: (logs) {
                final q = _query.toLowerCase();
                final filtered = logs.where((log) {
                  final roleMatch = _roleFilter == 'ALL' ||
                      log.actorRole.contains(_roleFilter);
                  final queryMatch = q.isEmpty ||
                      log.actorEmail.toLowerCase().contains(q) ||
                      log.action.toLowerCase().contains(q) ||
                      log.targetId.toLowerCase().contains(q) ||
                      log.metadata.toLowerCase().contains(q);
                  return roleMatch && queryMatch;
                }).toList();

                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    columnSpacing: 20,
                    horizontalMargin: 18,
                    columns: const [
                      DataColumn(label: Text('TIMESTAMP')),
                      DataColumn(label: Text('ACTOR')),
                      DataColumn(label: Text('ROLE')),
                      DataColumn(label: Text('ACTION')),
                      DataColumn(label: Text('TARGET ENTITY / ID')),
                      DataColumn(label: Text('METADATA')),
                    ],
                    rows: filtered.map((log) {
                      return DataRow(
                        cells: [
                          DataCell(
                            Text(
                              log.timestamp,
                              style: const TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 12,
                              ),
                            ),
                          ),
                          DataCell(Text(log.actorEmail)),
                          DataCell(StatusPill.role(log.actorRole)),
                          DataCell(
                            Text(
                              log.action,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: AdminColors.kumkumMaroon,
                                fontSize: 12.5,
                              ),
                            ),
                          ),
                          DataCell(
                            Text('${log.targetEntity} · ${log.targetId}'),
                          ),
                          DataCell(
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 360),
                              child: Text(
                                log.metadata,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: AdminColors.warmSlate,
                                ),
                                overflow: TextOverflow.ellipsis,
                                maxLines: 2,
                              ),
                            ),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ConfigTile extends StatelessWidget {
  const _ConfigTile({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 270,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: AdminColors.warmIvoryBlush,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AdminColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: const TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.7,
              color: AdminColors.warmSlate,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 13.5,
              color: AdminColors.charcoalInk,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
