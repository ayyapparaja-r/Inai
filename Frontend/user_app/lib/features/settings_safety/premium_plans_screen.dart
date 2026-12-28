import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inai_matrimony_user/l10n/app_localizations.dart';

import '../../core/providers/app_providers.dart';
import '../../core/theme/inai_theme.dart';

/// Screen 28: Premium Plans (Gold / Diamond / Platinum).
/// Prominently displays the BR-04 rule: paid plans NEVER override contact privacy.
class PremiumPlansScreen extends ConsumerWidget {
  const PremiumPlansScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final auth = ref.watch(authProvider);
    final isWide = MediaQuery.of(context).size.width > 1024;

    const plans = [
      _PlanData(
        name: 'Gold',
        price: '₹3,999 / 3 mos',
        highlight: false,
        features: [
          'Priority placement in Daily Recommendations',
          'Unlimited Interest Expressions',
          'Detailed 10 Porutham & 36-pt Ashtakoota PDF reports',
          'Direct Contact Share Requests (subject to member approval)',
        ],
      ),
      _PlanData(
        name: 'Diamond',
        price: '₹6,999 / 6 mos',
        highlight: true,
        features: [
          'Everything in Gold',
          'Dedicated regional alliance support desk',
          'Profile Highlighted with Bridal Gold frame',
          'Read receipts inside Inai Matrimony chat',
        ],
      ),
      _PlanData(
        name: 'Platinum',
        price: '₹11,999 / 12 mos',
        highlight: false,
        features: [
          'Everything in Diamond',
          'Personal Relationship Advisor (Family Coordination)',
          'Verified Family Background Check assistance',
          'Horoscope consultation credits',
        ],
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
        title: Text(l10n.navPremium),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Prominent privacy rule banner
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: InaiColors.amberBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: InaiColors.accentGold.withValues(alpha: 0.7)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.shield_rounded, color: InaiColors.amberText, size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l10n.premiumPrivacyRule,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: InaiColors.amberText,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          LayoutBuilder(
            builder: (ctx, constraints) {
              final cols = constraints.maxWidth >= 860 ? 3 : 1;
              if (cols == 1) {
                return Column(
                  children: plans
                      .map((p) => Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: _PlanCard(
                              plan: p,
                              isCurrent: auth.subscriptionTier == p.name,
                              onSelect: () {
                                ref.read(authProvider.notifier).upgradeTier(p.name);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                      content: Text('Demo upgraded to ${p.name} plan.')),
                                );
                              },
                            ),
                          ))
                      .toList(),
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: plans
                    .map(
                      (p) => Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 7),
                          child: _PlanCard(
                            plan: p,
                            isCurrent: auth.subscriptionTier == p.name,
                            onSelect: () {
                              ref.read(authProvider.notifier).upgradeTier(p.name);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                    content: Text('Demo upgraded to ${p.name} plan.')),
                              );
                            },
                          ),
                        ),
                      ),
                    )
                    .toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _PlanData {
  const _PlanData({
    required this.name,
    required this.price,
    required this.highlight,
    required this.features,
  });

  final String name;
  final String price;
  final bool highlight;
  final List<String> features;
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.plan,
    required this.isCurrent,
    required this.onSelect,
  });

  final _PlanData plan;
  final bool isCurrent;
  final VoidCallback onSelect;

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: plan.highlight ? InaiColors.accentGold : InaiColors.border,
          width: plan.highlight ? 2.2 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  plan.name,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: InaiColors.primary,
                      ),
                ),
                if (plan.highlight)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(
                      color: InaiColors.accentGoldSoft,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Popular',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: InaiColors.amberText,
                          ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(plan.price, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 14),
            ...plan.features.map(
              (f) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.check_circle_rounded,
                        color: InaiColors.trustEmerald, size: 18),
                    const SizedBox(width: 8),
                    Expanded(child: Text(f, style: Theme.of(context).textTheme.bodySmall)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            FilledButton(
              onPressed: isCurrent ? null : onSelect,
              child: Text(isCurrent ? 'Current Plan' : 'Choose ${plan.name}'),
            ),
          ],
        ),
      ),
    );
  }
}
