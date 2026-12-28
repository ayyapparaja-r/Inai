import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:inai_matrimony_user/l10n/app_localizations.dart';

import '../../core/providers/app_providers.dart';
import '../../core/theme/inai_theme.dart';
import '../../core/widgets/inai_emblem.dart';

/// Screen 03: Welcome Screen — Warm ivory layout, maroon emblem, Register & Login CTAs.
class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: InaiColors.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: () => context.go('/language'),
                      icon: const Icon(Icons.language_rounded, size: 18),
                      label: Text(
                        ref.watch(localeProvider).languageCode.toUpperCase(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Center(
                    child: InaiEmblem(
                      size: 76,
                      ringColor: InaiColors.accentGold,
                      secondaryColor: Colors.white,
                      backgroundColor: InaiColors.primary,
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    l10n.appTitle,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: InaiColors.primary,
                          letterSpacing: 1.0,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.welcomeTitle,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                          color: InaiColors.textPrimary,
                        ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.welcomeSubtitle,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: InaiColors.textSecondary,
                        ),
                  ),
                  const SizedBox(height: 28),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: InaiColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: InaiColors.border),
                    ),
                    child: const Column(
                      children: [
                        _PillarRow(
                          icon: Icons.verified_rounded,
                          color: InaiColors.trustEmerald,
                          title: 'Dual-Verified Members',
                          subtitle: 'Mobile + Email OTP verified before accessing matches.',
                        ),
                        SizedBox(height: 12),
                        _PillarRow(
                          icon: Icons.lock_rounded,
                          color: InaiColors.primary,
                          title: 'Consent-Based Contact Privacy',
                          subtitle: 'Phone & email remain masked until you approve sharing.',
                        ),
                        SizedBox(height: 12),
                        _PillarRow(
                          icon: Icons.auto_awesome_rounded,
                          color: InaiColors.amberText,
                          title: 'Traditional & Inclusive',
                          subtitle: 'Supports Porutham, Ashtakoota & all Indian religions.',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  SizedBox(
                    height: 52,
                    child: FilledButton(
                      onPressed: () => context.go('/auth?mode=register'),
                      child: Text(l10n.registerFree),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 52,
                    child: OutlinedButton(
                      onPressed: () => context.go('/auth?mode=login'),
                      child: Text(l10n.login),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextButton.icon(
                    onPressed: () {
                      ref.read(authProvider.notifier).signInDemoVerified();
                      context.go('/home');
                    },
                    icon: const Icon(Icons.explore_outlined, size: 18),
                    label: const Text('Explore Verified Demo'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PillarRow extends StatelessWidget {
  const _PillarRow({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              Text(
                subtitle,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
