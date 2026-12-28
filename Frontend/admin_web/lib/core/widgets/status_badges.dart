import 'package:material_ui/material_ui.dart';

import '../theme/admin_theme.dart';

class StatusPill extends StatelessWidget {
  const StatusPill({
    super.key,
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
    this.icon,
    this.borderColor,
  });

  final String label;
  final Color backgroundColor;
  final Color foregroundColor;
  final IconData? icon;
  final Color? borderColor;

  factory StatusPill.accountStatus(String status) {
    switch (status.toUpperCase()) {
      case 'ACTIVE':
        return const StatusPill(
          label: 'ACTIVE',
          backgroundColor: AdminColors.emeraldSoft,
          foregroundColor: AdminColors.auspiciousEmerald,
          icon: Icons.check_circle_rounded,
        );
      case 'SUSPENDED':
        return const StatusPill(
          label: 'SUSPENDED',
          backgroundColor: AdminColors.softTurmericBg,
          foregroundColor: AdminColors.softTurmericText,
          icon: Icons.pause_circle_rounded,
        );
      case 'BANNED':
        return const StatusPill(
          label: 'BANNED',
          backgroundColor: AdminColors.dangerSoft,
          foregroundColor: AdminColors.dangerRed,
          icon: Icons.block_rounded,
        );
      default:
        return StatusPill(
          label: status,
          backgroundColor: AdminColors.warmIvoryBlush,
          foregroundColor: AdminColors.warmSlate,
        );
    }
  }

  factory StatusPill.role(String role) {
    final normalized = role.replaceFirst('ROLE_ADMIN_', '');
    switch (normalized) {
      case 'SUPER_ADMIN':
        return const StatusPill(
          label: 'SUPER_ADMIN',
          backgroundColor: AdminColors.kumkumMaroon,
          foregroundColor: AdminColors.bridalGoldSoft,
          icon: Icons.verified_user_rounded,
        );
      case 'MODERATOR':
        return const StatusPill(
          label: 'MODERATOR',
          backgroundColor: AdminColors.softTurmericBg,
          foregroundColor: AdminColors.softTurmericText,
          icon: Icons.shield_rounded,
        );
      default:
        return StatusPill(
          label: normalized,
          backgroundColor: AdminColors.infoSoft,
          foregroundColor: AdminColors.infoBlue,
          icon: Icons.support_agent_rounded,
        );
    }
  }

  factory StatusPill.reportCategory(String category) {
    switch (category.toUpperCase()) {
      case 'FINANCIAL_SCAM':
        return const StatusPill(
          label: 'FINANCIAL SCAM',
          backgroundColor: AdminColors.dangerSoft,
          foregroundColor: AdminColors.dangerRed,
          icon: Icons.gpp_bad_rounded,
        );
      case 'HARASSMENT':
        return const StatusPill(
          label: 'HARASSMENT',
          backgroundColor: AdminColors.dangerSoft,
          foregroundColor: AdminColors.dangerRed,
          icon: Icons.report_problem_rounded,
        );
      case 'FAKE_PROFILE':
        return const StatusPill(
          label: 'FAKE PROFILE',
          backgroundColor: AdminColors.softTurmericBg,
          foregroundColor: AdminColors.softTurmericText,
          icon: Icons.person_off_rounded,
        );
      default:
        return StatusPill(
          label: category.replaceAll('_', ' '),
          backgroundColor: AdminColors.infoSoft,
          foregroundColor: AdminColors.infoBlue,
          icon: Icons.chat_bubble_outline_rounded,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(999),
        border: borderColor != null ? Border.all(color: borderColor!) : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: foregroundColor),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: TextStyle(
              color: foregroundColor,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.trailing,
  });

  final String title;
  final String subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AdminTheme.displayTitle(fontSize: 22)),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(
                  color: AdminColors.warmSlate,
                  fontSize: 13.5,
                ),
              ),
            ],
          ),
        ),
        if (trailing != null) ...[
          const SizedBox(width: 16),
          trailing!,
        ],
      ],
    );
  }
}
