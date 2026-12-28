import 'package:flutter/material.dart';
import 'package:inai_matrimony_user/l10n/app_localizations.dart';

import '../theme/inai_theme.dart';

/// Screen 11: Reusable Searchable Option Picker.
/// Opens as a Bottom Sheet on mobile (<700px) and Modal Dialog on desktop web.
Future<String?> showSearchableOptionPicker({
  required BuildContext context,
  required String title,
  required List<String> options,
  String? selectedValue,
}) {
  final isWide = MediaQuery.of(context).size.width >= 700;
  if (isWide) {
    return showDialog<String>(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460, maxHeight: 540),
          child: _PickerBody(
            title: title,
            options: options,
            selectedValue: selectedValue,
          ),
        ),
      ),
    );
  }
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: InaiColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => FractionallySizedBox(
      heightFactor: 0.78,
      child: _PickerBody(
        title: title,
        options: options,
        selectedValue: selectedValue,
      ),
    ),
  );
}

class _PickerBody extends StatefulWidget {
  const _PickerBody({
    required this.title,
    required this.options,
    this.selectedValue,
  });

  final String title;
  final List<String> options;
  final String? selectedValue;

  @override
  State<_PickerBody> createState() => _PickerBodyState();
}

class _PickerBodyState extends State<_PickerBody> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final filtered = widget.options
        .where((o) => o.toLowerCase().contains(_query.trim().toLowerCase()))
        .toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 12, 12),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  widget.title,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: TextField(
            autofocus: false,
            onChanged: (v) => setState(() => _query = v),
            decoration: InputDecoration(
              hintText: l10n.searchPlaceholder,
              prefixIcon: const Icon(Icons.search_rounded),
            ),
          ),
        ),
        const SizedBox(height: 10),
        const Divider(),
        Expanded(
          child: filtered.isEmpty
              ? Center(
                  child: Text(
                    'No matching options found',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: InaiColors.textSecondary,
                        ),
                  ),
                )
              : ListView.separated(
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) => const Divider(indent: 16, endIndent: 16),
                  itemBuilder: (ctx, i) {
                    final item = filtered[i];
                    final selected = item == widget.selectedValue;
                    return ListTile(
                      minVerticalPadding: 12,
                      title: Text(
                        item,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                              color: selected ? InaiColors.primary : InaiColors.textPrimary,
                            ),
                      ),
                      trailing: selected
                          ? const Icon(Icons.check_circle_rounded, color: InaiColors.primary)
                          : null,
                      onTap: () => Navigator.of(context).pop(item),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class SearchablePickerField extends StatelessWidget {
  const SearchablePickerField({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.onSelected,
    this.hint,
  });

  final String label;
  final String value;
  final List<String> options;
  final ValueChanged<String> onSelected;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () async {
        final picked = await showSearchableOptionPicker(
          context: context,
          title: label,
          options: options,
          selectedValue: value,
        );
        if (picked != null) onSelected(picked);
      },
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          suffixIcon: const Icon(Icons.keyboard_arrow_down_rounded),
        ),
        child: Text(
          value.isEmpty ? (hint ?? 'Select $label') : value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: value.isEmpty ? InaiColors.textSecondary : InaiColors.textPrimary,
              ),
        ),
      ),
    );
  }
}
