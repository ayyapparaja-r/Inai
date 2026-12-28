import 'package:material_ui/material_ui.dart';

import '../theme/admin_theme.dart';

/// Enforces BRD Section 4 Web-Only Desktop Browser constraint (minimum width 900px).
class DesktopWidthGuard extends StatelessWidget {
  const DesktopWidthGuard({
    super.key,
    required this.child,
    this.minWidth = 900.0,
  });

  final Widget child;
  final double minWidth;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < minWidth) {
          return Scaffold(
            backgroundColor: AdminColors.warmIvoryBlush,
            body: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Container(
                    padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      color: AdminColors.pureWarmWhite,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AdminColors.border, width: 1.5),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x148B0E3A),
                          blurRadius: 24,
                          offset: Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 68,
                          height: 68,
                          decoration: BoxDecoration(
                            color: AdminColors.kumkumMaroon,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: AdminColors.bridalGold,
                              width: 2,
                            ),
                          ),
                          child: const Icon(
                            Icons.desktop_windows_rounded,
                            color: AdminColors.bridalGold,
                            size: 34,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          'INAI MATRIMONY ADMIN',
                          style: TextStyle(
                            color: AdminColors.kumkumMaroon,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.8,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Desktop Browser Required',
                          textAlign: TextAlign.center,
                          style: AdminTheme.displayTitle(
                            fontSize: 24,
                            color: AdminColors.charcoalInk,
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Admin Portal requires a desktop browser (minimum width 900px). '
                          'Please maximize your browser window or switch to a desktop workstation to access moderation, user governance, and audit controls.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AdminColors.warmSlate,
                            fontSize: 14,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: AdminColors.softTurmericBg,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: AdminColors.bridalGold.withValues(
                                alpha: 0.5,
                              ),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.aspect_ratio_rounded,
                                size: 16,
                                color: AdminColors.softTurmericText,
                              ),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  'Current viewport: ${constraints.maxWidth.round()}px (Min: ${minWidth.round()}px)',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: AdminColors.softTurmericText,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12.5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        }
        return child;
      },
    );
  }
}
