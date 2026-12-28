import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/admin_models.dart';
import '../../core/providers/admin_providers.dart';
import '../../core/theme/admin_theme.dart';
import '../../core/widgets/status_badges.dart';

class PhotoModerationScreen extends ConsumerStatefulWidget {
  const PhotoModerationScreen({super.key});

  @override
  ConsumerState<PhotoModerationScreen> createState() =>
      _PhotoModerationScreenState();
}

class _PhotoModerationScreenState extends ConsumerState<PhotoModerationScreen> {
  String _statusFilter = 'PENDING';

  Future<void> _approve(PhotoModerationItem item) async {
    await ref.read(adminApiClientProvider).reviewPhoto(
          photoId: item.photoId,
          status: 'APPROVED',
        );
    ref.invalidate(photoModerationListProvider);
    ref.read(dashboardMetricsProvider.notifier).refresh();
    ref.invalidate(auditLogsListProvider);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Photo ${item.photoId} (${item.profileId}) approved.'),
        ),
      );
    }
  }

  Future<void> _reject(PhotoModerationItem item) async {
    final reasonController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Reject Photo — ${item.profileId}'),
        content: SizedBox(
          width: 420,
          child: Form(
            key: formKey,
            child: TextFormField(
              controller: reasonController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Rejection Reason',
                hintText:
                    'e.g., Blurred face, group photo, embedded contact details, or watermark',
              ),
              validator: (v) => (v == null || v.trim().length < 4)
                  ? 'Provide a clear rejection reason for the member'
                  : null,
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
              backgroundColor: AdminColors.dangerRed,
            ),
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.of(context).pop(true);
              }
            },
            child: const Text('Confirm Reject'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(adminApiClientProvider).reviewPhoto(
            photoId: item.photoId,
            status: 'REJECTED',
            reason: reasonController.text.trim(),
          );
      ref.invalidate(photoModerationListProvider);
      ref.read(dashboardMetricsProvider.notifier).refresh();
      ref.invalidate(auditLogsListProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Photo ${item.photoId} rejected and audit-logged.'),
          ),
        );
      }
    }
    reasonController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final photosAsync = ref.watch(photoModerationListProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            title: 'Profile & Photo Moderation Queue',
            subtitle:
                'Side-by-side verification of newly uploaded profile photos against member "About Me" bios before public visibility.',
            trailing: SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'PENDING', label: Text('Pending')),
                ButtonSegment(value: 'APPROVED', label: Text('Approved')),
                ButtonSegment(value: 'REJECTED', label: Text('Rejected')),
                ButtonSegment(value: 'ALL', label: Text('All')),
              ],
              selected: {_statusFilter},
              onSelectionChanged: (set) =>
                  setState(() => _statusFilter = set.first),
            ),
          ),
          const SizedBox(height: 20),
          photosAsync.when(
            loading: () => const Center(
              child: Padding(
                padding: EdgeInsets.all(40),
                child: CircularProgressIndicator(),
              ),
            ),
            error: (err, _) => Text('Failed to load moderation queue: $err'),
            data: (items) {
              final filtered = _statusFilter == 'ALL'
                  ? items
                  : items.where((i) => i.status == _statusFilter).toList();
              if (filtered.isEmpty) {
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(48),
                    child: Column(
                      children: const [
                        Icon(
                          Icons.check_circle_outline_rounded,
                          size: 44,
                          color: AdminColors.auspiciousEmerald,
                        ),
                        SizedBox(height: 12),
                        Text(
                          'Moderation queue is clear for this filter.',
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
                  for (final item in filtered) ...[
                    _ModerationReviewCard(
                      item: item,
                      onApprove: () => _approve(item),
                      onReject: () => _reject(item),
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

class _ModerationReviewCard extends StatelessWidget {
  const _ModerationReviewCard({
    required this.item,
    required this.onApprove,
    required this.onReject,
  });

  final PhotoModerationItem item;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Left: Uploaded Photo Preview
            Container(
              width: 210,
              height: 230,
              decoration: BoxDecoration(
                color: AdminColors.warmIvoryBlush,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AdminColors.border, width: 1.2),
              ),
              clipBehavior: Clip.antiAlias,
              child: item.photoUrl.isNotEmpty
                  ? Image.network(
                      item.photoUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          _PortraitPlaceholder(item: item),
                    )
                  : _PortraitPlaceholder(item: item),
            ),
            const SizedBox(width: 22),

            // Right: Profile Bio, Metadata & Review Actions
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      StatusPill(
                        label: item.profileId,
                        backgroundColor: AdminColors.warmIvoryBlush,
                        foregroundColor: AdminColors.kumkumMaroon,
                        borderColor: AdminColors.border,
                      ),
                      const SizedBox(width: 10),
                      StatusPill(
                        label: item.status,
                        backgroundColor: item.status == 'APPROVED'
                            ? AdminColors.emeraldSoft
                            : (item.status == 'REJECTED'
                                ? AdminColors.dangerSoft
                                : AdminColors.softTurmericBg),
                        foregroundColor: item.status == 'APPROVED'
                            ? AdminColors.auspiciousEmerald
                            : (item.status == 'REJECTED'
                                ? AdminColors.dangerRed
                                : AdminColors.softTurmericText),
                      ),
                      const Spacer(),
                      Text(
                        'Uploaded ${item.uploadedAt} · ID: ${item.photoId}',
                        style: const TextStyle(
                          color: AdminColors.warmSlate,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '${item.fullName}, ${item.age}',
                    style: AdminTheme.displayTitle(fontSize: 20),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${item.religion} · ${item.city}',
                    style: const TextStyle(
                      color: AdminColors.warmSlate,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'ABOUT ME BIO',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.0,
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
                      item.aboutMe,
                      style: const TextStyle(
                        fontSize: 13.5,
                        height: 1.5,
                        color: AdminColors.charcoalInk,
                      ),
                    ),
                  ),
                  if (item.rejectionReason != null &&
                      item.rejectionReason!.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text(
                      'Rejection Reason: ${item.rejectionReason}',
                      style: const TextStyle(
                        color: AdminColors.dangerRed,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Icon(
                        Icons.checklist_rtl_rounded,
                        size: 16,
                        color: AdminColors.warmSlate,
                      ),
                      const SizedBox(width: 6),
                      const Expanded(
                        child: Text(
                          'Verify clear solo portrait, no embedded phone/UPI numbers, and family-appropriate bio.',
                          style: TextStyle(
                            color: AdminColors.warmSlate,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      if (item.status == 'PENDING') ...[
                        OutlinedButton.icon(
                          onPressed: onReject,
                          icon: const Icon(
                            Icons.close_rounded,
                            size: 17,
                            color: AdminColors.dangerRed,
                          ),
                          label: const Text(
                            'Reject',
                            style: TextStyle(color: AdminColors.dangerRed),
                          ),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: AdminColors.dangerRed),
                          ),
                        ),
                        const SizedBox(width: 10),
                        ElevatedButton.icon(
                          onPressed: onApprove,
                          icon: const Icon(Icons.check_rounded, size: 17),
                          label: const Text('Approve Photo'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AdminColors.auspiciousEmerald,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PortraitPlaceholder extends StatelessWidget {
  const _PortraitPlaceholder({required this.item});

  final PhotoModerationItem item;

  @override
  Widget build(BuildContext context) {
    final initials = item.fullName
        .split(' ')
        .where((s) => s.isNotEmpty)
        .take(2)
        .map((s) => s[0].toUpperCase())
        .join();
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFF6E7EC), Color(0xFFECD5DD)],
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 36,
            backgroundColor: AdminColors.kumkumMaroon,
            child: Text(
              initials,
              style: const TextStyle(
                color: AdminColors.bridalGoldSoft,
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Portrait Preview',
            style: TextStyle(
              color: AdminColors.kumkumMaroon,
              fontWeight: FontWeight.w700,
              fontSize: 12.5,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            item.photoId,
            style: const TextStyle(
              color: AdminColors.warmSlate,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}
