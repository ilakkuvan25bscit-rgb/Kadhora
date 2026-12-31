import 'package:material_ui/material_ui.dart';

import '../models/story.dart';

class CategoryChipBar extends StatelessWidget {
  const CategoryChipBar({
    super.key,
    required this.selectedCategory,
    required this.onSelected,
    required this.allLabel,
  });

  final StoryCategory? selectedCategory;
  final ValueChanged<StoryCategory?> onSelected;
  final String allLabel;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 42,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        children: [
          FilterChip(
            label: Text(allLabel),
            selected: selectedCategory == null,
            onSelected: (_) => onSelected(null),
          ),
          const SizedBox(width: 8),
          for (final category in StoryCategory.values) ...[
            FilterChip(
              label: Text(category.label),
              selected: selectedCategory == category,
              onSelected: (selected) => onSelected(selected ? category : null),
            ),
            const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }
}
