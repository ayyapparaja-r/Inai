import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/admin_models.dart';
import '../../core/providers/admin_providers.dart';
import '../../core/theme/admin_theme.dart';
import '../../core/widgets/status_badges.dart';

class UserDirectoryScreen extends ConsumerStatefulWidget {
  const UserDirectoryScreen({super.key});

  @override
  ConsumerState<UserDirectoryScreen> createState() =>
      _UserDirectoryScreenState();
}

class _UserDirectoryScreenState extends ConsumerState<UserDirectoryScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openStatusActionDialog(
    AdminUserItem user,
    String targetStatus,
  ) async {
    final reasonController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          targetStatus == 'ACTIVE'
              ? 'Activate Account — ${user.profileId}'
              : '${targetStatus == 'BANNED' ? 'Permanently Ban' : 'Suspend'} Account — ${user.profileId}',
        ),
        content: SizedBox(
          width: 440,
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Member: ${user.fullName} (${user.email})',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13.5,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'A mandatory compliance reason is required and will be written to the immutable Admin Audit Log.',
                  style: TextStyle(
                    color: AdminColors.warmSlate,
                    fontSize: 12.5,
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: reasonController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Audit Reason (Mandatory)',
                    hintText:
                        'e.g., Confirmed fake employment credentials / Verified identity appeal approved',
                  ),
                  validator: (val) => (val == null || val.trim().length < 5)
                      ? 'Please enter a descriptive reason (min 5 characters).'
                      : null,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: targetStatus == 'BANNED'
                  ? AdminColors.dangerRed
                  : (targetStatus == 'ACTIVE'
                      ? AdminColors.auspiciousEmerald
                      : AdminColors.kumkumMaroon),
            ),
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.of(context).pop(true);
              }
            },
            child: Text('Confirm $targetStatus'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(adminApiClientProvider).updateUserStatus(
            userId: user.userId,
            status: targetStatus,
            reason: reasonController.text.trim(),
          );
      ref.invalidate(usersListProvider);
      ref.invalidate(auditLogsListProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${user.profileId} updated to $targetStatus and recorded in Audit Logs.',
            ),
          ),
        );
      }
    }
    reasonController.dispose();
  }

  void _openInspectModal(AdminUserItem user) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Expanded(
              child: Text(
                '${user.fullName} · ${user.profileId}',
                style: AdminTheme.displayTitle(fontSize: 20),
              ),
            ),
            StatusPill.accountStatus(user.accountStatus),
          ],
        ),
        content: SizedBox(
          width: 560,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  StatusPill(
                    label: user.mobileVerified
                        ? 'Mobile Verified'
                        : 'Mobile Unverified',
                    backgroundColor: user.mobileVerified
                        ? AdminColors.emeraldSoft
                        : AdminColors.softTurmericBg,
                    foregroundColor: user.mobileVerified
                        ? AdminColors.auspiciousEmerald
                        : AdminColors.softTurmericText,
                    icon: Icons.phone_android_rounded,
                  ),
                  StatusPill(
                    label: user.emailVerified
                        ? 'Email Verified'
                        : 'Email Unverified',
                    backgroundColor: user.emailVerified
                        ? AdminColors.emeraldSoft
                        : AdminColors.softTurmericBg,
                    foregroundColor: user.emailVerified
                        ? AdminColors.auspiciousEmerald
                        : AdminColors.softTurmericText,
                    icon: Icons.mark_email_read_rounded,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _DetailRow('Email', user.email),
              _DetailRow('Mobile', user.mobile),
              _DetailRow('Demographics', '${user.gender}, ${user.age} yrs · ${user.city}'),
              _DetailRow(
                'Heritage',
                '${user.religion} · ${user.community} · ${user.motherTongue}',
              ),
              _DetailRow('Education', user.education),
              _DetailRow('Occupation', user.occupation),
              _DetailRow('Joined / Last Active', '${user.createdAt} · ${user.lastActiveAt}'),
              const SizedBox(height: 12),
              const Text(
                'About Me',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 12.5,
                  color: AdminColors.warmSlate,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AdminColors.warmIvoryBlush,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AdminColors.border),
                ),
                child: Text(
                  user.aboutMe.isEmpty ? 'No bio provided.' : user.aboutMe,
                  style: const TextStyle(fontSize: 13.5, height: 1.45),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filter = ref.watch(userFilterProvider);
    final usersAsync = ref.watch(usersListProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionHeader(
            title: 'User & Profile Directory',
            subtitle:
                'Search registered members by Profile ID, name, religion, dual-verification badges, and account governance status.',
          ),
          const SizedBox(height: 18),

          // Filter Toolbar Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    flex: 4,
                    child: TextField(
                      controller: _searchController,
                      decoration: const InputDecoration(
                        hintText: 'Search by Profile ID, Name, Email, or City...',
                        prefixIcon: Icon(Icons.search_rounded, size: 19),
                      ),
                      onChanged: (val) => ref
                          .read(userFilterProvider.notifier)
                          .state = filter.copyWith(search: val),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    flex: 2,
                    child: DropdownButtonFormField<String>(
                      initialValue: filter.religion,
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: 'Religion'),
                      items: const [
                        DropdownMenuItem(value: 'ALL', child: Text('All Religions')),
                        DropdownMenuItem(value: 'Hindu', child: Text('Hindu')),
                        DropdownMenuItem(value: 'Christian', child: Text('Christian')),
                        DropdownMenuItem(value: 'Muslim', child: Text('Muslim')),
                        DropdownMenuItem(value: 'Jain', child: Text('Jain')),
                        DropdownMenuItem(value: 'Sikh', child: Text('Sikh')),
                      ],
                      onChanged: (val) {
                        if (val != null) {
                          ref.read(userFilterProvider.notifier).state =
                              filter.copyWith(religion: val);
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    flex: 2,
                    child: DropdownButtonFormField<String>(
                      initialValue: filter.status,
                      isExpanded: true,
                      decoration:
                          const InputDecoration(labelText: 'Account Status'),
                      items: const [
                        DropdownMenuItem(value: 'ALL', child: Text('All Statuses')),
                        DropdownMenuItem(value: 'ACTIVE', child: Text('ACTIVE')),
                        DropdownMenuItem(
                          value: 'SUSPENDED',
                          child: Text('SUSPENDED'),
                        ),
                        DropdownMenuItem(value: 'BANNED', child: Text('BANNED')),
                      ],
                      onChanged: (val) {
                        if (val != null) {
                          ref.read(userFilterProvider.notifier).state =
                              filter.copyWith(status: val);
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  OutlinedButton.icon(
                    onPressed: () {
                      _searchController.clear();
                      ref.read(userFilterProvider.notifier).state =
                          const UserDirectoryFilter();
                    },
                    icon: const Icon(Icons.clear_all_rounded, size: 18),
                    label: const Text('Reset'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),

          // Data Table Card
          Card(
            clipBehavior: Clip.antiAlias,
            child: usersAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.all(40),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (err, _) => Padding(
                padding: const EdgeInsets.all(24),
                child: Text('Error loading users: $err'),
              ),
              data: (users) {
                if (users.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(40),
                    child: Center(
                      child: Text('No member profiles match the current filters.'),
                    ),
                  );
                }

                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    columnSpacing: 22,
                    horizontalMargin: 18,
                    dataRowMinHeight: 58,
                    dataRowMaxHeight: 68,
                    columns: const [
                      DataColumn(label: Text('PROFILE ID')),
                      DataColumn(label: Text('MEMBER NAME')),
                      DataColumn(label: Text('RELIGION / TONGUE')),
                      DataColumn(label: Text('VERIFICATION')),
                      DataColumn(label: Text('ACCOUNT STATUS')),
                      DataColumn(label: Text('ACTIONS')),
                    ],
                    rows: users.map((u) {
                      return DataRow(
                        cells: [
                          DataCell(
                            Text(
                              u.profileId,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: AdminColors.kumkumMaroon,
                              ),
                            ),
                          ),
                          DataCell(
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${u.fullName} (${u.age})',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  '${u.city} · ${u.email}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AdminColors.warmSlate,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          DataCell(
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(u.religion),
                                Text(
                                  '${u.community} · ${u.motherTongue}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AdminColors.warmSlate,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          DataCell(
                            Wrap(
                              spacing: 6,
                              children: [
                                StatusPill(
                                  label: u.mobileVerified ? 'Mobile ✓' : 'Mobile ✕',
                                  backgroundColor: u.mobileVerified
                                      ? AdminColors.emeraldSoft
                                      : AdminColors.softTurmericBg,
                                  foregroundColor: u.mobileVerified
                                      ? AdminColors.auspiciousEmerald
                                      : AdminColors.softTurmericText,
                                ),
                                StatusPill(
                                  label: u.emailVerified ? 'Email ✓' : 'Email ✕',
                                  backgroundColor: u.emailVerified
                                      ? AdminColors.emeraldSoft
                                      : AdminColors.softTurmericBg,
                                  foregroundColor: u.emailVerified
                                      ? AdminColors.auspiciousEmerald
                                      : AdminColors.softTurmericText,
                                ),
                              ],
                            ),
                          ),
                          DataCell(StatusPill.accountStatus(u.accountStatus)),
                          DataCell(
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                OutlinedButton(
                                  onPressed: () => _openInspectModal(u),
                                  style: OutlinedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 6,
                                    ),
                                  ),
                                  child: const Text('Inspect'),
                                ),
                                const SizedBox(width: 8),
                                if (u.accountStatus != 'ACTIVE')
                                  ElevatedButton(
                                    onPressed: () =>
                                        _openStatusActionDialog(u, 'ACTIVE'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor:
                                          AdminColors.auspiciousEmerald,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 6,
                                      ),
                                    ),
                                    child: const Text('Activate'),
                                  )
                                else ...[
                                  OutlinedButton(
                                    onPressed: () =>
                                        _openStatusActionDialog(u, 'SUSPENDED'),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor:
                                          AdminColors.softTurmericText,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 6,
                                      ),
                                    ),
                                    child: const Text('Suspend'),
                                  ),
                                  const SizedBox(width: 6),
                                  ElevatedButton(
                                    onPressed: () =>
                                        _openStatusActionDialog(u, 'BANNED'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AdminColors.dangerRed,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 6,
                                      ),
                                    ),
                                    child: const Text('Ban'),
                                  ),
                                ],
                              ],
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

class _DetailRow extends StatelessWidget {
  const _DetailRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 145,
            child: Text(
              label,
              style: const TextStyle(
                color: AdminColors.warmSlate,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: AdminColors.charcoalInk,
                fontSize: 13.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
