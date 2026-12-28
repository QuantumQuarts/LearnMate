// =====================================================================
// category_filter.dart — filter kategori materi memakai ChoiceChip
// =====================================================================

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';

class CategoryFilter extends StatelessWidget {
  const CategoryFilter({
    super.key,
    required this.categories,
    required this.selected,
    required this.onSelected,
  });

  final List<String> categories;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final c = context.cc;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final category in categories)
          ChoiceChip(
            label: Text(category),
            selected: selected == category,
            showCheckmark: false,
            onSelected: (_) => onSelected(category),
            backgroundColor: c.cardColor,
            selectedColor: c.accent,
            side: BorderSide(color: c.cardBorder),
            labelStyle: TextStyle(
              fontSize: 13,
              fontWeight:
                  selected == category ? FontWeight.w700 : FontWeight.w500,
              color: selected == category ? c.onAccent : c.textPrimary,
            ),
          ),
      ],
    );
  }
}
