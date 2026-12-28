import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/admin_models.dart';
import '../../core/providers/admin_providers.dart';
import '../../core/theme/admin_theme.dart';
import '../../core/widgets/status_badges.dart';

class MasterDataScreen extends ConsumerStatefulWidget {
  const MasterDataScreen({super.key});

  static const List<String> categories = [
    'ALL',
    'RELIGION',
    'COMMUNITY',
    'MOTHER_TONGUE',
    'CITY',
    'EDUCATION',
    'SUPPORTED_LANGUAGE',
  ];

  static const Map<String, String> knownLocaleHints = {
    'en': 'English',
    'ta': 'Tamil',
    'te': 'Telugu',
    'ml': 'Malayalam',
    'kn': 'Kannada',
    'hi': 'Hindi',
    'mr': 'Marathi',
    'gu': 'Gujarati',
    'bn': 'Bengali',
    'pa': 'Punjabi',
    'or': 'Odia',
    'ur': 'Urdu',
  };

  @override
  ConsumerState<MasterDataScreen> createState() => _MasterDataScreenState();
}

class _MasterDataScreenState extends ConsumerState<MasterDataScreen> {
  Future<String?> _promptNewLocaleCode(List<String> existing) async {
    final controller = TextEditingController();
    final formKey = GlobalKey<FormState>();

    final code = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Dynamic ISO-639-1 Locale'),
        content: SizedBox(
          width: 400,
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Register a new 2-letter ISO-639-1 language code (e.g. mr, gu, bn, pa) dynamically without backend schema migrations.',
                  style: TextStyle(
                    color: AdminColors.warmSlate,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: controller,
                  decoration: const InputDecoration(
                    labelText: 'ISO-639-1 Language Code',
                    hintText: 'e.g., mr (Marathi), gu (Gujarati), bn (Bengali)',
                  ),
                  validator: (val) {
                    final trimmed = (val ?? '').trim().toLowerCase();
                    if (!RegExp(r'^[a-z]{2}$').hasMatch(trimmed)) {
                      return 'Enter a valid 2-letter lowercase ISO-639-1 code.';
                    }
                    if (existing.contains(trimmed)) {
                      return 'Locale "$trimmed" is already configured.';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.of(context).pop(controller.text.trim().toLowerCase());
              }
            },
            child: const Text('Add Locale'),
          ),
        ],
      ),
    );
    controller.dispose();
    return code;
  }

  Future<void> _addGlobalLocale() async {
    final currentLocales = ref.read(availableLocalesProvider);
    final newCode = await _promptNewLocaleCode(currentLocales);
    if (newCode == null) return;

    ref.read(availableLocalesProvider.notifier).state = [
      ...currentLocales,
      newCode,
    ];
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Locale "$newCode" added dynamically. Now available in all Master Data translation forms.',
          ),
        ),
      );
    }
  }

  Future<void> _openEditorDialog({MasterDataEntry? existing}) async {
    final formKey = GlobalKey<FormState>();
    String selectedCategory = existing?.category ??
        (ref.read(masterDataCategoryProvider) == 'ALL'
            ? 'RELIGION'
            : ref.read(masterDataCategoryProvider));
    final codeController = TextEditingController(text: existing?.code ?? '');
    final sortController = TextEditingController(
      text: (existing?.sortOrder ?? 1).toString(),
    );

    final locales = List<String>.from(ref.read(availableLocalesProvider));
    if (existing != null) {
      for (final k in existing.labels.keys) {
        if (!locales.contains(k)) locales.add(k);
      }
    }

    final labelControllers = <String, TextEditingController>{
      for (final loc in locales)
        loc: TextEditingController(text: existing?.labels[loc] ?? ''),
    };

    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Row(
            children: [
              Expanded(
                child: Text(
                  existing == null
                      ? 'Create Master Data Entry'
                      : 'Edit Master Data — ${existing.code}',
                  style: AdminTheme.displayTitle(fontSize: 20),
                ),
              ),
              OutlinedButton.icon(
                onPressed: () async {
                  final newCode = await _promptNewLocaleCode(locales);
                  if (newCode != null) {
                    setDialogState(() {
                      locales.add(newCode);
                      labelControllers[newCode] = TextEditingController();
                    });
                    final global = ref.read(availableLocalesProvider);
                    if (!global.contains(newCode)) {
                      ref.read(availableLocalesProvider.notifier).state = [
                        ...global,
                        newCode,
                      ];
                    }
                  }
                },
                icon: const Icon(Icons.add_rounded, size: 17),
                label: const Text('Add Locale'),
              ),
            ],
          ),
          content: SizedBox(
            width: 620,
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: DropdownButtonFormField<String>(
                            initialValue: selectedCategory,
                            isExpanded: true,
                            decoration:
                                const InputDecoration(labelText: 'Category'),
                            items: MasterDataScreen.categories
                                .where((c) => c != 'ALL')
                                .map(
                                  (c) => DropdownMenuItem(
                                    value: c,
                                    child: Text(c),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) {
                              if (v != null) {
                                setDialogState(() => selectedCategory = v);
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 3,
                          child: TextFormField(
                            controller: codeController,
                            decoration: const InputDecoration(
                              labelText: 'Canonical Code',
                              hintText: 'e.g., MARATHI or PUNE',
                            ),
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Code is required'
                                : null,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 1,
                          child: TextFormField(
                            controller: sortController,
                            decoration:
                                const InputDecoration(labelText: 'Order'),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'LOCALIZED DISPLAY LABELS (6 LAUNCH LOCALES + DYNAMIC ISO-639-1)',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.9,
                        color: AdminColors.warmSlate,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        for (final loc in locales)
                          SizedBox(
                            width: 296,
                            child: TextFormField(
                              controller: labelControllers[loc],
                              decoration: InputDecoration(
                                labelText:
                                    '${MasterDataScreen.knownLocaleHints[loc] ?? 'Locale'} ($loc)',
                                prefixIcon: Padding(
                                  padding: const EdgeInsets.all(10),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AdminColors.warmIvoryBlush,
                                      borderRadius: BorderRadius.circular(4),
                                      border: Border.all(
                                        color: AdminColors.border,
                                      ),
                                    ),
                                    child: Text(
                                      loc.toUpperCase(),
                                      style: const TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w800,
                                        color: AdminColors.kumkumMaroon,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              validator: (v) => loc == 'en' &&
                                      (v == null || v.trim().isEmpty)
                                  ? 'English (en) fallback is required'
                                  : null,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  Navigator.of(context).pop(true);
                }
              },
              child: Text(existing == null ? 'Create Entry' : 'Save Changes'),
            ),
          ],
        ),
      ),
    );

    if (saved == true) {
      final labelsMap = <String, String>{};
      for (final entry in labelControllers.entries) {
        final text = entry.value.text.trim();
        if (text.isNotEmpty) {
          labelsMap[entry.key] = text;
        }
      }
      final payload = MasterDataEntry(
        id: existing?.id ?? '',
        category: selectedCategory,
        code: codeController.text.trim(),
        sortOrder: int.tryParse(sortController.text.trim()) ?? 1,
        labels: labelsMap,
      );

      final api = ref.read(adminApiClientProvider);
      if (existing == null) {
        await api.createMasterData(payload);
      } else {
        await api.updateMasterData(payload);
      }
      ref.invalidate(masterDataListProvider);
      ref.invalidate(auditLogsListProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              existing == null
                  ? 'Created master data ${payload.code}.'
                  : 'Updated master data ${payload.code}.',
            ),
          ),
        );
      }
    }

    codeController.dispose();
    sortController.dispose();
    for (final c in labelControllers.values) {
      c.dispose();
    }
  }

  Future<void> _deleteEntry(MasterDataEntry entry) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete ${entry.code}?'),
        content: Text(
          'This removes ${entry.category} entry "${entry.code}" from active dropdown master data.',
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
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await ref.read(adminApiClientProvider).deleteMasterData(entry.id);
      ref.invalidate(masterDataListProvider);
      ref.invalidate(auditLogsListProvider);
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedCat = ref.watch(masterDataCategoryProvider);
    final locales = ref.watch(availableLocalesProvider);
    final dataAsync = ref.watch(masterDataListProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            title: 'Master Data & Multi-Language Localization',
            subtitle:
                'Manage Religions, Communities, Mother Tongues, Cities, Education, and Supported Languages with schema-less ISO-639-1 translation expansion.',
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                OutlinedButton.icon(
                  onPressed: _addGlobalLocale,
                  icon: const Icon(Icons.language_rounded, size: 17),
                  label: const Text('Add Locale'),
                ),
                const SizedBox(width: 10),
                ElevatedButton.icon(
                  onPressed: () => _openEditorDialog(),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('New Entry'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Active Locales & Category Chips
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final cat in MasterDataScreen.categories)
                        ChoiceChip(
                          label: Text(cat),
                          selected: selectedCat == cat,
                          selectedColor: AdminColors.kumkumMaroon,
                          labelStyle: TextStyle(
                            color: selectedCat == cat
                                ? AdminColors.pureWarmWhite
                                : AdminColors.charcoalInk,
                            fontWeight: FontWeight.w600,
                            fontSize: 12.5,
                          ),
                          onSelected: (_) => ref
                              .read(masterDataCategoryProvider.notifier)
                              .state = cat,
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Text(
                        'Active Locales: ',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 12.5,
                          color: AdminColors.warmSlate,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            for (final loc in locales)
                              StatusPill(
                                label:
                                    '$loc (${MasterDataScreen.knownLocaleHints[loc] ?? 'Custom'})',
                                backgroundColor: AdminColors.warmIvoryBlush,
                                foregroundColor: AdminColors.kumkumMaroon,
                                borderColor: AdminColors.border,
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),

          // Master Data Table
          Card(
            clipBehavior: Clip.antiAlias,
            child: dataAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.all(40),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (err, _) => Padding(
                padding: const EdgeInsets.all(24),
                child: Text('Error loading master data: $err'),
              ),
              data: (entries) {
                final filtered = selectedCat == 'ALL'
                    ? entries
                    : entries.where((e) => e.category == selectedCat).toList();
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    columnSpacing: 20,
                    horizontalMargin: 18,
                    columns: [
                      const DataColumn(label: Text('CATEGORY')),
                      const DataColumn(label: Text('CODE')),
                      for (final loc in locales)
                        DataColumn(label: Text(loc.toUpperCase())),
                      const DataColumn(label: Text('ACTIONS')),
                    ],
                    rows: filtered.map((e) {
                      return DataRow(
                        cells: [
                          DataCell(
                            StatusPill(
                              label: e.category,
                              backgroundColor: AdminColors.warmIvoryBlush,
                              foregroundColor: AdminColors.kumkumMaroon,
                            ),
                          ),
                          DataCell(
                            Text(
                              e.code,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          for (final loc in locales)
                            DataCell(Text(e.labels[loc] ?? '—')),
                          DataCell(
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  tooltip: 'Edit translations',
                                  icon: const Icon(
                                    Icons.edit_outlined,
                                    size: 18,
                                    color: AdminColors.kumkumMaroon,
                                  ),
                                  onPressed: () =>
                                      _openEditorDialog(existing: e),
                                ),
                                IconButton(
                                  tooltip: 'Delete entry',
                                  icon: const Icon(
                                    Icons.delete_outline_rounded,
                                    size: 18,
                                    color: AdminColors.dangerRed,
                                  ),
                                  onPressed: () => _deleteEntry(e),
                                ),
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
