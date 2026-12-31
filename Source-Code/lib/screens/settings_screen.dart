import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../models/app_language.dart';
import '../widgets/app_state_scope.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _confirmReset(BuildContext context) async {
    final state = AppStateScope.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(state.strings.settingsReset),
        content: const Text(
          'This will clear all bookmarks, completed stories, and reading progress stored on this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await state.resetReadingData();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final strings = state.strings;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          strings.navSettings,
          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Text(
            strings.settingsLanguage,
            style: theme.textTheme.titleSmall?.copyWith(
              color: colors.primary,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final lang in AppLanguage.supported)
                    ChoiceChip(
                      label: Text('${lang.nativeName} (${lang.name})'),
                      selected: state.languageCode == lang.code,
                      onSelected: (_) => state.setLanguage(lang.code),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),

          Text(
            strings.settingsAppearance,
            style: theme.textTheme.titleSmall?.copyWith(
              color: colors.primary,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: SegmentedButton<ThemeMode>(
                segments: const [
                  ButtonSegment(
                    value: ThemeMode.system,
                    label: Text('System'),
                    icon: Icon(Icons.brightness_auto_outlined),
                  ),
                  ButtonSegment(
                    value: ThemeMode.light,
                    label: Text('Light'),
                    icon: Icon(Icons.light_mode_outlined),
                  ),
                  ButtonSegment(
                    value: ThemeMode.dark,
                    label: Text('Dark'),
                    icon: Icon(Icons.dark_mode_outlined),
                  ),
                ],
                selected: {state.themeMode},
                onSelectionChanged: (selected) {
                  if (selected.isNotEmpty) {
                    state.setThemeMode(selected.first);
                  }
                },
              ),
            ),
          ),
          const SizedBox(height: 22),

          Text(
            strings.settingsReaderText,
            style: theme.textTheme.titleSmall?.copyWith(
              color: colors.primary,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text('A', style: TextStyle(fontSize: 14)),
                      Expanded(
                        child: Slider(
                          value: state.fontScale,
                          min: AppConstants.minFontScale,
                          max: AppConstants.maxFontScale,
                          divisions: 6,
                          label: '${(state.fontScale * 100).round()}%',
                          onChanged: state.setFontScale,
                        ),
                      ),
                      const Text(
                        'A',
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  Text(
                    'Preview: Ancient stories carry timeless wisdom across generations.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontSize: 15 * state.fontScale,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),

          Text(
            strings.settingsAbout,
            style: theme.textTheme.titleSmall?.copyWith(
              color: colors.primary,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: Column(
              children: [
                const ListTile(
                  leading: Icon(Icons.auto_stories_outlined),
                  title: Text(AppConstants.appName),
                  subtitle: Text(AppConstants.appTagline),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.verified_outlined),
                  title: const Text('Application ID'),
                  subtitle: const Text(AppConstants.applicationId),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.translate_outlined),
                  title: const Text('Collection'),
                  subtitle: Text(
                    '${state.allStories.length} Indian folk stories · ${AppLanguage.supported.length} languages · v${AppConstants.version}',
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.restore_outlined, color: colors.error),
                  title: Text(
                    strings.settingsReset,
                    style: TextStyle(color: colors.error),
                  ),
                  onTap: () => _confirmReset(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
