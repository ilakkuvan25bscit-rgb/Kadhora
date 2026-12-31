import 'package:material_ui/material_ui.dart';

import '../models/app_language.dart';

class LanguageChipBar extends StatelessWidget {
  const LanguageChipBar({
    super.key,
    required this.selectedCode,
    required this.onSelected,
    this.includeAllOption = false,
    this.allLabel = 'All',
  });

  final String selectedCode;
  final ValueChanged<String> onSelected;
  final bool includeAllOption;
  final String allLabel;

  @override
  Widget build(BuildContext context) {
    final languages = AppLanguage.supported;
    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        children: [
          if (includeAllOption) ...[
            ChoiceChip(
              label: Text(allLabel),
              selected: selectedCode == 'all',
              onSelected: (_) => onSelected('all'),
            ),
            const SizedBox(width: 8),
          ],
          for (final lang in languages) ...[
            ChoiceChip(
              label: Text(lang.nativeName),
              selected: selectedCode == lang.code,
              onSelected: (_) => onSelected(lang.code),
            ),
            const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }
}
