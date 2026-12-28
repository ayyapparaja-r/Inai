import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:inai_matrimony_user/l10n/app_localizations.dart';

import '../../core/data/master_data.dart';
import '../../core/models/models.dart';
import '../../core/providers/app_providers.dart';
import '../../core/theme/inai_theme.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/profile_card.dart';
import '../../core/widgets/searchable_option_picker.dart';

/// Screens 16–17: Direct Profile ID Search + Advanced Filter Panel + Results Grid.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _idCtrl = TextEditingController();
  bool _showFilters = true;

  @override
  void dispose() {
    _idCtrl.dispose();
    super.dispose();
  }

  List<MatchProfile> _applyFilters(List<MatchProfile> all, SearchFilters f) {
    final q = f.queryId.trim().toLowerCase();
    return all.where((m) {
      if (q.isNotEmpty &&
          !m.profileCode.toLowerCase().contains(q) &&
          !m.fullName.toLowerCase().contains(q)) {
        return false;
      }
      if (m.age < f.ageMin || m.age > f.ageMax) return false;
      if (m.heightCm < f.heightMinCm || m.heightCm > f.heightMaxCm) return false;
      if (f.religion != 'Any' && m.religion != f.religion) return false;
      if (f.community != 'Any' && m.community != f.community) return false;
      if (f.motherTongue != 'Any' && m.motherTongue != f.motherTongue) return false;
      if (f.city != 'Any' && m.city != f.city) return false;
      if (f.maritalStatus != 'Any' && m.maritalStatus != f.maritalStatus) return false;
      if (f.verifiedOnly && !m.isVerified) return false;
      if (f.photoOnly && !m.hasPhoto) return false;
      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final filters = ref.watch(searchFiltersProvider);
    final all = ref.watch(matchesProvider);
    final results = _applyFilters(all, filters);
    final isWide = MediaQuery.of(context).size.width > 1024;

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
        title: Text(l10n.navSearch),
        actions: [
          TextButton.icon(
            onPressed: () => setState(() => _showFilters = !_showFilters),
            icon: Icon(_showFilters ? Icons.expand_less : Icons.tune_rounded),
            label: Text(l10n.advancedFilters),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Direct Profile ID search bar
          TextField(
            controller: _idCtrl,
            onChanged: (v) => ref
                .read(searchFiltersProvider.notifier)
                .update((s) => s.copyWith(queryId: v)),
            decoration: InputDecoration(
              hintText: l10n.searchByProfileId,
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _idCtrl.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear_rounded),
                      onPressed: () {
                        _idCtrl.clear();
                        ref
                            .read(searchFiltersProvider.notifier)
                            .update((s) => s.copyWith(queryId: ''));
                      },
                    )
                  : null,
            ),
          ),
          const SizedBox(height: 14),

          if (_showFilters) ...[
            SectionCard(
              title: l10n.advancedFilters,
              trailing: TextButton(
                onPressed: () {
                  _idCtrl.clear();
                  ref.read(searchFiltersProvider.notifier).state = const SearchFilters();
                },
                child: Text(l10n.resetFilters),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Age: ${filters.ageMin} – ${filters.ageMax} yrs',
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                  RangeSlider(
                    min: 18,
                    max: 50,
                    divisions: 32,
                    values: RangeValues(filters.ageMin.toDouble(), filters.ageMax.toDouble()),
                    onChanged: (r) => ref.read(searchFiltersProvider.notifier).update(
                          (s) => s.copyWith(ageMin: r.start.round(), ageMax: r.end.round()),
                        ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      SizedBox(
                        width: 220,
                        child: SearchablePickerField(
                          label: l10n.religion,
                          value: filters.religion,
                          options: const ['Any', ...MasterData.religions],
                          onSelected: (v) => ref
                              .read(searchFiltersProvider.notifier)
                              .update((s) => s.copyWith(religion: v)),
                        ),
                      ),
                      SizedBox(
                        width: 220,
                        child: SearchablePickerField(
                          label: l10n.motherTongue,
                          value: filters.motherTongue,
                          options: const ['Any', ...MasterData.motherTongues],
                          onSelected: (v) => ref
                              .read(searchFiltersProvider.notifier)
                              .update((s) => s.copyWith(motherTongue: v)),
                        ),
                      ),
                      SizedBox(
                        width: 220,
                        child: SearchablePickerField(
                          label: l10n.workLocation,
                          value: filters.city,
                          options: const ['Any', ...MasterData.cities],
                          onSelected: (v) => ref
                              .read(searchFiltersProvider.notifier)
                              .update((s) => s.copyWith(city: v)),
                        ),
                      ),
                      SizedBox(
                        width: 220,
                        child: SearchablePickerField(
                          label: l10n.maritalStatus,
                          value: filters.maritalStatus,
                          options: const ['Any', ...MasterData.maritalStatuses],
                          onSelected: (v) => ref
                              .read(searchFiltersProvider.notifier)
                              .update((s) => s.copyWith(maritalStatus: v)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    children: [
                      FilterChip(
                        label: Text(l10n.verifiedOnly),
                        selected: filters.verifiedOnly,
                        onSelected: (v) => ref
                            .read(searchFiltersProvider.notifier)
                            .update((s) => s.copyWith(verifiedOnly: v)),
                      ),
                      FilterChip(
                        label: Text(l10n.photoOnly),
                        selected: filters.photoOnly,
                        onSelected: (v) => ref
                            .read(searchFiltersProvider.notifier)
                            .update((s) => s.copyWith(photoOnly: v)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
          ],

          Text(
            '${results.length} matching alliances',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          if (results.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Center(
                  child: Text('No alliances match the current filters. Try broadening criteria.'),
                ),
              ),
            )
          else
            LayoutBuilder(
              builder: (ctx, constraints) {
                final cols = constraints.maxWidth >= 820 ? 2 : 1;
                if (cols == 1) {
                  return Column(
                    children: results
                        .map(
                          (m) => Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: AllianceProfileCard(
                              profile: m,
                              onTap: () => context.go('/profile/${m.profileCode}'),
                              onSendInterest: () => ref
                                  .read(matchesProvider.notifier)
                                  .sendInterest(m.profileCode),
                              onToggleShortlist: () => ref
                                  .read(matchesProvider.notifier)
                                  .toggleShortlist(m.profileCode),
                              onChat: () {
                                ref
                                    .read(conversationsProvider.notifier)
                                    .openOrCreateForProfile(m);
                                context.go('/chats');
                              },
                            ),
                          ),
                        )
                        .toList(),
                  );
                }
                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: results.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    mainAxisExtent: 268,
                  ),
                  itemBuilder: (ctx, i) {
                    final m = results[i];
                    return AllianceProfileCard(
                      profile: m,
                      onTap: () => context.go('/profile/${m.profileCode}'),
                      onSendInterest: () =>
                          ref.read(matchesProvider.notifier).sendInterest(m.profileCode),
                      onToggleShortlist: () =>
                          ref.read(matchesProvider.notifier).toggleShortlist(m.profileCode),
                      onChat: () {
                        ref.read(conversationsProvider.notifier).openOrCreateForProfile(m);
                        context.go('/chats');
                      },
                    );
                  },
                );
              },
            ),
        ],
      ),
    );
  }
}
