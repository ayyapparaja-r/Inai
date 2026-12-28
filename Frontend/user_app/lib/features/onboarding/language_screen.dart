import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:inai_matrimony_user/l10n/app_localizations.dart';

import '../../core/models/models.dart';
import '../../core/providers/app_providers.dart';
import '../../core/theme/inai_theme.dart';
import '../../core/widgets/inai_emblem.dart';

/// Screen 02: Choose Language — 6 launch languages with live preview switching.
class LanguageScreen extends ConsumerWidget {
  const LanguageScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final activeLocale = ref.watch(localeProvider).languageCode;
    final auth = ref.watch(authProvider);

    return Scaffold(
      backgroundColor: InaiColors.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 880),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const InaiEmblem(
                        size: 40,
                        ringColor: InaiColors.accentGold,
                        secondaryColor: InaiColors.primary,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          l10n.appTitle,
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                color: InaiColors.primary,
                              ),
                        ),
                      ),
                      if (auth.isAuthenticated)
                        TextButton.icon(
                          onPressed: () => context.go('/home'),
                          icon: const Icon(Icons.close_rounded),
                          label: const Text('Done'),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.chooseLanguage,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          color: InaiColors.textPrimary,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.chooseLanguageSubtitle,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: InaiColors.textSecondary,
                        ),
                  ),
                  const SizedBox(height: 14),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final cols = constraints.maxWidth >= 680 ? 3 : 2;
                        return GridView.builder(
                          itemCount: LanguageOption.all.length,
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: cols,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            childAspectRatio: cols == 3 ? 1.45 : 1.38,
                          ),
                          itemBuilder: (context, index) {
                            final lang = LanguageOption.all[index];
                            final selected = lang.code == activeLocale;
                            return _LanguageCard(
                              option: lang,
                              selected: selected,
                              onTap: () {
                                ref.read(localeProvider.notifier).setLocale(lang.code);
                              },
                            );
                          },
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 52,
                    child: FilledButton.icon(
                      onPressed: () =>
                          context.go(auth.isAuthenticated ? '/home' : '/welcome'),
                      icon: const Icon(Icons.arrow_forward_rounded),
                      label: Text(l10n.continueAction),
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
}

class _LanguageCard extends StatelessWidget {
  const _LanguageCard({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final LanguageOption option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final subtitle = option.englishName;

    return Material(
      color: selected ? InaiColors.primaryLight : InaiColors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        key: Key('lang_card_${option.code}'),
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? InaiColors.primary : InaiColors.border,
              width: selected ? 2.0 : 1.0,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: selected ? InaiColors.primary : InaiColors.background,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      option.code.toUpperCase(),
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: selected ? Colors.white : InaiColors.textSecondary,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ),
                  Icon(
                    selected
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked_rounded,
                    color: selected ? InaiColors.primary : InaiColors.border,
                    size: 22,
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    option.nativeName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: selected ? InaiColors.primaryDark : InaiColors.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: InaiColors.textSecondary,
                        ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
