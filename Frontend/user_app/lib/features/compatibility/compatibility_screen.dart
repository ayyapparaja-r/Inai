import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:inai_matrimony_user/l10n/app_localizations.dart';

import '../../core/data/demo_data.dart';
import '../../core/models/models.dart';
import '../../core/providers/app_providers.dart';
import '../../core/theme/inai_theme.dart';
import '../../core/widgets/common_widgets.dart';

/// Screens 21–22: Horoscope Match (10 Poruthams & 36-pt Ashtakoota Guna Milan)
/// for Hindu profiles; Cultural & Lifestyle Compatibility for non-Hindu profiles.
class CompatibilityScreen extends ConsumerStatefulWidget {
  const CompatibilityScreen({super.key, required this.profileCode});

  final String profileCode;

  @override
  ConsumerState<CompatibilityScreen> createState() => _CompatibilityScreenState();
}

class _CompatibilityScreenState extends ConsumerState<CompatibilityScreen> {
  bool _useAshtakoota = false;
  List<CompatibilityFactor>? _apiPoruthams;
  List<CompatibilityFactor>? _apiAshtakoota;
  List<CompatibilityFactor>? _apiLifestyle;

  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref.read(matchesProvider.notifier).loadProfileDetail(widget.profileCode),
    );
    _loadLiveCompatibility();
  }

  Future<void> _loadLiveCompatibility() async {
    try {
      final res = await ref
          .read(apiClientProvider)
          .checkCompatibility({'targetProfileCode': widget.profileCode});
      List<CompatibilityFactor> parseList(dynamic raw) {
        if (raw is! List) return <CompatibilityFactor>[];
        return raw.whereType<Map>().map<CompatibilityFactor>((item) {
          final m = Map<String, dynamic>.from(item);
          final matched = m['matched'] == true;
          return CompatibilityFactor(
            name: m['name']?.toString() ?? '',
            subtitle: m['remark']?.toString() ?? '',
            score: (m['score'] as num?)?.toDouble() ?? 0,
            maxScore: (m['maxScore'] as num?)?.toDouble() ?? 1,
            status: matched ? 'Matched' : 'Moderate',
          );
        }).toList();
      }
      final p = parseList(res['poruthams']);
      final a = parseList(res['ashtakoota']);
      final l = parseList(res['lifestyleFactors']);
      if (!mounted) return;
      setState(() {
        if (p.isNotEmpty) _apiPoruthams = p;
        if (a.isNotEmpty) _apiAshtakoota = a;
        if (l.isNotEmpty) _apiLifestyle = l;
      });
    } catch (_) {
      // Fall back cleanly to local demo factors if offline.
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final matches = ref.watch(matchesProvider);
    final profile = matches.firstWhere(
      (m) => m.profileCode == widget.profileCode,
      orElse: () => matches.first,
    );
    final isHindu = profile.religion.toLowerCase() == 'hindu';

    final List<CompatibilityFactor> factors = !isHindu
        ? (_apiLifestyle ?? DemoData.lifestyleFactors)
        : (_useAshtakoota
            ? (_apiAshtakoota ?? DemoData.ashtakoota)
            : (_apiPoruthams ?? DemoData.tenPoruthams));

    final totalScore = factors.fold<double>(0, (sum, f) => sum + f.score);
    final maxTotal = factors.fold<double>(0, (sum, f) => sum + f.maxScore);
    final ratio = maxTotal == 0 ? 0.0 : totalScore / maxTotal;
    final displayScore = isHindu
        ? '${totalScore.toStringAsFixed(totalScore % 1 == 0 ? 0 : 1)} / ${maxTotal.toStringAsFixed(0)}'
        : '${(ratio * 100).round()}%';

    return Scaffold(
      backgroundColor: InaiColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/profile/${profile.profileCode}'),
        ),
        title: Text(l10n.compatibilityTitle),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (isHindu) ...[
            Center(
              child: SegmentedButton<bool>(
                segments: [
                  ButtonSegment(value: false, label: Text(l10n.tenPoruthams)),
                  ButtonSegment(value: true, label: Text(l10n.ashtakoota)),
                ],
                selected: {_useAshtakoota},
                onSelectionChanged: (s) => setState(() => _useAshtakoota = s.first),
              ),
            ),
            const SizedBox(height: 18),
          ],

          // Circular score ring
          SectionCard(
            child: Column(
              children: [
                Text(
                  isHindu
                      ? (_useAshtakoota ? l10n.ashtakoota : l10n.tenPoruthams)
                      : l10n.lifestyleCompatibility,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 6),
                Text(
                  'With ${profile.fullName} (${profile.profileCode})',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: 156,
                  height: 156,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 144,
                        height: 144,
                        child: CircularProgressIndicator(
                          value: ratio,
                          strokeWidth: 12,
                          backgroundColor: InaiColors.primaryLight,
                          valueColor: const AlwaysStoppedAnimation(InaiColors.trustEmerald),
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            displayScore,
                            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  color: InaiColors.trustEmerald,
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                          Text(
                            ratio >= 0.75 ? 'Highly Auspicious' : 'Good Match',
                            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                  color: InaiColors.textSecondary,
                                ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (isHindu) ...[
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 10,
                    runSpacing: 6,
                    alignment: WrapAlignment.center,
                    children: [
                      Chip(label: Text('${l10n.rasi}: ${profile.rasi}')),
                      Chip(label: Text('${l10n.nakshatra}: ${profile.nakshatra}')),
                      Chip(label: Text('Dosham: ${profile.dosham}')),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),

          SectionCard(
            title: 'Detailed Breakdown',
            child: Column(
              children: factors
                  .map(
                    (f) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            f.score >= f.maxScore * 0.75
                                ? Icons.check_circle_rounded
                                : Icons.timelapse_rounded,
                            color: f.score >= f.maxScore * 0.75
                                ? InaiColors.trustEmerald
                                : InaiColors.amberText,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  f.name,
                                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                ),
                                Text(f.subtitle,
                                    style: Theme.of(context).textTheme.bodySmall),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                '${f.score.toStringAsFixed(f.score % 1 == 0 ? 0 : 1)}/${f.maxScore.toStringAsFixed(0)}',
                                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                      color: InaiColors.primary,
                                    ),
                              ),
                              Text(
                                f.status,
                                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                      color: InaiColors.trustEmerald,
                                    ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }
}
